import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_decoration.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

/// Wraps [child] with the active festival's background tint and optional
/// lightweight particle overlay.
class FestivalBackground extends StatelessWidget {
  final Widget child;
  final int particleCount;

  const FestivalBackground({
    super.key,
    required this.child,
    this.particleCount = 14,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) {
        final mgr = FestivalThemeManager.instance;
        return ColoredBox(
          color: mgr.currentTheme.pageBg,
          child: Stack(
            children: [
              child,
              if (mgr.isFestivalActive && mgr.animationsEnabled)
                Positioned.fill(
                  child: FestivalDecorationOverlay(
                    particleCount: particleCount,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
