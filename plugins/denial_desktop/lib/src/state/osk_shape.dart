import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/settings.dart' show shellSettingsProvider;

import 'reference_shell_metrics.dart';

/// The shell's own option in `settings.json`: whether the phone's split
/// keyboard has the input deck's touchpad between its halves, like the
/// desktop's.
const oskPhoneTouchpadOptionId = 'denial_desktop.osk_phone_touchpad';

final oskPhoneTouchpadProvider = Provider<bool>((ref) {
  return ref.watch(
    shellSettingsProvider.select(
      (settings) => settings.plugins.values[oskPhoneTouchpadOptionId] == true,
    ),
  );
});

/// What the keyboard's size follows beside the view. Both the mobile shell
/// and the desktop follow the user's `osk.split`; a split desktop keyboard
/// has the input deck's touchpad between its halves. `osk.height` holds for
/// both; the input deck has a height of its own.
final oskShapeProvider = Provider<OskShape>((ref) {
  final (split, height) = ref.watch(
    shellSettingsProvider.select(
      (settings) => (settings.osk.split, settings.osk.height),
    ),
  );
  return (split: split, height: height);
});
