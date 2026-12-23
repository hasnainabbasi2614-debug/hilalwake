import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// HilalWake design system v4 — saaf, pur-sukoon, insaani design.
///
/// v4 (1.7.0): Ali ne kaha purana design AI-generated lagta hai, is
/// liye har jagah ke gradients, taaron bhara aasmaan, glass cards aur
/// glow hata diye. Nayi pehchan wohi hai jo asal professional Muslim
/// apps ki hoti hai: garam ivory background, gehra sabz primary rang,
/// safed cards halki border/shadow ke sath, brass sirf chhota accent,
/// wazeh typography aur saans leti spacing.
///
/// Purane token naam (cream, paleGold, coral, indigo...) aliases ke
/// tor par barqarar hain taake baqi code na toote, lekin un ki qeemat
/// ab naye palette ki hai: cream = ink text, paleGold = muted text,
/// coral = primary sabz, indigo = gehra sabz, deepTeal = safed satah.
class HW {
  /// Dark theme on hai ya nahi. App build se pehle set karta hai
  /// (Settings: Light / Dark / Phone ke mutabiq). Light palette
  /// bilkul wahi hai jo Ali ko pasand aaya tha — dark sirf rang
  /// badalta hai, layout/design nahi.
  static bool dark = false;

  static Color _c(Color light, Color darkColor) => dark ? darkColor : light;

  // --- Palette (light = approved design, dark = wahi pehchan) ---
  static Color get background =>
      _c(const Color(0xFFF7F3EA), const Color(0xFF0E1512));
  static Color get surface => _c(Colors.white, const Color(0xFF1A2420));
  static Color get surfaceSoft =>
      _c(const Color(0xFFEEF3EC), const Color(0xFF22302A));
  // Dark mein primary halka sabz hai taake kaale background par
  // text/icon saaf parha jaye; us par likhai onPrimary (gehra) hai.
  static Color get primary =>
      _c(const Color(0xFF0B4F3A), const Color(0xFF6FCF9F));
  static Color get primaryDark =>
      _c(const Color(0xFF073B2C), const Color(0xFF0B3D2C));
  static Color get primarySoft =>
      _c(const Color(0xFFDCE9DE), const Color(0xFF27473A));
  static Color get accent =>
      _c(const Color(0xFFA97B24), const Color(0xFFD9B45B));
  static Color get ink => _c(const Color(0xFF1D2A24), const Color(0xFFF2EFE6));
  static Color get muted =>
      _c(const Color(0xFF65736B), const Color(0xFFB8C0B9));
  static Color get border =>
      _c(const Color(0xFFE1DACB), const Color(0xFF2E3B35));
  static Color get onPrimary => _c(Colors.white, const Color(0xFF073B2C));

  // --- Purane naam, nayi qeematein (aliases) ---
  static Color get teal => primary;
  static Color get deepTeal => surface;
  static Color get indigo => primaryDark;
  static Color get night => primaryDark;
  static Color get gold => accent;
  static Color get paleGold => muted;
  static Color get coral => primary;
  static Color get cream => ink;
  static Color get card => surface;

  /// Sehri / Iftar ke saada rang (glow nahi).
  static Color get moonBlue =>
      _c(const Color(0xFF3E6B7E), const Color(0xFF8FC1D4));
  static Color get sehriDeep =>
      _c(const Color(0xFFE8EFF2), const Color(0xFF1D2E38));
  static Color get sunset =>
      _c(const Color(0xFFB4662A), const Color(0xFFE8A15C));
  static Color get iftarDeep =>
      _c(const Color(0xFFF6EAD9), const Color(0xFF3A2C1E));

  /// Quran reading surface.
  static Color get parchment =>
      _c(const Color(0xFFFBF7EC), const Color(0xFF1A2420));
  static Color get parchmentDeep =>
      _c(const Color(0xFFF1E8D2), const Color(0xFF22302A));
  static Color get urduInk =>
      _c(const Color(0xFF0B4F3A), const Color(0xFF9FD8BC));
  static Color get englishInk =>
      _c(const Color(0xFF6B5636), const Color(0xFFD8C49A));

  static Color get violet => surfaceSoft;
  static Color get tealBright =>
      _c(const Color(0xFF17755A), const Color(0xFF4CAF83));
  static Color get rose => sunset;

  /// Background saada hai; ye gradient sirf compatibility ke liye hai
  /// aur asal mein ek hi rang hai.
  static LinearGradient get skyGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, background],
  );

  static LinearGradient get goldGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accent],
  );

  static const radius = 18.0;
  static const radiusSmall = 12.0;

  static BorderSide hairline([double alpha = 1]) =>
      BorderSide(color: border.withValues(alpha: alpha), width: 1);

  // --- Spacing scale ---
  static const gapXs = 6.0;
  static const gapS = 10.0;
  static const gapM = 16.0;
  static const gapL = 24.0;

  // --- Typography hierarchy ---
  static TextStyle get screenTitle => TextStyle(
    color: ink,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    height: 1.15,
  );
  static TextStyle get cardTitle => TextStyle(
    color: ink,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static TextStyle get body => TextStyle(color: ink, fontSize: 15, height: 1.5);
  static TextStyle get bodyMuted =>
      TextStyle(color: muted, fontSize: 14, height: 1.5);
  static TextStyle get caption =>
      TextStyle(color: muted, fontSize: 12.5, height: 1.4);
  static TextStyle get arabicDua => TextStyle(
    color: dark ? const Color(0xFF9FD8BC) : primaryDark,
    fontSize: 23,
    height: 1.8,
  );
}

/// Section header: chhota sabz icon, saaf unwaan, neeche patli lakeer.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key, this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 26, 2, 12),
      child: Row(
        children: [
          Icon(icon ?? Icons.bookmark_outline, color: HW.primary, size: 19),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: HW.ink,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.1,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Divider(color: HW.border, height: 1)),
        ],
      ),
    );
  }
}

/// Khali haalat: saada icon + wazeh paigham.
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
                color: HW.surfaceSoft,
              ),
              child: Icon(icon, color: HW.primary, size: 32),
            ),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: HW.bodyMuted),
          ],
        ),
      ),
    );
  }
}

/// Loading haalat: spinner + label.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: HW.primary),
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

/// Purani compatibility ke liye rakha hai; ab koi pattern nahi banta.
class GeometricPatternPainter extends CustomPainter {
  const GeometricPatternPainter({this.color, this.opacity = 0});

  final Color? color;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(GeometricPatternPainter old) => false;
}

/// Har screen ka saada ivory background. Na gradient, na taaray.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: HW.background, child: child);
  }
}

/// Purani compatibility ke liye; ab kuch nahi banta.
class StarfieldPainter extends CustomPainter {
  const StarfieldPainter();

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(StarfieldPainter old) => false;
}

/// Saada safed card: halki border, bohat halki shadow, tap par ripple.
/// Naam purana hai (GlassCard) lekin shakl ab asal card jaisi hai.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.radius = HW.radius,
    this.tint,
    this.borderAlpha = 1,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  final double radius;

  /// Agar diya jaye to card ki satah is rang ki halki teh ban jati hai.
  final Color? tint;
  final double borderAlpha;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fill = tint == null
        ? HW.surface
        : Color.alphaBlend(tint!.withValues(alpha: 0.08), HW.surface);
    // Material ancestor: warna andar walay ListTile debug mein
    // "background color or ink splashes may be invisible"
    // assertion dete hain aur splash bhi nahi dikhta.
    final content = Padding(
      padding: padding,
      child: Material(color: Colors.transparent, child: child),
    );
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: HW.border.withValues(alpha: borderAlpha.clamp(0.0, 1.0)),
        ),
        boxShadow: [
          BoxShadow(
            color: HW.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      // InkWell card ke andar hai: bahir wala InkWell opaque
      // Container ke peeche tap miss kar deta tha (Home ke
      // Qibla/Tasbih/Ibadat card tap nahi hote thay).
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(radius),
                splashColor: HW.primary.withValues(alpha: 0.08),
                highlightColor: HW.primary.withValues(alpha: 0.04),
                child: content,
              ),
            ),
    );
  }
}

/// Ek namaz ka nuqta din ke arc par.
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

  /// 0 = guzar gayi, 1 = agli, 2 = aane wali.
  final int state;
}

/// Din ka saada arc: patli sage lakeer, guzra waqt sabz, agli namaz
/// ka nuqta bara sabz, countdown darmiyan mein. Koi glow/pulse nahi.
class CrescentArc extends StatelessWidget {
  const CrescentArc({
    super.key,
    required this.prayers,
    required this.centerTop,
    required this.centerTitle,
    required this.centerBottom,
    this.progress,
    this.onDark = false,
  });

  /// True inside the deep-green Home header: light labels, brass
  /// progress, white centre text. Same plain arc, no glow/glass.
  final bool onDark;

  final List<ArcPrayer> prayers;
  final String centerTop;
  final String centerTitle;
  final String centerBottom;

  /// Din ka guzra hissa (0..1).
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = w * 0.58;
        Offset pointFor(double f) {
          final a = math.pi * (1 - f.clamp(0.0, 1.0));
          final cx = w / 2;
          final cy = h * 0.96;
          final rx = w * 0.44;
          final ry = h * 0.82;
          return Offset(cx + math.cos(a) * rx, cy - math.sin(a) * ry);
        }

        return SizedBox(
          height: h + 36,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ArcPainter(
                    prayers: prayers,
                    pointFor: pointFor,
                    progress: progress,
                    onDark: onDark,
                  ),
                ),
              ),
              for (final p in prayers)
                Positioned(
                  left: (pointFor(p.fraction).dx - 34).clamp(0.0, w - 68),
                  top: pointFor(p.fraction).dy + 13,
                  width: 68,
                  child: Column(
                    children: [
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: onDark
                              ? (p.state == 1
                                    ? HW.onPrimary
                                    : Colors.white.withValues(
                                        alpha: p.state == 0 ? 0.45 : 0.8,
                                      ))
                              : p.state == 1
                              ? HW.primary
                              : p.state == 0
                              ? HW.muted.withValues(alpha: 0.7)
                              : HW.ink,
                          fontSize: 12.5,
                          fontWeight: p.state == 1
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        p.timeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: onDark
                              ? Colors.white.withValues(
                                  alpha: p.state == 0 ? 0.4 : 0.65,
                                )
                              : p.state == 0
                              ? HW.muted.withValues(alpha: 0.7)
                              : HW.muted,
                          fontSize: 11.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: h * 0.30,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(
                          centerTop.toUpperCase(),
                          maxLines: 1,
                          style: TextStyle(
                            color: onDark
                                ? Colors.white.withValues(alpha: 0.7)
                                : HW.muted,
                            fontSize: 12,
                            letterSpacing: 2.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          centerTitle,
                          maxLines: 1,
                          style: TextStyle(
                            color: onDark ? Colors.white : HW.primaryDark,
                            fontSize: 46,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: onDark
                                ? Colors.white.withValues(alpha: 0.14)
                                : HW.surfaceSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            centerBottom,
                            maxLines: 1,
                            style: TextStyle(
                              color: onDark ? Colors.white : HW.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
    this.progress,
    this.onDark = false,
  });
  final List<ArcPrayer> prayers;
  final Offset Function(double) pointFor;
  final double? progress;
  final bool onDark;

  Path _arcPath(double upto) {
    final path = Path();
    final steps = (72 * upto.clamp(0.0, 1.0)).round().clamp(1, 72);
    for (var i = 0; i <= steps; i++) {
      final pt = pointFor(i / 72);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Poora din: patli sage lakeer.
    canvas.drawPath(
      _arcPath(1),
      Paint()
        ..color = onDark ? Colors.white.withValues(alpha: 0.25) : HW.primarySoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    // Guzra waqt: sabz.
    final prog = progress;
    if (prog != null && prog > 0) {
      canvas.drawPath(
        _arcPath(prog),
        Paint()
          ..color = onDark ? const Color(0xFFD9B45B) : HW.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    // Namazon ke nuqtay.
    for (final p in prayers) {
      final c = pointFor(p.fraction);
      if (p.state == 1) {
        canvas.drawCircle(
          c,
          8,
          Paint()..color = onDark ? const Color(0xFFD9B45B) : HW.primary,
        );
        canvas.drawCircle(
          c,
          3,
          Paint()..color = onDark ? HW.primaryDark : Colors.white,
        );
      } else if (p.state == 0) {
        canvas.drawCircle(
          c,
          4,
          Paint()
            ..color = onDark
                ? Colors.white.withValues(alpha: 0.4)
                : HW.muted.withValues(alpha: 0.55),
        );
      } else {
        canvas.drawCircle(
          c,
          5,
          Paint()..color = onDark ? HW.primaryDark : HW.surface,
        );
        canvas.drawCircle(
          c,
          5,
          Paint()
            ..color = onDark ? Colors.white.withValues(alpha: 0.85) : HW.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.prayers != prayers ||
      old.progress != progress ||
      old.onDark != onDark;
}

/// Gol badge number ke liye (surah / ayah number).
class StarBadge extends StatelessWidget {
  const StarBadge({
    super.key,
    required this.label,
    this.size = 44,
    this.fill,
    this.textColor,
  });

  final String label;
  final double size;
  final Color? fill;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (fill == null || fill == HW.accent) ? HW.surfaceSoft : fill,
        border: Border.all(color: HW.border),
      ),
      child: Padding(
        padding: EdgeInsets.all(size * 0.16),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: (textColor == null || textColor == HW.primaryDark)
                  ? HW.primary
                  : textColor,
              fontSize: size * 0.34,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Surah header: saada mehraab kinari ivory satah par.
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
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 22),
        child: Column(
          children: [
            Text(
              arabicName,
              textAlign: TextAlign.center,
              style: TextStyle(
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
              style: TextStyle(
                color: HW.primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: HW.muted, fontSize: 13),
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
    return Path()
      ..moveTo(x, y + h)
      ..lineTo(x, y + h * 0.42)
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
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_arch(size, 0), Paint()..color = HW.parchment);
    canvas.drawPath(
      _arch(size, 0),
      Paint()
        ..color = HW.accent.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawPath(
      _arch(size, 6),
      Paint()
        ..color = HW.accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(_MihrabPainter old) => false;
}

/// Halki fade-in harkat screen par aate hi. Chhoti aur maqsad wali.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fade, child: widget.child);
  }
}

/// Saada gol icon badge: halka sage pas-e-manzar, sabz icon.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.size = 46,
    this.colors,
    this.iconColor,
  });
  final IconData icon;
  final double size;

  /// Purani compatibility; ab gradient nahi banta.
  final List<Color>? colors;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: HW.surfaceSoft),
      child: Icon(
        icon,
        color: (iconColor == null || iconColor == Colors.white)
            ? HW.primary
            : iconColor,
        size: size * 0.5,
      ),
    );
  }
}

/// Screen ka unwaan: icon badge + saaf bara title + subtitle.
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
        IconBadge(icon, size: 48),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: HW.screenTitle,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: HW.muted, fontSize: 13.5),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Saadi sabz progress patti.
class GoldProgressBar extends StatelessWidget {
  const GoldProgressBar({super.key, required this.value, this.height = 8});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: HW.primarySoft),
          FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(height: height, color: HW.primary),
          ),
        ],
      ),
    );
  }
}

/// Dua/Hadith card: safed satah, bayein sabz kinari, parhne mein asaan.
/// (IntrinsicHeight nahi: andar ExpansionTile khulne par woh
/// overflow deta tha.)
class DuaCard extends StatelessWidget {
  const DuaCard({super.key, required this.child, this.accent});
  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: HW.surface,
        borderRadius: BorderRadius.circular(HW.radius),
        border: Border.all(color: HW.border),
        boxShadow: [
          BoxShadow(
            color: HW.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(HW.radius),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(
                color: accent == HW.accent ? HW.accent : HW.primary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 18, 18),
              child: Material(color: Colors.transparent, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
