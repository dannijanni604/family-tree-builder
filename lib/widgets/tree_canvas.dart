import 'package:material_ui/material_ui.dart';

import '../models.dart';
import 'design.dart';

/// Deterministic avatar colour from a name (original, code-drawn feel).
Color avatarColor(String name, Brightness brightness) {
  const hues = [160.0, 200.0, 265.0, 20.0, 330.0, 45.0, 120.0, 285.0];
  var hash = 0;
  for (final unit in name.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return HSLColor.fromAHSL(
    1,
    hues[hash % hues.length],
    0.45,
    brightness == Brightness.dark ? 0.38 : 0.72,
  ).toColor();
}

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.member, this.radius = 22});

  final Member member;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final photo = member.allPhotos.isEmpty ? null : member.allPhotos.first;
    final base = avatarColor(member.name, brightness);
    return Semantics(
      label: member.name,
      image: photo != null,
      child: Container(
        padding: EdgeInsets.all(radius > 20 ? 3 : 2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Heritage.goldLight, base, Heritage.emerald],
          ),
          boxShadow: [
            BoxShadow(color: base.withValues(alpha: .45),
                blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: brightness == Brightness.dark
                ? Heritage.emeraldNight : Colors.white,
          ),
          child: CircleAvatar(
        radius: radius,
        backgroundColor: avatarColor(member.name, brightness),
        backgroundImage: photo != null && photo.startsWith('http')
            ? NetworkImage(photo)
            : null,
        onBackgroundImageError: photo != null && photo.startsWith('http')
            ? (_, _) {}
            : null,
        child: photo != null && photo.startsWith('http')
            ? null
            : Text(
                member.initials,
                style: TextStyle(
                  fontSize: radius * 0.72,
                  fontWeight: FontWeight.w700,
                  color: brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black87,
                ),
              ),
          ),
        ),
      ),
    );
  }
}

/// Pan/zoom family-tree canvas: generation rows, spouse + parent/child
/// connectors painted behind tappable person cards.
class TreeCanvas extends StatelessWidget {
  const TreeCanvas({super.key, required this.tree, required this.onTapMember});

  final FamilyTree tree;
  final void Function(Member member) onTapMember;

  @override
  Widget build(BuildContext context) {
    final layout = TreeLayout(tree);
    final scheme = Theme.of(context).colorScheme;
    return InteractiveViewer(
      constrained: false,
      boundaryMargin: const EdgeInsets.all(240),
      minScale: 0.25,
      maxScale: 2.5,
      child: SizedBox(
        width: layout.width,
        height: layout.height,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ConnectorPainter(
                  tree: tree,
                  layout: layout,
                  spouseColor: Heritage.gold,
                  lineColor: scheme.brightness == Brightness.dark ? Heritage.mint.withValues(alpha: .65) : Heritage.emerald.withValues(alpha: .55),
                ),
              ),
            ),
            for (final pos in layout.positions)
              Positioned(
                left: pos.x,
                top: pos.y,
                width: layout.nodeWidth,
                height: layout.nodeHeight,
                child: _PersonCard(
                  member: pos.member,
                  onTap: () => onTapMember(pos.member),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final tint = avatarColor(member.name, theme.brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: dark
              ? [const Color(0xFF173528), const Color(0xFF0C2118)]
              : [Colors.white, tint.withValues(alpha: .35)],
        ),
        border: Border.all(color: Heritage.gold.withValues(alpha: .45), width: 1.2),
        boxShadow: [
          BoxShadow(color: Heritage.emeraldDeep.withValues(alpha: dark ? .5 : .16),
              blurRadius: 16, offset: const Offset(0, 7)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MemberAvatar(member: member, radius: 18),
              const SizedBox(height: 4),
              Text(
                member.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (member.yearsLabel.isNotEmpty)
                Text(
                  member.yearsLabel,
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter({
    required this.tree,
    required this.layout,
    required this.spouseColor,
    required this.lineColor,
  });

  final FamilyTree tree;
  final TreeLayout layout;
  final Color spouseColor;
  final Color lineColor;

  Offset _center(NodePosition p) =>
      Offset(p.x + layout.nodeWidth / 2, p.y + layout.nodeHeight / 2);
  Offset _top(NodePosition p) => Offset(p.x + layout.nodeWidth / 2, p.y);
  Offset _bottom(NodePosition p) =>
      Offset(p.x + layout.nodeWidth / 2, p.y + layout.nodeHeight);

  @override
  void paint(Canvas canvas, Size size) {
    final spousePaint = Paint()
      ..color = spouseColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final glowPaint = Paint()
      ..color = lineColor.withValues(alpha: .18)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Spouse links (drawn once per couple).
    final drawnCouples = <String>{};
    for (final member in tree.members) {
      final spouse = tree.byId(member.spouseId);
      if (spouse == null) continue;
      final key = ([member.id, spouse.id]..sort()).join('|');
      if (!drawnCouples.add(key)) continue;
      final a = layout.positionOf(member.id);
      final b = layout.positionOf(spouse.id);
      if (a == null || b == null) continue;
      canvas.drawLine(_center(a), _center(b), spousePaint);
      // Small heart-dot at the couple midpoint, where children drop from.
      final mid = (_center(a) + _center(b)) / 2;
      canvas.drawCircle(mid, 7, Paint()..color = spouseColor.withValues(alpha: .25));
      canvas.drawCircle(mid, 4.5, Paint()..color = spouseColor);
      canvas.drawCircle(mid, 2, Paint()..color = Colors.white);
    }

    // Parent -> child elbow connectors. When both parents are known the
    // line drops from the couple midpoint; otherwise from the one parent.
    for (final member in tree.members) {
      final child = layout.positionOf(member.id);
      if (child == null) continue;
      final father = layout.positionOf(member.fatherId ?? '');
      final mother = layout.positionOf(member.motherId ?? '');
      final Offset origin;
      if (father != null && mother != null) {
        origin = (_center(father) + _center(mother)) / 2;
      } else if (father != null) {
        origin = _bottom(father);
      } else if (mother != null) {
        origin = _bottom(mother);
      } else {
        continue;
      }
      final target = _top(child);
      final bend = (target.dy - origin.dy).abs() * .55;
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..cubicTo(origin.dx, origin.dy + bend, target.dx, target.dy - bend,
            target.dx, target.dy);
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);
      canvas.drawCircle(target, 3.5, Paint()..color = Heritage.gold);
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.tree != tree ||
      old.layout.positions.length != layout.positions.length ||
      old.lineColor != lineColor ||
      old.spouseColor != spouseColor;
}
