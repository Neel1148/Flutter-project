import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

/// Light falling snow overlay drawn with [CustomPainter].
/// Wrapped in [IgnorePointer] so it never blocks touches, and respects the
/// system reduce-motion setting.
class SnowOverlay extends StatefulWidget {
  final int flakeCount;
  final double opacity;

  const SnowOverlay({
    super.key,
    this.flakeCount = 34,
    this.opacity = 0.72,
  });

  @override
  State<SnowOverlay> createState() => _SnowOverlayState();
}

class _SnowOverlayState extends State<SnowOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
    final rng = math.Random(42);
    _flakes = List.generate(widget.flakeCount, (_) {
      return _Snowflake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.3 + rng.nextDouble() * 2.2,
        speed: 0.45 + rng.nextDouble() * 0.75,
        drift: (rng.nextDouble() - 0.5) * 0.08,
        phase: rng.nextDouble() * math.pi * 2,
        alpha: 0.35 + rng.nextDouble() * 0.5,
      );
    });
    FestivalThemeManager.instance.addListener(_syncMotion);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final appAnimations = FestivalThemeManager.instance.animationsEnabled;
    final shouldRun = !reduceMotion && appAnimations;
    if (shouldRun && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldRun && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    FestivalThemeManager.instance.removeListener(_syncMotion);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || !FestivalThemeManager.instance.animationsEnabled) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _SnowPainter(
                flakes: _flakes,
                progress: _controller.value,
                opacity: widget.opacity,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;
  final double phase;
  final double alpha;

  const _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.phase,
    required this.alpha,
  });
}

class _SnowPainter extends CustomPainter {
  final List<_Snowflake> flakes;
  final double progress;
  final double opacity;

  const _SnowPainter({
    required this.flakes,
    required this.progress,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final f in flakes) {
      final dy = ((f.y + progress * f.speed) % 1.0) * size.height;
      final sway = math.sin(progress * math.pi * 2 + f.phase) * 10;
      final dx = ((f.x + progress * f.drift) % 1.0) * size.width + sway;
      paint.color = Colors.white.withValues(alpha: f.alpha * opacity);
      canvas.drawCircle(Offset(dx, dy), f.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}
