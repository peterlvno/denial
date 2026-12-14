//! Opt-in (`DENIAL_CLOSE_QUITS_APP=1`): closing an app's last window from the
//! shell quits the app, as a phone's recents do, instead of leaving it running
//! in the tray.
//!
//! The app first gets its ordinary close request. If its process still runs
//! after a grace period, its process group receives SIGTERM. Android windows
//! (Droidloom's bridge), Xwayland, processes of other users and Denial's own
//! process group are never signalled.

use std::sync::OnceLock;
use std::time::Duration;

use tracing::info;

const GRACE: Duration = Duration::from_secs(2);

pub(super) fn enabled() -> bool {
    static ENABLED: OnceLock<bool> = OnceLock::new();
    *ENABLED.get_or_init(|| {
        std::env::var("DENIAL_CLOSE_QUITS_APP").is_ok_and(|value| value == "1")
    })
}

/// Quits `pid`'s process group after the grace period, unless it is exempt.
pub(super) fn quit_later(pid: i32) {
    let Some(group) = quittable_group(pid) else {
        return;
    };
    let spawned = std::thread::Builder::new()
        .name("quit-on-close".to_owned())
        .spawn(move || {
            std::thread::sleep(GRACE);
            // The app may have quit on its own, and its group id been reused.
            if quittable_group(pid) != Some(group) {
                return;
            }
            info!(pid, group, "quitting an app whose last window was closed");
            // SAFETY: plain kill(2) on a process group id checked above.
            unsafe { libc::kill(-group, libc::SIGTERM) };
        });
    if let Err(error) = spawned {
        tracing::warn!(%error, "could not schedule quitting a closed app");
    }
}

fn quittable_group(pid: i32) -> Option<i32> {
    if pid <= 1 {
        return None;
    }
    // SAFETY: getpgid/getpgrp/getuid only read process attributes.
    let (group, own_group, uid) = unsafe { (libc::getpgid(pid), libc::getpgrp(), libc::getuid()) };
    if group <= 1 || group == own_group {
        return None;
    }
    let status = std::fs::read_to_string(format!("/proc/{pid}/status")).ok()?;
    let owner = status
        .lines()
        .find_map(|line| line.strip_prefix("Uid:"))?
        .split_whitespace()
        .next()?
        .parse::<u32>()
        .ok()?;
    if owner != uid {
        return None;
    }
    let exe = std::fs::read_link(format!("/proc/{pid}/exe")).ok()?;
    let exe = exe.to_string_lossy();
    if exe.contains("droidloom") || exe.ends_with("/Xwayland") {
        return None;
    }
    Some(group)
}
