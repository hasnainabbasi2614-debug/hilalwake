import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// HilalWake design system v3 — "night sky over the mihrab".
///
/// v3 (1.6.0): taaron bhara aasmaan, chamakta crescent arc (agli namaz
/// par pulse + guzra waqt gold progress), press-feedback glass cards,
/// staggered entrance animations, floating bottom navigation ke liye
/// rang, aur har screen par ek hi premium design zuban.
///
/// Pehchan: deep teal/indigo aasmaan, sunehri hairline, coral roshni.
/// Generic prayer-app cards ki jagah: crescent arc par namazein sitaaron
/// ki tarah, geometric girih pattern ka halka texture, glass cards,
/// aur Quran ke liye parchment satah par mihrab-arch header.
class HW {
  static const teal = Color(0xFF063B3F);
  static const deepTeal = Color(0xFF04282E);
  static const indigo = Color(0xFF1B1F4B);
  static const night = Color(0xFF101233);
  static const gold = Color(0xFFD9A441);
  static const paleGold = Color(0xFFF2CE84);
  static const coral = Color(0xFFFF6B5E);
  static const cream = Color(0xFFF7F1E3);
  static const card = Color(0xFF123A4A);

  /// Sehri ki thandi neeli roshni / Iftar ki garam roshni.
  static const moonBlue = Color(0xFF7FD4E8);
  static const sehriDeep = Color(0xFF0B2E4F);
  static const sunset = Color(0xFFFF9E57);
  static const iftarDeep = Color(0xFF4A1E3C);

  /// Quran reading surface.
  static const parchment = Color(0xFFF6ECD8);
  static const parchmentDeep = Color(0xFFEADFC4);
  static const ink = Color(0xFF2A2118);
  static const urduInk = Color(0xFF0E5A5E);
  static const englishInk = Color(0xFF6B5636);

  static const violet = Color(0xFF3A2E6E);
  static const tealBright = Color(0xFF0E7C86);
  static const rose = Color(0xFFFF8FA3);

  /// Aasmaan ka gradient (har screen ka pas-e-manzar).
  static const skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [night, violet, indigo, teal, deepTeal],
    stops: [0, 0.28, 0.52, 0.82, 1],
  );

  /// Sunehri chamak (headings / premium accents).
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [paleGold, gold, sunset],
  );

  static const radius = 22.0;
  static const radiusSmall = 16.0;

  static BorderSide hairline([double alpha = 0.45]) =>
      BorderSide(color: gold.withValues(alpha: alpha), width: 0.8);

  // --- Spacing scale (ek hi rhythm har screen par) ---
  static const gapXs = 6.0;
  static const gapS = 10.0;
  static const gapM = 14.0;
  static const gapL = 20.0;

  // --- Typography hierarchy ---
  static const screenTitle = TextStyle(
    color: cream,
    fontSize: 26,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.2,
  );
  static const cardTitle = TextStyle(
    color: cream,
    fontSize: 17,
    fontWeight: FontWeight.bold,
    height: 1.25,
  );
  static const body = TextStyle(color: cream, fontSize: 15, height: 1.45);
  static const bodyMuted = TextStyle(
    color: paleGold,
    fontSize: 14,
    height: 1.45,
  );
  static const caption = TextStyle(color: gold, fontSize: 12, height: 1.4);
  static const arabicDua = TextStyle(
    color: paleGold,
    fontSize: 22,
    height: 1.7,
  );
}

/// Section header: chhota gold label + hairline, cards ki grouping
/// wazeh karne ke liye (Ramadan / Settings / Nafli).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key, this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 11),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: [HW.violet, HW.teal]),
              border: Border.all(color: HW.gold.withValues(alpha: 0.55)),
              boxShadow: [
                BoxShadow(
                  color: HW.gold.withValues(alpha: 0.22),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Icon(icon ?? Icons.star, color: HW.paleGold, size: 14),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HW.paleGold,
                fontSize: 12.5,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1.2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [
                    HW.gold.withValues(alpha: 0.75),
                    HW.gold.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.star, size: 9, color: HW.gold.withValues(alpha: 0.8)),
        ],
      ),
    );
  }
}

/// Khali haalat (empty state): icon + wazeh paigham, kabhi khaali
/// screen nahi.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: HW.gold.withValues(alpha: 0.12),
                border: Border.all(color: HW.gold.withValues(alpha: 0.4)),
              ),
              child: Icon(icon, color: HW.gold, size: 34),
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: HW.bodyMuted),
          ],
        ),
      ),
    );
  }
}

/// Loading haalat: spinner + label (khamosh khaali screen nahi).
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: HW.gold),
          if (label != null) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                label!,
                textAlign: TextAlign.center,
                style: HW.caption,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Halka Islamic geometric (girih / 8-point star) background texture.
/// Koi image asset nahi — sab CustomPainter se banta hai.
class GeometricPatternPainter extends CustomPainter {
  const GeometricPatternPainter({this.color = HW.gold, this.opacity = 0.07});

  final Color color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const cell = 72.0;
    for (var y = -cell; y < size.height + cell; y += cell) {
      for (var x = -cell; x < size.width + cell; x += cell) {
        final c = Offset(x + cell / 2, y + cell / 2);
        _star(canvas, paint, c, cell * 0.34);
        canvas.drawCircle(c, cell * 0.13, paint);
        // Diamond connectors between stars.
        final d = Path()
          ..moveTo(x + cell / 2, y)
          ..lineTo(x + cell, y + cell / 2)
          ..lineTo(x + cell / 2, y + cell)
          ..lineTo(x, y + cell / 2)
          ..close();
        canvas.drawPath(d, paint);
      }
    }
  }

  void _star(Canvas canvas, Paint paint, Offset c, double r) {
    for (final rot in [0.0, math.pi / 4]) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      p.close();
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(GeometricPatternPainter old) =>
      old.color != color || old.opacity != opacity;
}

/// Poori screen ka aasmaan: gradient + pattern + chand/suraj ki roshni.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: HW.skyGradient)),
        // Taaray + chandni (deterministic painter, flicker nahi).
        const CustomPaint(painter: StarfieldPainter()),
        const CustomPaint(painter: GeometricPatternPainter(opacity: 0.05)),
        // Upar dayein taraf chand ki roshni.
        Positioned(
          top: -110,
          right: -80,
          child: _glow(300, HW.paleGold.withValues(alpha: 0.22)),
        ),
        // Darmiyan bayein teal chamak.
        Positioned(
          top: 240,
          left: -130,
          child: _glow(280, HW.tealBright.withValues(alpha: 0.20)),
        ),
        // Neeche coral garamahat (ghuroob ki jhalak).
        Positioned(
          bottom: -130,
          left: -70,
          child: _glow(300, HW.coral.withValues(alpha: 0.15)),
        ),
        child,
      ],
    );
  }

  Widget _glow(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

/// Taaron bhara aasmaan: chhote nuqtay, kuch 4-nok walay chamaktay
/// taaray, aur upar ek halka sa crescent. Sab deterministic hai taake
/// har frame wahi shakl rahe (performance + no flicker).
class StarfieldPainter extends CustomPainter {
  const StarfieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 90; i++) {
      final x = (i * 173.31 + 41) % size.width;
      final y = (i * 97.77 + 23) % (size.height * 0.85);
      final big = i % 9 == 0;
      final alpha = big ? 0.85 : 0.28 + (i % 5) * 0.09;
      final paint = Paint()..color = HW.cream.withValues(alpha: alpha);
      if (big) {
        // 4-point sparkle.
        const r = 5.0;
        final path = Path()
          ..moveTo(x, y - r)
          ..quadraticBezierTo(x, y, x + r, y)
          ..quadraticBezierTo(x, y, x, y + r)
          ..quadraticBezierTo(x, y, x - r, y)
          ..quadraticBezierTo(x, y, x, y - r)
          ..close();
        canvas.drawPath(
          path,
          Paint()..color = HW.paleGold.withValues(alpha: 0.8),
        );
      } else {
        canvas.drawCircle(Offset(x, y), i % 4 == 0 ? 1.5 : 0.9, paint);
      }
    }
    // Halka crescent, upar bayein — pehchan ki nishani.
    final c = Offset(size.width * 0.12, size.height * 0.07);
    canvas.drawCircle(
      c,
      30,
      Paint()..color = HW.paleGold.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      c,
      13,
      Paint()..color = HW.paleGold.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      c + const Offset(6, -4),
      11.5,
      Paint()..color = HW.night.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(StarfieldPainter old) => false;
}

/// Glassmorphism jaisa translucent card, gold hairline border ke sath.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius = HW.radius,
    this.tint,
    this.borderAlpha = 0.45,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final double radius;
  final Color? tint;
  final double borderAlpha;
  final VoidCallback? onTap;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.tint ?? Colors.white;
    final card = Container(
      margin: widget.margin,
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            base.withValues(alpha: 0.17),
            base.withValues(alpha: 0.07),
            HW.indigo.withValues(alpha: 0.22),
          ],
          stops: const [0, 0.55, 1],
        ),
        border: Border.all(
          color: HW.gold.withValues(alpha: widget.borderAlpha),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: HW.gold.withValues(alpha: 0.07),
            blurRadius: 26,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: widget.child,
    );
    if (widget.onTap == null) return card;
    // Ripple + halka sa dabna (press feedback), radius ke andar hi.
    return AnimatedScale(
      scale: _pressed ? 0.982 : 1,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) {
            if (mounted) setState(() => _pressed = v);
          },
          borderRadius: BorderRadius.circular(widget.radius),
          splashColor: HW.gold.withValues(alpha: 0.16),
          highlightColor: HW.gold.withValues(alpha: 0.07),
          child: card,
        ),
      ),
    );
  }
}

/// Ek namaz ka nuqta crescent arc par.
class ArcPrayer {
  const ArcPrayer({
    required this.name,
    required this.timeLabel,
    required this.fraction,
    required this.state,
  });

  final String name;
  final String timeLabel;

  /// 0 = Fajr (bayein kinara), 1 = Isha (dayein kinara).
  final double fraction;

  /// 0 = guzar gayi, 1 = agli (chamkti hui), 2 = aane wali.
  final int state;
}

/// Bara crescent arc: din ki namazein aasmaan ke curve par sitaaray,
/// agli namaz chamakta coral nuqta, countdown darmiyan mein.
class CrescentArc extends StatefulWidget {
  const CrescentArc({
    super.key,
    required this.prayers,
    required this.centerTop,
    required this.centerTitle,
    required this.centerBottom,
    this.progress,
  });

  final List<ArcPrayer> prayers;
  final String centerTop;
  final String centerTitle;
  final String centerBottom;

  /// Din ka guzra hissa (0..1): arc ka utna hissa sunehra chamakta hai.
  final double? progress;

  @override
  State<CrescentArc> createState() => _CrescentArcState();
}

class _CrescentArcState extends State<CrescentArc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  List<ArcPrayer> get prayers => widget.prayers;
  String get centerTop => widget.centerTop;
  String get centerTitle => widget.centerTitle;
  String get centerBottom => widget.centerBottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = w * 0.62;
        Offset pointFor(double f) {
          // Flattened semicircle: angle pi -> 0.
          final a = math.pi * (1 - f.clamp(0.0, 1.0));
          final cx = w / 2;
          final cy = h * 0.96;
          final rx = w * 0.44;
          final ry = h * 0.82;
          return Offset(cx + math.cos(a) * rx, cy - math.sin(a) * ry);
        }

        return SizedBox(
          height: h + 34,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) => CustomPaint(
                    painter: _ArcPainter(
                      prayers: prayers,
                      pointFor: pointFor,
                      pulse: Curves.easeInOut.transform(_pulse.value),
                      progress: widget.progress,
                    ),
                  ),
                ),
              ),
              for (final p in prayers) ...[
                Positioned(
                  left: (pointFor(p.fraction).dx - 34).clamp(0.0, w - 68),
                  top: pointFor(p.fraction).dy + 14,
                  width: 68,
                  child: Column(
                    children: [
                      Container(
                        padding: p.state == 1
                            ? const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              )
                            : EdgeInsets.zero,
                        decoration: p.state == 1
                            ? BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: HW.coral.withValues(alpha: 0.22),
                                border: Border.all(
                                  color: HW.coral.withValues(alpha: 0.55),
                                ),
                              )
                            : null,
                        child: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.state == 1
                                ? HW.coral
                                : p.state == 0
                                ? HW.cream.withValues(alpha: 0.45)
                                : HW.cream,
                            fontSize: 12,
                            fontWeight: p.state == 1
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        p.timeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.state == 0
                              ? HW.gold.withValues(alpha: 0.45)
                              : HW.gold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Positioned(
                left: 0,
                right: 0,
                top: h * 0.34,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            Text(
                              centerTop.toUpperCase(),
                              maxLines: 1,
                              style: const TextStyle(
                                color: HW.gold,
                                fontSize: 12,
                                letterSpacing: 2.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              centerTitle,
                              maxLines: 1,
                              style: const TextStyle(
                                color: HW.cream,
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                height: 1.08,
                                shadows: [
                                  Shadow(color: HW.coral, blurRadius: 26),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  colors: [
                                    HW.coral.withValues(alpha: 0.30),
                                    HW.sunset.withValues(alpha: 0.22),
                                  ],
                                ),
                                border: Border.all(
                                  color: HW.coral.withValues(alpha: 0.65),
                                ),
                              ),
                              child: Text(
                                centerBottom,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: HW.cream,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.prayers,
    required this.pointFor,
    this.pulse = 0,
    this.progress,
  });
  final List<ArcPrayer> prayers;
  final Offset Function(double) pointFor;

  /// 0..1 saans jaisi chamak agli namaz ke nuqtay par.
  final double pulse;

  /// Guzra waqt: arc ka ye hissa gold progress ban jata hai.
  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Chand ki halki roshni arc ke peeche.
    final glow = Paint()..shader = uiGradient(size);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.62),
      size.width * 0.42,
      glow,
    );

    // Arc ke sar par chhota crescent chand.
    final apex = pointFor(0.5) + const Offset(0, -26);
    canvas.drawCircle(
      apex,
      17,
      Paint()..color = HW.paleGold.withValues(alpha: 0.16 + pulse * 0.10),
    );
    canvas.drawCircle(apex, 9, Paint()..color = HW.paleGold);
    canvas.drawCircle(
      apex + const Offset(4.2, -3),
      7.8,
      Paint()..color = HW.indigo.withValues(alpha: 0.92),
    );

    // Arc ki do tehain: moti halki + patli sunehri.
    for (final (width, alpha) in [(8.0, 0.10), (1.6, 0.55)]) {
      final paint = Paint()
        ..color = HW.gold.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      final path = Path();
      for (var i = 0; i <= 60; i++) {
        final pt = pointFor(i / 60);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    // Guzra waqt: Fajr se ab tak ka arc sunehra chamakta hai.
    final prog = progress;
    if (prog != null && prog > 0) {
      final paint = Paint()
        ..shader = const LinearGradient(
          colors: [HW.tealBright, HW.gold, HW.coral],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round;
      final path = Path();
      final steps = (60 * prog.clamp(0.0, 1.0)).round();
      for (var i = 0; i <= steps; i++) {
        final pt = pointFor(i / 60);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(path, paint);
      // "Abhi" ka nuqta progress ke siray par.
      final nowPt = pointFor(prog.clamp(0.0, 1.0));
      canvas.drawCircle(
        nowPt,
        6 + pulse * 3,
        Paint()..color = HW.paleGold.withValues(alpha: 0.35),
      );
      canvas.drawCircle(nowPt, 3.2, Paint()..color = HW.cream);
    }

    // Chhote sitaaray aasmaan mein (deterministic, taake flicker na ho).
    final starPaint = Paint()..color = HW.cream.withValues(alpha: 0.5);
    for (var i = 0; i < 26; i++) {
      final x = (i * 137.5) % size.width;
      final y = (i * 61.3) % (size.height * 0.55);
      canvas.drawCircle(Offset(x, y), i % 5 == 0 ? 1.8 : 1.0, starPaint);
    }

    // Namazon ke nuqtay.
    for (final p in prayers) {
      final c = pointFor(p.fraction);
      if (p.state == 1) {
        // Agli namaz: saans leti coral chamak + bada nuqta + halqa.
        canvas.drawCircle(
          c,
          18 + pulse * 9,
          Paint()..color = HW.coral.withValues(alpha: 0.20 + pulse * 0.14),
        );
        canvas.drawCircle(
          c,
          11 + pulse * 3,
          Paint()
            ..color = HW.coral.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        canvas.drawCircle(c, 7, Paint()..color = HW.coral);
        canvas.drawCircle(c, 2.6, Paint()..color = Colors.white);
      } else if (p.state == 0) {
        canvas.drawCircle(
          c,
          4.5,
          Paint()..color = HW.gold.withValues(alpha: 0.35),
        );
      } else {
        canvas.drawCircle(c, 5.5, Paint()..color = HW.paleGold);
        canvas.drawCircle(
          c,
          9,
          Paint()
            ..color = HW.gold.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
  }

  Shader uiGradient(Size size) {
    return RadialGradient(
      colors: [HW.gold.withValues(alpha: 0.16), HW.gold.withValues(alpha: 0)],
    ).createShader(
      Rect.fromCircle(
        center: Offset(size.width / 2, size.height * 0.62),
        radius: size.width * 0.42,
      ),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.prayers != prayers || old.pulse != pulse || old.progress != progress;
}

/// 8-point star ke andar number (surah / ayah number ke liye).
class StarBadge extends StatelessWidget {
  const StarBadge({
    super.key,
    required this.label,
    this.size = 44,
    this.fill = HW.gold,
    this.textColor = HW.indigo,
  });

  final String label;
  final double size;
  final Color fill;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: Size(size, size), painter: _StarBadgePainter(fill)),
          Padding(
            padding: EdgeInsets.all(size * 0.18),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: textColor,
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBadgePainter extends CustomPainter {
  const _StarBadgePainter(this.fill);
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final paint = Paint()..color = fill;
    for (final rot in [0.0, math.pi / 4]) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final pt = c + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      p.close();
      canvas.drawPath(p, paint);
    }
    canvas.drawCircle(c, r * 0.52, Paint()..color = HW.cream);
  }

  @override
  bool shouldRepaint(_StarBadgePainter old) => old.fill != fill;
}

/// Mihrab-arch shakal ka surah header (parchment par).
class MihrabHeader extends StatelessWidget {
  const MihrabHeader({
    super.key,
    required this.arabicName,
    required this.englishName,
    required this.subtitle,
  });

  final String arabicName;
  final String englishName;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _MihrabPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 22),
        child: Column(
          children: [
            Text(
              arabicName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: HW.ink,
                fontSize: 34,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              englishName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: HW.urduInk,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: HW.englishInk, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _MihrabPainter extends CustomPainter {
  const _MihrabPainter();

  Path _arch(Size size, double inset) {
    final w = size.width - inset * 2;
    final h = size.height - inset;
    final x = inset;
    final y = inset;
    final p = Path()
      ..moveTo(x, y + h)
      ..lineTo(x, y + h * 0.42)
      // Mihrab ki nok-daar mehraab.
      ..quadraticBezierTo(x, y + h * 0.10, x + w * 0.30, y + h * 0.06)
      ..quadraticBezierTo(x + w * 0.44, y + h * 0.02, x + w / 2, y)
      ..quadraticBezierTo(
        x + w * 0.56,
        y + h * 0.02,
        x + w * 0.70,
        y + h * 0.06,
      )
      ..quadraticBezierTo(x + w, y + h * 0.10, x + w, y + h * 0.42)
      ..lineTo(x + w, y + h)
      ..close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _arch(size, 0),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HW.parchment, HW.parchmentDeep],
        ).createShader(Offset.zero & size),
    );
    for (final (inset, alpha, width) in [
      (0.0, 0.9, 2.0),
      (7.0, 0.55, 1.0),
      (13.0, 0.30, 0.8),
    ]) {
      canvas.drawPath(
        _arch(size, inset),
        Paint()
          ..color = HW.gold.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }
    // Mehraab ke sar par chhota chand.
    final c = Offset(size.width / 2, 16);
    canvas.drawCircle(c, 7, Paint()..color = HW.gold);
    canvas.drawCircle(
      c + const Offset(3.4, -2),
      6,
      Paint()..color = HW.parchment,
    );
  }

  @override
  bool shouldRepaint(_MihrabPainter old) => false;
}

/// Screen par aate hi halki si ubharti hui harkat (fade + upar se
/// slide). Stagger ke liye [index] dein — har card thora sa baad aata
/// hai. Animation chhoti hai, startup/scroll slow nahi karti.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});
  final Widget child;

  /// 0,1,2... — jitna bara, utni dair se shuru (max ~8 par cap).
  final int index;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.045),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 55 * widget.index.clamp(0, 8));
    if (delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Gol gradient icon badge — har screen par ek jaisi pehchan.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.size = 46,
    this.colors = const [HW.violet, HW.teal],
    this.iconColor = HW.paleGold,
  });
  final IconData icon;
  final double size;
  final List<Color> colors;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: HW.gold.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: iconColor, size: size * 0.52),
    );
  }
}

/// Screen ka bara unwaan: icon badge + gold-gradient title + subtitle.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
  });
  final String title;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconBadge(icon, size: 50),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShaderMask(
                shaderCallback: (rect) => HW.goldGradient.createShader(rect),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    height: 1.15,
                  ),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: HW.paleGold, fontSize: 13.5),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sunehri progress patti (roza tracker / Quran goal / premium).
class GoldProgressBar extends StatelessWidget {
  const GoldProgressBar({super.key, required this.value, this.height = 9});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: HW.cream.withValues(alpha: 0.14)),
          FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: height,
              decoration: const BoxDecoration(gradient: HW.goldGradient),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dua/Hadith ke liye khaas card: upar sunehri kinari, darmiyan mein
/// bara Arabic, neeche tarjuma — har jagah ek hi shakl.
class DuaCard extends StatelessWidget {
  const DuaCard({super.key, required this.child, this.accent = HW.gold});
  final Widget child;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(HW.radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.16),
            HW.indigo.withValues(alpha: 0.30),
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 0.9),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 3.5,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(HW.radius),
              ),
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0),
                  accent,
                  accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: child,
          ),
        ],
      ),
    );
  }
}
