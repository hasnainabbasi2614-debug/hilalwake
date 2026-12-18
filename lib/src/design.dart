import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// HilalWake design system v2 — "night sky over the mihrab".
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
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: HW.gold, size: 17),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: HW.gold,
                fontSize: 12.5,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 0.8,
              color: HW.gold.withValues(alpha: 0.35),
            ),
          ),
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
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [HW.night, HW.indigo, HW.teal, HW.deepTeal],
              stops: [0, 0.35, 0.75, 1],
            ),
          ),
        ),
        const CustomPaint(painter: GeometricPatternPainter()),
        // Upar dayein taraf chand ki halki roshni.
        Positioned(
          top: -90,
          right: -70,
          child: _glow(260, HW.paleGold.withValues(alpha: 0.20)),
        ),
        // Neeche bayein taraf coral garamahat.
        Positioned(
          bottom: -110,
          left: -80,
          child: _glow(280, HW.coral.withValues(alpha: 0.14)),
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

/// Glassmorphism jaisa translucent card, gold hairline border ke sath.
class GlassCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final base = tint ?? Colors.white;
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base.withValues(alpha: 0.14), base.withValues(alpha: 0.05)],
        ),
        border: Border.all(
          color: HW.gold.withValues(alpha: borderAlpha),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    // Ripple card ke radius ke andar hi rahe (bahar na phailay).
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        splashColor: HW.gold.withValues(alpha: 0.14),
        highlightColor: HW.gold.withValues(alpha: 0.06),
        child: card,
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
class CrescentArc extends StatelessWidget {
  const CrescentArc({
    super.key,
    required this.prayers,
    required this.centerTop,
    required this.centerTitle,
    required this.centerBottom,
  });

  final List<ArcPrayer> prayers;
  final String centerTop;
  final String centerTitle;
  final String centerBottom;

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
                child: CustomPaint(
                  painter: _ArcPainter(prayers: prayers, pointFor: pointFor),
                ),
              ),
              for (final p in prayers) ...[
                Positioned(
                  left: (pointFor(p.fraction).dx - 34).clamp(0.0, w - 68),
                  top: pointFor(p.fraction).dy + 14,
                  width: 68,
                  child: Column(
                    children: [
                      Text(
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
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              centerBottom,
                              maxLines: 1,
                              style: const TextStyle(
                                color: HW.coral,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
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
  const _ArcPainter({required this.prayers, required this.pointFor});
  final List<ArcPrayer> prayers;
  final Offset Function(double) pointFor;

  @override
  void paint(Canvas canvas, Size size) {
    // Chand ki halki roshni arc ke peeche.
    final glow = Paint()..shader = uiGradient(size);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.62),
      size.width * 0.42,
      glow,
    );

    // Arc ki do tehain: moti halki + patli sunehri.
    for (final (width, alpha) in [(7.0, 0.10), (1.6, 0.75)]) {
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
        // Agli namaz: coral chamak + bada nuqta + halqa.
        canvas.drawCircle(
          c,
          20,
          Paint()..color = HW.coral.withValues(alpha: 0.28),
        );
        canvas.drawCircle(
          c,
          12,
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
  bool shouldRepaint(_ArcPainter old) => old.prayers != prayers;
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
