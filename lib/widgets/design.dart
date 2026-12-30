import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Premium heritage design system: deep emerald + antique gold + warm cream,
/// glass surfaces, soft mesh gradients and a code-drawn tree motif.
abstract final class Heritage {
  static const emerald = Color(0xFF0B6B4F);
  static const emeraldDeep = Color(0xFF063D2E);
  static const emeraldNight = Color(0xFF041F18);
  static const jade = Color(0xFF1FA37C);
  static const mint = Color(0xFF9FE8C8);
  static const gold = Color(0xFFC9973F);
  static const goldLight = Color(0xFFE8C87E);
  static const cream = Color(0xFFFBF6EA);
  static const parchment = Color(0xFFF3EAD3);
  static const ink = Color(0xFF17251E);
  static const rose = Color(0xFFC96F5A);

  static LinearGradient heroGradient(Brightness b) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: b == Brightness.dark
        ? const [Color(0xFF0A4A36), Color(0xFF062B20), Color(0xFF0B1F2A)]
        : const [Color(0xFF0E7A5A), Color(0xFF0A5C44), Color(0xFF123E3A)],
    stops: const [0, .55, 1],
  );

  static LinearGradient goldGradient = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, Color(0xFF9A6E24)],
  );

  static LinearGradient pageGradient(Brightness b) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: b == Brightness.dark
        ? const [Color(0xFF07150F), Color(0xFF0A1F17), Color(0xFF08131C)]
        : const [Color(0xFFFFFBF0), Color(0xFFF6EFDB), Color(0xFFEAF3E8)],
  );
}

/// Full-page mesh-gradient backdrop with blurred colour orbs + faint
/// decorative tree branches in the corners.
class HeritageBackground extends StatelessWidget {
  const HeritageBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: Heritage.pageGradient(
        Theme.of(context).brightness,
      )),
      child: Stack(
        children: [
          Positioned(
            top: -120, right: -80,
            child: _Orb(size: 300, color: Heritage.jade.withValues(alpha: dark ? .20 : .22)),
          ),
          Positioned(
            top: 220, left: -140,
            child: _Orb(size: 280, color: Heritage.gold.withValues(alpha: dark ? .13 : .18)),
          ),
          Positioned(
            bottom: -100, right: -60,
            child: _Orb(size: 260, color: Heritage.rose.withValues(alpha: dark ? .10 : .12)),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BranchPainter(
                  color: (dark ? Heritage.mint : Heritage.emerald)
                      .withValues(alpha: dark ? .07 : .06),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    ),
  );
}

/// Decorative branching tree motif (recursive branches + leaf dots).
class _BranchPainter extends CustomPainter {
  _BranchPainter({required this.color});
  final Color color;

  void _branch(Canvas c, Offset o, double angle, double len, double w, int depth) {
    if (depth == 0 || len < 4) {
      c.drawCircle(o, 3.2, Paint()..color = color.withValues(alpha: color.a * 1.8));
      return;
    }
    final end = o + Offset(math.cos(angle) * len, math.sin(angle) * len);
    c.drawLine(o, end, Paint()
      ..color = color
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round);
    _branch(c, end, angle - .42, len * .74, w * .7, depth - 1);
    _branch(c, end, angle + .38, len * .74, w * .7, depth - 1);
    _branch(c, end, angle + .02, len * .66, w * .6, depth - 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _branch(canvas, Offset(size.width - 10, size.height), -math.pi / 2 - .25, 80, 4, 5);
    _branch(canvas, Offset(6, size.height), -math.pi / 2 + .3, 56, 3.5, 4);
  }

  @override
  bool shouldRepaint(_BranchPainter old) => old.color != color;
}

/// Frosted glass card with gold-tinted hairline border + soft shadow.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.padding, this.onTap, this.margin});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(24);
    final content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: dark
                  ? [Colors.white.withValues(alpha: .09), Colors.white.withValues(alpha: .035)]
                  : [Colors.white.withValues(alpha: .82), Colors.white.withValues(alpha: .55)],
            ),
            border: Border.all(
              color: dark
                  ? Heritage.goldLight.withValues(alpha: .22)
                  : Heritage.gold.withValues(alpha: .28),
            ),
          ),
          child: onTap == null
              ? Padding(padding: padding ?? const EdgeInsets.all(18), child: child)
              : InkWell(
                  borderRadius: radius,
                  onTap: onTap,
                  child: Padding(padding: padding ?? const EdgeInsets.all(18), child: child),
                ),
        ),
      ),
    );
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Heritage.emeraldDeep.withValues(alpha: dark ? .35 : .10),
            blurRadius: 24, offset: const Offset(0, 10),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// Gradient icon medallion with gold ring.
class Medallion extends StatelessWidget {
  const Medallion({super.key, required this.icon, this.size = 52, this.gradient});
  final IconData icon;
  final double size;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient ?? Heritage.heroGradient(Theme.of(context).brightness),
        border: Border.all(color: Heritage.goldLight.withValues(alpha: .85), width: 1.6),
        boxShadow: [
          BoxShadow(color: Heritage.emerald.withValues(alpha: dark ? .45 : .28),
              blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * .48),
    );
  }
}

/// Small gold stat pill used in hero / cards.
class StatPill extends StatelessWidget {
  const StatPill({super.key, required this.icon, required this.label, this.onDark = false});
  final IconData icon;
  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = onDark || dark ? Heritage.goldLight : Heritage.emeraldDeep;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: onDark
            ? Colors.white.withValues(alpha: .14)
            : (dark ? Colors.white.withValues(alpha: .07) : Heritage.parchment.withValues(alpha: .8)),
        border: Border.all(color: Heritage.gold.withValues(alpha: onDark ? .45 : .35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: onDark ? Colors.white : fg,
            fontWeight: FontWeight.w600, fontSize: 12.5)),
      ]),
    );
  }
}

/// Section heading with gold rule.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.icon, this.trailing});
  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 12),
      child: Row(children: [
        if (icon != null) ...[
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: Heritage.goldGradient,
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(child: Text(title,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
        ?trailing,
      ]),
    );
  }
}

/// Decorative tree illustration for hero (canopy circles + trunk + roots).
class TreeMotif extends StatelessWidget {
  const TreeMotif({super.key, this.size = 150});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size, size),
    painter: _TreeMotifPainter(),
  );
}

class _TreeMotifPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 150;
    Offset p(double x, double y) => Offset(x * s, y * s);
    // Canopy: layered translucent circles.
    final canopy = <(double, double, double, Color)>[
      (75, 42, 34, Heritage.jade.withValues(alpha: .55)),
      (48, 58, 26, Heritage.mint.withValues(alpha: .45)),
      (102, 58, 26, Heritage.goldLight.withValues(alpha: .40)),
      (75, 66, 30, Heritage.emerald.withValues(alpha: .55)),
      (58, 38, 18, Heritage.goldLight.withValues(alpha: .35)),
      (94, 36, 16, Heritage.mint.withValues(alpha: .5)),
    ];
    for (final (x, y, r, c) in canopy) {
      canvas.drawCircle(p(x, y), r * s, Paint()..color = c);
    }
    // Gold fruit dots.
    for (final (x, y) in [(55, 48), (78, 34), (98, 52), (66, 66), (88, 70), (75, 52)]) {
      canvas.drawCircle(p(x.toDouble(), y.toDouble()), 3.4 * s,
          Paint()..color = Heritage.goldLight);
    }
    // Trunk + branches.
    final bark = Paint()
      ..color = const Color(0xFF8A5A33)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(75, 128), p(75, 82), bark..strokeWidth = 9 * s);
    canvas.drawLine(p(75, 96), p(54, 72), bark..strokeWidth = 5 * s);
    canvas.drawLine(p(75, 92), p(98, 68), bark..strokeWidth = 5 * s);
    canvas.drawLine(p(75, 84), p(75, 60), bark..strokeWidth = 4 * s);
    // Roots.
    final root = Paint()
      ..color = Heritage.goldLight.withValues(alpha: .8)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.4 * s;
    canvas.drawLine(p(75, 128), p(52, 142), root);
    canvas.drawLine(p(75, 128), p(75, 144), root);
    canvas.drawLine(p(75, 128), p(98, 142), root);
    // Ground arc.
    canvas.drawArc(
      Rect.fromCenter(center: p(75, 140), width: 110 * s, height: 22 * s),
      0, math.pi, false,
      Paint()
        ..color = Heritage.goldLight.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
