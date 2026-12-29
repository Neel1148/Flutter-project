import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';

/// The 6 supported animation states for TechNova's anime chibi mascot.
enum MascotState {
  idle,
  wave,
  walk,
  jump,
  celebrate,
  point,
}

/// Controller allowing banners, offer buttons, and pages to trigger mascot
/// reactions (e.g., wave on open, celebrate on offer tap).
class FestivalMascotController extends ChangeNotifier {
  MascotState _state = MascotState.idle;
  MascotState get state => _state;

  void setState(MascotState next) {
    if (_state == next) return;
    _state = next;
    notifyListeners();
  }

  /// Plays a temporary [action] state then automatically returns to [MascotState.idle].
  Future<void> trigger(
    MascotState action, {
    Duration duration = const Duration(milliseconds: 1800),
  }) async {
    setState(action);
    await Future<void>.delayed(duration);
    if (_state == action) {
      setState(MascotState.idle);
    }
  }
}

/// Cute animated anime-style chibi mascot tailored to the active festival.
/// Renders on a transparent background and respects [FestivalThemeManager.animationsEnabled].
class FestivalMascot extends StatefulWidget {
  final double size;
  final MascotState state;
  final FestivalMascotController? controller;
  final VoidCallback? onTap;

  const FestivalMascot({
    super.key,
    this.size = 112,
    this.state = MascotState.idle,
    this.controller,
    this.onTap,
  });

  @override
  State<FestivalMascot> createState() => _FestivalMascotState();
}

class _FestivalMascotState extends State<FestivalMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  MascotState get _effectiveState => widget.controller?.state ?? widget.state;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    FestivalThemeManager.instance.addListener(_sync);
    widget.controller?.addListener(_onControllerChanged);
    _sync();
  }

  @override
  void didUpdateWidget(covariant FestivalMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _sync() {
    final mgr = FestivalThemeManager.instance;
    final run = mgr.isFestivalActive && mgr.animationsEnabled;
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.0;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FestivalThemeManager.instance.removeListener(_sync);
    widget.controller?.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = FestivalThemeManager.instance.currentTheme;
    if (!theme.isFestival) return const SizedBox.shrink();

    final mascot = RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _MascotPainter(
              festivalId: theme.id,
              t: _controller.value,
              state: _effectiveState,
            ),
          ),
        ),
      ),
    );

    if (widget.onTap == null) return mascot;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.onTap,
      child: mascot,
    );
  }
}

class _MascotPainter extends CustomPainter {
  final FestivalId festivalId;
  final double t;
  final MascotState state;

  const _MascotPainter({
    required this.festivalId,
    required this.t,
    required this.state,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final blink = (t > 0.46 && t < 0.52);

    // State-driven motion parameters
    double dy = math.sin(t * math.pi * 2) * (s * 0.025);
    double dx = 0;
    double wave = 0.1;
    double legSwing = 0;
    double breathe = 1.0 + math.sin(t * math.pi * 2) * 0.015;

    switch (state) {
      case MascotState.idle:
        dy = math.sin(t * math.pi * 2) * (s * 0.022);
        wave = math.sin(t * math.pi * 2) * 0.12;
      case MascotState.wave:
        dy = math.sin(t * math.pi * 4) * (s * 0.025);
        wave = 0.65 + math.sin(t * math.pi * 8) * 0.45;
      case MascotState.walk:
        dy = -math.sin(t * math.pi * 8).abs() * (s * 0.045);
        dx = math.sin(t * math.pi * 2) * (s * 0.04);
        legSwing = math.sin(t * math.pi * 8) * 0.42;
        wave = math.sin(t * math.pi * 8) * 0.35;
      case MascotState.jump:
        final hop = math.sin(t * math.pi * 4).abs();
        dy = -hop * (s * 0.12);
        wave = 0.5 + hop * 0.55;
      case MascotState.celebrate:
        dy = -math.sin(t * math.pi * 6).abs() * (s * 0.08);
        wave = 0.8 + math.sin(t * math.pi * 10) * 0.35;
        breathe = 1.03;
      case MascotState.point:
        dy = math.sin(t * math.pi * 2) * (s * 0.02);
        wave = 0.25;
    }

    canvas.save();
    canvas.translate(dx, dy);
    canvas.translate(s * 0.5, s * 0.55);
    canvas.scale(breathe, breathe);
    canvas.translate(-s * 0.5, -s * 0.55);

    // Subtle ground shadow (keeps transparent background grounded)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.5, s * 0.91 - dy * 0.5),
        width: s * 0.36,
        height: s * 0.07,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    switch (festivalId) {
      case FestivalId.christmas:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFDC2626),
          trimColor: Colors.white,
          scarfColor: const Color(0xFF15803D),
          hairColor: const Color(0xFF291D18),
          eyeColor: const Color(0xFF78350F),
          prop: _MascotProp.giftBox,
          hat: _MascotHat.santa,
        );
      case FestivalId.diwali:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFF7E22CE),
          trimColor: const Color(0xFFFBBF24),
          scarfColor: const Color(0xFFEA580C),
          hairColor: const Color(0xFF1F2937),
          eyeColor: const Color(0xFF451A03),
          prop: _MascotProp.diya,
        );
      case FestivalId.holi:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFEC4899),
          trimColor: const Color(0xFFFDE047),
          scarfColor: const Color(0xFF0EA5E9),
          hairColor: const Color(0xFF312E81),
          eyeColor: const Color(0xFF1E3A8A),
          prop: _MascotProp.holiPowder,
        );
      case FestivalId.navratri:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFDC2626),
          trimColor: const Color(0xFFFBBF24),
          scarfColor: const Color(0xFFF97316),
          hairColor: const Color(0xFF1C1917),
          eyeColor: const Color(0xFF451A03),
          prop: _MascotProp.dandiya,
        );
      case FestivalId.uttarayan:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFF0284C7),
          trimColor: const Color(0xFFFACC15),
          scarfColor: const Color(0xFFF97316),
          hairColor: const Color(0xFF1E293B),
          eyeColor: const Color(0xFF0369A1),
          prop: _MascotProp.kite,
        );
      case FestivalId.ganeshChaturthi:
        _drawBabyGanesha(canvas, s, wave, blink);
      case FestivalId.rakshaBandhan:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFDB2777),
          trimColor: const Color(0xFFF59E0B),
          scarfColor: const Color(0xFFA855F7),
          hairColor: const Color(0xFF1E1B4B),
          eyeColor: const Color(0xFF312E81),
          prop: _MascotProp.rakhi,
        );
      case FestivalId.independenceDay:
      case FestivalId.republicDay:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFF8FAFC),
          trimColor: const Color(0xFFFF9933),
          scarfColor: const Color(0xFF138808),
          hairColor: const Color(0xFF0F172A),
          eyeColor: const Color(0xFF1E3A8A),
          prop: _MascotProp.flag,
        );
      case FestivalId.newYear:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFF18181B),
          trimColor: const Color(0xFFFBBF24),
          scarfColor: const Color(0xFF94A3B8),
          hairColor: const Color(0xFF334155),
          eyeColor: const Color(0xFFD97706),
          prop: _MascotProp.partyPopper,
          hat: _MascotHat.party,
        );
      case FestivalId.valentinesDay:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFFE11D48),
          trimColor: const Color(0xFFFDA4AF),
          scarfColor: const Color(0xFFFFF1F2),
          hairColor: const Color(0xFF4C0519),
          eyeColor: const Color(0xFF9F1239),
          prop: _MascotProp.heart,
        );
      case FestivalId.eid:
        _drawChibiCharacter(
          canvas,
          s,
          wave: wave,
          legSwing: legSwing,
          blink: blink,
          outfitColor: const Color(0xFF047857),
          trimColor: const Color(0xFFFBBF24),
          scarfColor: const Color(0xFF064E3B),
          hairColor: const Color(0xFF1E293B),
          eyeColor: const Color(0xFF065F46),
          prop: _MascotProp.lantern,
          hat: _MascotHat.topi,
        );
      case FestivalId.none:
        break;
    }

    if (state == MascotState.celebrate) {
      _drawConfettiBurst(canvas, s, t);
    }

    canvas.restore();
  }

  /// Cute chibi Ganesha swaying gently with golden crown & glowing ladoo.
  void _drawBabyGanesha(Canvas canvas, double s, double wave, bool blink) {
    final cx = s * 0.5;
    final skin = Paint()..color = const Color(0xFFFDBA74);
    final dhoti = Paint()..color = const Color(0xFFEA580C);
    final gold = Paint()..color = const Color(0xFFFBBF24);

    canvas.drawCircle(
      Offset(cx, s * 0.44),
      s * 0.34,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.2),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.72),
        width: s * 0.36,
        height: s * 0.32,
      ),
      dhoti,
    );

    canvas.save();
    canvas.translate(cx - s * 0.16, s * 0.64);
    canvas.rotate(-0.3 + wave * 0.7);
    canvas.drawCircle(Offset(-s * 0.1, -s * 0.06), s * 0.06, skin);
    canvas.restore();

    canvas.drawCircle(Offset(cx + s * 0.2, s * 0.66), s * 0.06, skin);
    canvas.drawCircle(Offset(cx + s * 0.22, s * 0.60), s * 0.05, gold);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.22, s * 0.42),
        width: s * 0.16,
        height: s * 0.22,
      ),
      skin,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + s * 0.22, s * 0.42),
        width: s * 0.16,
        height: s * 0.22,
      ),
      skin,
    );

    final head = Offset(cx, s * 0.42);
    canvas.drawCircle(head, s * 0.18, skin);

    final crown = Path()
      ..moveTo(cx - s * 0.11, s * 0.26)
      ..lineTo(cx - s * 0.07, s * 0.12)
      ..lineTo(cx, s * 0.18)
      ..lineTo(cx + s * 0.07, s * 0.12)
      ..lineTo(cx + s * 0.11, s * 0.26)
      ..close();
    canvas.drawPath(crown, gold);

    _drawAnimeFace(
      canvas,
      head,
      s * 0.18,
      blink,
      eyeColor: const Color(0xFF451A03),
    );

    final trunk = Path()
      ..moveTo(cx, s * 0.44)
      ..quadraticBezierTo(
        cx + s * 0.09 + wave * 4,
        s * 0.56,
        cx + s * 0.03,
        s * 0.58,
      );
    canvas.drawPath(
      trunk,
      Paint()
        ..color = const Color(0xFFFB923C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.075
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Expressive anime chibi character with festival outfit, scarf, hat & prop.
  void _drawChibiCharacter(
    Canvas canvas,
    double s, {
    required double wave,
    required double legSwing,
    required bool blink,
    required Color outfitColor,
    required Color trimColor,
    required Color scarfColor,
    required Color hairColor,
    required Color eyeColor,
    required _MascotProp prop,
    _MascotHat hat = _MascotHat.none,
  }) {
    final cx = s * 0.5;
    final skin = Paint()..color = const Color(0xFFFFE5CC);
    final bootPaint = Paint()..color = const Color(0xFF1E293B);

    // Legs (animated during walk)
    canvas.save();
    canvas.translate(cx - s * 0.07, s * 0.78);
    canvas.rotate(legSwing);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-s * 0.035, 0, s * 0.07, s * 0.11),
        const Radius.circular(4),
      ),
      bootPaint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(cx + s * 0.07, s * 0.78);
    canvas.rotate(-legSwing);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-s * 0.035, 0, s * 0.07, s * 0.11),
        const Radius.circular(4),
      ),
      bootPaint,
    );
    canvas.restore();

    // Coat / Kurta body
    final body = Path()
      ..moveTo(cx - s * 0.17, s * 0.82)
      ..lineTo(cx - s * 0.12, s * 0.55)
      ..lineTo(cx + s * 0.12, s * 0.55)
      ..lineTo(cx + s * 0.17, s * 0.82)
      ..close();
    canvas.drawPath(body, Paint()..color = outfitColor);

    // Bottom trim & belt
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.81),
          width: s * 0.34,
          height: s * 0.045,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = trimColor,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(cx, s * 0.69),
        width: s * 0.25,
        height: s * 0.038,
      ),
      Paint()..color = trimColor,
    );

    // Festive scarf around neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.56),
          width: s * 0.24,
          height: s * 0.065,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = scarfColor,
    );

    // Left arm (points left toward "Shop Now" when state == point, else waves)
    canvas.save();
    canvas.translate(cx - s * 0.12, s * 0.59);
    final leftAngle = state == MascotState.point ? 0.15 : (-0.35 - wave * 0.9);
    canvas.rotate(leftAngle);
    canvas.drawLine(
      Offset.zero,
      Offset(-s * 0.15, state == MascotState.point ? 0 : -s * 0.07),
      Paint()
        ..color = outfitColor
        ..strokeWidth = s * 0.065
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      Offset(-s * 0.16, state == MascotState.point ? 0 : -s * 0.07),
      s * 0.04,
      skin,
    );
    canvas.restore();

    // Right arm holding festival prop
    canvas.save();
    canvas.translate(cx + s * 0.12, s * 0.59);
    canvas.rotate(-0.3 - wave * 0.4);
    canvas.drawLine(
      Offset.zero,
      Offset(s * 0.13, -s * 0.04),
      Paint()
        ..color = outfitColor
        ..strokeWidth = s * 0.065
        ..strokeCap = StrokeCap.round,
    );
    final hand = Offset(s * 0.14, -s * 0.045);
    canvas.drawCircle(hand, s * 0.04, skin);
    _drawProp(canvas, hand, s, prop);
    canvas.restore();

    // Hair back volume
    final head = Offset(cx, s * 0.37);
    canvas.drawCircle(
      Offset(cx, s * 0.35),
      s * 0.215,
      Paint()..color = hairColor,
    );

    // Head
    canvas.drawCircle(head, s * 0.185, skin);

    // Fluffy anime bangs
    final bangs = Path()
      ..moveTo(cx - s * 0.19, s * 0.32)
      ..quadraticBezierTo(cx - s * 0.1, s * 0.21, cx - s * 0.02, s * 0.29)
      ..quadraticBezierTo(cx + s * 0.03, s * 0.22, cx + s * 0.08, s * 0.30)
      ..quadraticBezierTo(cx + s * 0.14, s * 0.23, cx + s * 0.19, s * 0.32)
      ..arcToPoint(
        Offset(cx - s * 0.19, s * 0.32),
        radius: Radius.circular(s * 0.2),
        clockwise: false,
      );
    canvas.drawPath(bangs, Paint()..color = hairColor);

    // Hat
    _drawHat(canvas, cx, s, hat);

    _drawAnimeFace(
      canvas,
      head,
      s * 0.185,
      blink,
      eyeColor: eyeColor,
      happyEyes: state == MascotState.celebrate || state == MascotState.jump,
      wink: state == MascotState.wave,
    );
  }

  void _drawHat(Canvas canvas, double cx, double s, _MascotHat hat) {
    switch (hat) {
      case _MascotHat.santa:
        final cap = Path()
          ..moveTo(cx - s * 0.16, s * 0.23)
          ..quadraticBezierTo(cx + s * 0.02, s * 0.01, cx + s * 0.19, s * 0.16)
          ..lineTo(cx + s * 0.15, s * 0.23)
          ..close();
        canvas.drawPath(cap, Paint()..color = const Color(0xFFDC2626));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, s * 0.23),
              width: s * 0.34,
              height: s * 0.06,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset(cx + s * 0.2, s * 0.16),
          s * 0.042,
          Paint()..color = Colors.white,
        );
      case _MascotHat.party:
        final cone = Path()
          ..moveTo(cx - s * 0.09, s * 0.19)
          ..lineTo(cx, s * 0.03)
          ..lineTo(cx + s * 0.09, s * 0.19)
          ..close();
        canvas.drawPath(cone, Paint()..color = const Color(0xFFFBBF24));
        canvas.drawCircle(
          Offset(cx, s * 0.03),
          s * 0.035,
          Paint()..color = Colors.white,
        );
      case _MascotHat.topi:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, s * 0.18),
              width: s * 0.22,
              height: s * 0.08,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx, s * 0.205),
            width: s * 0.22,
            height: s * 0.018,
          ),
          Paint()..color = const Color(0xFFFBBF24),
        );
      case _MascotHat.none:
        break;
    }
  }

  void _drawProp(Canvas canvas, Offset hand, double s, _MascotProp prop) {
    switch (prop) {
      case _MascotProp.giftBox:
        final box = Rect.fromCenter(
          center: Offset(hand.dx + s * 0.04, hand.dy - s * 0.05),
          width: s * 0.14,
          height: s * 0.13,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(box, const Radius.circular(3)),
          Paint()..color = const Color(0xFFDC2626),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: box.center,
            width: s * 0.03,
            height: box.height,
          ),
          Paint()..color = const Color(0xFFFBBF24),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: box.center,
            width: box.width,
            height: s * 0.028,
          ),
          Paint()..color = const Color(0xFFFBBF24),
        );
      case _MascotProp.diya:
        canvas.drawCircle(
          Offset(hand.dx, hand.dy - s * 0.07),
          s * 0.09,
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.35),
        );
        final bowl = Path()
          ..moveTo(hand.dx - s * 0.06, hand.dy - s * 0.03)
          ..quadraticBezierTo(
            hand.dx,
            hand.dy + s * 0.03,
            hand.dx + s * 0.06,
            hand.dy - s * 0.03,
          )
          ..close();
        canvas.drawPath(bowl, Paint()..color = const Color(0xFFB45309));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(hand.dx, hand.dy - s * 0.07),
            width: s * 0.045,
            height: s * 0.075,
          ),
          Paint()..color = const Color(0xFFFBBF24),
        );
      case _MascotProp.holiPowder:
        canvas.drawCircle(
          Offset(hand.dx + s * 0.04, hand.dy - s * 0.05),
          s * 0.06,
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.85),
        );
        canvas.drawCircle(
          Offset(hand.dx + s * 0.09, hand.dy - s * 0.1),
          s * 0.04,
          Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.85),
        );
      case _MascotProp.dandiya:
        canvas.drawLine(
          hand,
          Offset(hand.dx + s * 0.08, hand.dy - s * 0.18),
          Paint()
            ..color = const Color(0xFFFBBF24)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      case _MascotProp.kite:
        final kc = Offset(hand.dx + s * 0.09, hand.dy - s * 0.13);
        canvas.drawLine(
          hand,
          kc,
          Paint()
            ..color = Colors.white70
            ..strokeWidth = 1.2,
        );
        final kite = Path()
          ..moveTo(kc.dx, kc.dy - s * 0.08)
          ..lineTo(kc.dx + s * 0.07, kc.dy)
          ..lineTo(kc.dx, kc.dy + s * 0.08)
          ..lineTo(kc.dx - s * 0.07, kc.dy)
          ..close();
        canvas.drawPath(kite, Paint()..color = const Color(0xFFF97316));
      case _MascotProp.rakhi:
        canvas.drawCircle(
          Offset(hand.dx + s * 0.02, hand.dy - s * 0.06),
          s * 0.055,
          Paint()..color = const Color(0xFFF59E0B),
        );
        canvas.drawCircle(
          Offset(hand.dx + s * 0.02, hand.dy - s * 0.06),
          s * 0.03,
          Paint()..color = const Color(0xFFEC4899),
        );
      case _MascotProp.flag:
        final top = Offset(hand.dx + s * 0.02, hand.dy - s * 0.22);
        canvas.drawLine(
          hand,
          top,
          Paint()
            ..color = const Color(0xFFE2E8F0)
            ..strokeWidth = 2,
        );
        final w = s * 0.16;
        final h = s * 0.034;
        canvas.drawRect(
          Rect.fromLTWH(top.dx, top.dy, w, h),
          Paint()..color = const Color(0xFFFF9933),
        );
        canvas.drawRect(
          Rect.fromLTWH(top.dx, top.dy + h, w, h),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          Rect.fromLTWH(top.dx, top.dy + h * 2, w, h),
          Paint()..color = const Color(0xFF138808),
        );
      case _MascotProp.partyPopper:
        final cone = Path()
          ..moveTo(hand.dx, hand.dy)
          ..lineTo(hand.dx + s * 0.08, hand.dy - s * 0.12)
          ..lineTo(hand.dx + s * 0.14, hand.dy - s * 0.04)
          ..close();
        canvas.drawPath(cone, Paint()..color = const Color(0xFFFBBF24));
        canvas.drawCircle(
          Offset(hand.dx + s * 0.14, hand.dy - s * 0.14),
          s * 0.025,
          Paint()..color = Colors.white,
        );
      case _MascotProp.heart:
        final c = Offset(hand.dx + s * 0.03, hand.dy - s * 0.08);
        final r = s * 0.07;
        final p = Path()
          ..moveTo(c.dx, c.dy + r * 0.4)
          ..cubicTo(
            c.dx - r,
            c.dy - r * 0.3,
            c.dx - r * 0.5,
            c.dy - r,
            c.dx,
            c.dy - r * 0.35,
          )
          ..cubicTo(
            c.dx + r * 0.5,
            c.dy - r,
            c.dx + r,
            c.dy - r * 0.3,
            c.dx,
            c.dy + r * 0.4,
          );
        canvas.drawPath(p, Paint()..color = const Color(0xFFFDA4AF));
      case _MascotProp.lantern:
        final lc = Offset(hand.dx + s * 0.04, hand.dy - s * 0.1);
        canvas.drawCircle(
          lc,
          s * 0.09,
          Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.3),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: lc, width: s * 0.08, height: s * 0.11),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFF59E0B),
        );
    }
  }

  void _drawAnimeFace(
    Canvas canvas,
    Offset center,
    double radius,
    bool blink, {
    required Color eyeColor,
    bool happyEyes = false,
    bool wink = false,
  }) {
    final eyeY = center.dy - radius * 0.03;
    final eyeOffsetX = radius * 0.36;

    void drawClosedArc(Offset pos) {
      canvas.drawArc(
        Rect.fromCenter(
          center: pos,
          width: radius * 0.28,
          height: radius * 0.16,
        ),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = const Color(0xFF0F172A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    void drawOpenEye(Offset pos) {
      final eyeR = radius * 0.18;
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: eyeR * 1.7, height: eyeR * 2.1),
        Paint()..color = eyeColor,
      );
      canvas.drawCircle(
        Offset(pos.dx - eyeR * 0.28, pos.dy - eyeR * 0.32),
        eyeR * 0.44,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(pos.dx + eyeR * 0.25, pos.dy + eyeR * 0.32),
        eyeR * 0.2,
        Paint()..color = Colors.white,
      );
    }

    final leftEye = Offset(center.dx - eyeOffsetX, eyeY);
    final rightEye = Offset(center.dx + eyeOffsetX, eyeY);

    if (blink || happyEyes) {
      drawClosedArc(leftEye);
      drawClosedArc(rightEye);
    } else if (wink) {
      drawOpenEye(leftEye);
      drawClosedArc(rightEye);
    } else {
      drawOpenEye(leftEye);
      drawOpenEye(rightEye);
    }

    // Rosy cheeks
    final blush = Paint()..color = const Color(0xFFFB7185).withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx - radius * 0.52, center.dy + radius * 0.22),
        width: radius * 0.28,
        height: radius * 0.14,
      ),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + radius * 0.52, center.dy + radius * 0.22),
        width: radius * 0.28,
        height: radius * 0.14,
      ),
      blush,
    );

    // Cute smile
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.29),
        width: radius * 0.3,
        height: radius * 0.2,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawConfettiBurst(Canvas canvas, double s, double t) {
    const colors = [
      Color(0xFFFBBF24),
      Color(0xFFEC4899),
      Color(0xFF38BDF8),
      Color(0xFF34D399),
      Color(0xFFEF4444),
    ];
    for (var i = 0; i < 10; i++) {
      final a = (i / 10) * math.pi * 2 + t * 2;
      final dist = s * (0.28 + 0.18 * ((t * 2 + i * 0.1) % 1.0));
      final p = Offset(
        s * 0.5 + math.cos(a) * dist,
        s * 0.42 + math.sin(a) * dist,
      );
      canvas.drawCircle(
        p,
        s * 0.025,
        Paint()..color = colors[i % colors.length],
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.festivalId != festivalId ||
      oldDelegate.state != state;
}

enum _MascotProp {
  giftBox,
  diya,
  holiPowder,
  dandiya,
  kite,
  rakhi,
  flag,
  partyPopper,
  heart,
  lantern,
}

enum _MascotHat { none, santa, party, topi }
