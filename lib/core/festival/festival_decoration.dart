import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

/// Lightweight, non-interactive festival particle & motif overlay.
/// Only runs an [AnimationController] when a festival is active and animations
/// are enabled in settings.
class FestivalDecorationOverlay extends StatefulWidget {
  final int particleCount;
  const FestivalDecorationOverlay({super.key, this.particleCount = 22});

  @override
  State<FestivalDecorationOverlay> createState() =>
      _FestivalDecorationOverlayState();
}

class _FestivalDecorationOverlayState extends State<FestivalDecorationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    final rng = math.Random(42);
    _particles = List.generate(
      widget.particleCount,
      (i) => _Particle(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 6 + rng.nextDouble() * 8,
        speed: 0.35 + rng.nextDouble() * 0.65,
        phase: rng.nextDouble() * math.pi * 2,
        colorIndex: i,
      ),
    );
    FestivalThemeManager.instance.addListener(_syncAnimation);
    _syncAnimation();
  }

  void _syncAnimation() {
    final mgr = FestivalThemeManager.instance;
    final active = mgr.isFestivalActive && mgr.animationsEnabled;
    if (active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!active && _controller.isAnimating) {
      _controller.stop();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FestivalThemeManager.instance.removeListener(_syncAnimation);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mgr = FestivalThemeManager.instance;
    final theme = mgr.currentTheme;
    if (!mgr.isFestivalActive ||
        !mgr.animationsEnabled ||
        theme.particleColors.isEmpty) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _FestivalPainter(
              progress: _controller.value,
              particles: _particles,
              style: theme.animationStyle,
              colors: theme.particleColors,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double phase;
  final int colorIndex;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.colorIndex,
  });
}

class _FestivalPainter extends CustomPainter {
  final double progress;
  final List<_Particle> particles;
  final FestivalAnimationStyle style;
  final List<Color> colors;

  const _FestivalPainter({
    required this.progress,
    required this.particles,
    required this.style,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || colors.isEmpty) return;

    // Subtle background watermark motif per festival
    _drawCornerMotif(canvas, size);

    for (var idx = 0; idx < particles.length; idx++) {
      final p = particles[idx];
      final color = colors[p.colorIndex % colors.length];
      final t = (progress * p.speed + p.y) % 1.0;
      final sway = math.sin(progress * math.pi * 2 + p.phase) * 16;
      final dx = (p.x * size.width + sway).clamp(0.0, size.width);

      final fallsDown = style == FestivalAnimationStyle.snowflakes ||
          style == FestivalAnimationStyle.tricolour ||
          style == FestivalAnimationStyle.holiPowder;
      final dy = fallsDown ? t * size.height : (1.0 - t) * size.height;

      switch (style) {
        case FestivalAnimationStyle.diyas:
          if (idx % 3 == 0) {
            _drawDiya(canvas, Offset(dx, dy), p.size, color, progress, p.phase);
          } else {
            _drawSparkle(
              canvas,
              Offset(dx, dy),
              p.size * 0.65,
              color.withValues(alpha: 0.55),
            );
          }
        case FestivalAnimationStyle.snowflakes:
          if (idx % 4 == 0) {
            // Twinkling Christmas light dot
            final pulse = 0.35 + 0.4 * math.sin(progress * math.pi * 6 + p.phase).abs();
            canvas.drawCircle(
              Offset(dx, dy),
              p.size * 0.55,
              Paint()..color = const Color(0xFFFBBF24).withValues(alpha: pulse),
            );
          } else {
            _drawSnowflake(
              canvas,
              Offset(dx, dy),
              p.size * 0.85,
              Colors.white.withValues(alpha: 0.7),
            );
          }
        case FestivalAnimationStyle.holiPowder:
          _drawHoliSplash(canvas, Offset(dx, dy), p.size * 1.15, color);
        case FestivalAnimationStyle.fireworks:
          _drawFireworkBurst(
            canvas,
            Offset(dx, dy),
            p.size * 1.35,
            color,
            (progress * 2 + p.phase) % 1.0,
          );
        case FestivalAnimationStyle.hearts:
          _drawHeart(
            canvas,
            Offset(dx, dy),
            p.size * 0.9,
            color.withValues(alpha: 0.48),
          );
        case FestivalAnimationStyle.navratri:
          _drawDiamondMotif(
            canvas,
            Offset(dx, dy),
            p.size * 0.75,
            color,
            progress * math.pi * 2 + p.phase,
          );
        case FestivalAnimationStyle.ganesh:
          if (idx % 2 == 0) {
            _drawDiya(canvas, Offset(dx, dy), p.size * 0.9, color, progress, p.phase);
          } else {
            _drawMarigoldPetal(
              canvas,
              Offset(dx, dy),
              p.size * 0.8,
              color,
              progress * math.pi * 2 + p.phase,
            );
          }
        case FestivalAnimationStyle.rakhi:
          _drawRakhiMedallion(
            canvas,
            Offset(dx, dy),
            p.size * 0.85,
            color,
            colors[(p.colorIndex + 1) % colors.length],
          );
        case FestivalAnimationStyle.tricolour:
          _drawTricolourRibbon(
            canvas,
            Offset(dx, dy),
            p.size,
            color,
            progress * math.pi * 2 + p.phase,
          );
        case FestivalAnimationStyle.kites:
          _drawKite(
            canvas,
            Offset(dx, dy),
            p.size * 1.1,
            color,
            math.sin(progress * math.pi * 4 + p.phase) * 0.25,
          );
        case FestivalAnimationStyle.crescentLanterns:
          if (idx % 2 == 0) {
            _drawCrescent(
              canvas,
              Offset(dx, dy),
              p.size * 0.85,
              color.withValues(alpha: 0.55),
            );
          } else {
            _drawSparkle(
              canvas,
              Offset(dx, dy),
              p.size * 0.65,
              color.withValues(alpha: 0.6),
            );
          }
        case FestivalAnimationStyle.none:
          break;
      }
    }
  }

  void _drawCornerMotif(Canvas canvas, Size size) {
    final center = Offset(size.width - 28, size.height - 96);
    if (style == FestivalAnimationStyle.diyas ||
        style == FestivalAnimationStyle.ganesh ||
        style == FestivalAnimationStyle.navratri) {
      // Subtle rotating rangoli mandala
      final paint = Paint()
        ..color = colors.first.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(progress * math.pi * 0.5);
      for (var i = 0; i < 8; i++) {
        canvas.rotate(math.pi / 4);
        canvas.drawOval(
          const Rect.fromLTWH(-10, -44, 20, 44),
          paint,
        );
      }
      canvas.drawCircle(Offset.zero, 16, paint);
      canvas.restore();
    } else if (style == FestivalAnimationStyle.tricolour) {
      // Subtle Ashoka Chakra wheel
      final paint = Paint()
        ..color = const Color(0xFF1E3A8A).withValues(alpha: 0.11)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(progress * math.pi * 0.5);
      canvas.drawCircle(Offset.zero, 38, paint);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        canvas.drawLine(
          Offset.zero,
          Offset(math.cos(a) * 38, math.sin(a) * 38),
          paint,
        );
      }
      canvas.restore();
    }
  }

  void _drawDiya(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double progress,
    double phase,
  ) {
    final flicker = 0.88 + 0.12 * math.sin(progress * math.pi * 12 + phase);
    // Warm outer halo
    canvas.drawCircle(
      Offset(c.dx, c.dy - r * 0.2),
      r * 1.35 * flicker,
      Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.16),
    );
    // Terracotta bowl
    final bowl = Path()
      ..moveTo(c.dx - r * 0.75, c.dy)
      ..quadraticBezierTo(c.dx, c.dy + r * 0.75, c.dx + r * 0.75, c.dy)
      ..close();
    canvas.drawPath(
      bowl,
      Paint()..color = const Color(0xFFB45309).withValues(alpha: 0.65),
    );
    // Glowing flame
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy - r * 0.35),
        width: r * 0.5 * flicker,
        height: r * 0.85 * flicker,
      ),
      Paint()..color = color.withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy - r * 0.25),
      r * 0.16,
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.9),
    );
  }

  void _drawSnowflake(Canvas canvas, Offset c, double r, Color color) {
    final shadow = Paint()
      ..color = const Color(0xFF0EA5E9).withValues(alpha: 0.22)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 3; i++) {
      final angle = i * math.pi / 3;
      final ox = math.cos(angle) * r;
      final oy = math.sin(angle) * r;
      canvas.drawLine(Offset(c.dx - ox, c.dy - oy), Offset(c.dx + ox, c.dy + oy), shadow);
      canvas.drawLine(Offset(c.dx - ox, c.dy - oy), Offset(c.dx + ox, c.dy + oy), linePaint);
    }
    canvas.drawCircle(c, 1.8, Paint()..color = color);
  }

  void _drawHoliSplash(Canvas canvas, Offset c, double r, Color color) {
    canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: 0.24));
    canvas.drawCircle(
      Offset(c.dx + r * 0.45, c.dy - r * 0.35),
      r * 0.45,
      Paint()..color = color.withValues(alpha: 0.34),
    );
    canvas.drawCircle(
      Offset(c.dx - r * 0.5, c.dy + r * 0.4),
      r * 0.3,
      Paint()..color = color.withValues(alpha: 0.36),
    );
  }

  void _drawFireworkBurst(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double burst,
  ) {
    final radius = r * (0.35 + burst * 0.9);
    final alpha = (1.0 - burst * 0.65).clamp(0.18, 0.78);
    final rayPaint = Paint()
      ..color = color.withValues(alpha: alpha)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final inner = Offset(c.dx + math.cos(a) * radius * 0.3, c.dy + math.sin(a) * radius * 0.3);
      final outer = Offset(c.dx + math.cos(a) * radius, c.dy + math.sin(a) * radius);
      canvas.drawLine(inner, outer, rayPaint);
      canvas.drawCircle(outer, 1.6, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.38)
      ..cubicTo(
        c.dx - r * 0.95,
        c.dy - r * 0.25,
        c.dx - r * 0.48,
        c.dy - r * 0.95,
        c.dx,
        c.dy - r * 0.35,
      )
      ..cubicTo(
        c.dx + r * 0.48,
        c.dy - r * 0.95,
        c.dx + r * 0.95,
        c.dy - r * 0.25,
        c.dx,
        c.dy + r * 0.38,
      );
    canvas.drawPath(path, paint);
  }

  void _drawDiamondMotif(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double angle,
  ) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle * 0.35);
    final path = Path()
      ..moveTo(0, -r)
      ..lineTo(r * 0.65, 0)
      ..lineTo(0, r)
      ..lineTo(-r * 0.65, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.36));
    canvas.drawCircle(
      Offset.zero,
      r * 0.22,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  void _drawMarigoldPetal(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double angle,
  ) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 1.1, height: r * 0.55),
      Paint()..color = color.withValues(alpha: 0.45),
    );
    canvas.restore();
  }

  void _drawRakhiMedallion(
    Canvas canvas,
    Offset c,
    double r,
    Color outer,
    Color inner,
  ) {
    canvas.drawCircle(c, r * 0.75, Paint()..color = outer.withValues(alpha: 0.28));
    canvas.drawCircle(c, r * 0.45, Paint()..color = inner.withValues(alpha: 0.42));
    canvas.drawCircle(
      c,
      r * 0.2,
      Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.75),
    );
  }

  void _drawTricolourRibbon(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double angle,
  ) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: r * 1.4, height: r * 0.55),
        const Radius.circular(3),
      ),
      Paint()
        ..color = color == Colors.white
            ? const Color(0xFFCBD5E1).withValues(alpha: 0.55)
            : color.withValues(alpha: 0.48),
    );
    canvas.restore();
  }

  void _drawKite(
    Canvas canvas,
    Offset c,
    double r,
    Color color,
    double tilt,
  ) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(tilt);
    final kite = Path()
      ..moveTo(0, -r)
      ..lineTo(r * 0.78, 0)
      ..lineTo(0, r * 0.9)
      ..lineTo(-r * 0.78, 0)
      ..close();
    canvas.drawPath(kite, Paint()..color = color.withValues(alpha: 0.48));
    // Tail
    final tail = Path()
      ..moveTo(0, r * 0.9)
      ..lineTo(-r * 0.25, r * 1.35)
      ..lineTo(r * 0.25, r * 1.35)
      ..close();
    canvas.drawPath(tail, Paint()..color = color.withValues(alpha: 0.36));
    canvas.restore();
  }

  void _drawCrescent(Canvas canvas, Offset c, double r, Color color) {
    final outer = Path()
      ..addOval(Rect.fromCircle(center: c, radius: r));
    final inner = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(c.dx + r * 0.36, c.dy - r * 0.14),
          radius: r * 0.82,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(crescent, Paint()..color = color);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.28, c.dy - r * 0.28)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + r * 0.28, c.dy + r * 0.28)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.28, c.dy + r * 0.28)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - r * 0.28, c.dy - r * 0.28)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _FestivalPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.style != style;
}
