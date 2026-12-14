import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/localization.dart';

import '../home_drag_controller.dart';
import '../home_interactions.dart';

/// "Remove from home" at the top of the screen while an app icon is held.
/// An icon dropped on it leaves home and stays in the app drawer, so it
/// shows only while home has a drawer. The drag controller hit-tests the
/// box under [targetKey].
class HomeRemoveTarget extends ConsumerWidget {
  const HomeRemoveTarget({super.key, required this.targetKey});

  final GlobalKey targetKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawer = ref.watch(
      homeGridControllerProvider.select(
        (value) => value.asData?.value.drawer ?? false,
      ),
    );
    if (!drawer) return const SizedBox.shrink();
    final drag = HomeInteractionScope.of(context).drag;
    final top = MediaQuery.viewPaddingOf(context).top;
    return IgnorePointer(
      child: ValueListenableBuilder<HomeDrag?>(
        valueListenable: drag.drag,
        builder: (context, current, _) {
          final shown =
              current != null &&
              current.landing == null &&
              current.item.isApp;
          final armed = current?.target?.kind == HomeDropKind.remove;
          return Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: top + 16),
              child: AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: AnimatedContainer(
                  key: targetKey,
                  duration: const Duration(milliseconds: 120),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: armed
                        ? const Color(0xE6C62828)
                        : const Color(0xB3000000),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.homeRemoveFromHome,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
