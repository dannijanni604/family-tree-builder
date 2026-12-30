import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import 'photo_picker.dart';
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Heritage.goldLight, base, Heritage.emerald],
          ),
          boxShadow: [
            BoxShadow(
              color: base.withValues(alpha: .45),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: brightness == Brightness.dark
                ? Heritage.emeraldNight
                : Colors.white,
          ),
          child: SizedBox(
            width: radius * 2,
            height: radius * 2,
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: avatarColor(member.name, brightness),
                    child: Center(
                      child: Text(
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
                  if (memberPhotoProvider(photo) != null)
                    Image(
                      image: memberPhotoProvider(photo)!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                ],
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
class TreeCanvas extends StatefulWidget {
  const TreeCanvas({super.key, required this.tree, required this.onTapMember});

  final FamilyTree tree;
  final void Function(Member member) onTapMember;

  @override
  State<TreeCanvas> createState() => _TreeCanvasState();
}

class _TreeCanvasState extends State<TreeCanvas> {
  final _controller = TransformationController();
  bool _fitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final layout = TreeLayout(widget.tree);
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final generations =
        layout.positions.map((p) => p.generation).toSet().toList()..sort();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              _LegendItem(
                color: scheme.brightness == Brightness.dark
                    ? Heritage.mint
                    : Heritage.emerald,
                label: l10n.parentsChildren,
                arrow: true,
              ),
              _LegendItem(
                color: Heritage.gold,
                label: l10n.spouseLink,
                heart: true,
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!_fitted && constraints.maxWidth > 0) {
                _fitted = true;
                final scale = (constraints.maxWidth / (layout.width + 64))
                    .clamp(0.25, 1.0);
                _controller.value = Matrix4.identity()
                  ..scaleByDouble(scale, scale, scale, 1);
              }
              return InteractiveViewer(
                transformationController: _controller,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(240),
                minScale: 0.25,
                maxScale: 2.5,
                child: SizedBox(
                  width: layout.width + 64,
                  height: layout.height,
                  child: Stack(
                    children: [
                      for (final gen in generations)
                        Positioned(
                          left: 4,
                          top:
                              layout.positions
                                  .firstWhere((p) => p.generation == gen)
                                  .y +
                              layout.nodeHeight / 2 -
                              10,
                          width: 56,
                          child: Text(
                            l10n.generationLabel(gen + 1),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      Positioned(
                        left: 64,
                        top: 0,
                        width: layout.width,
                        height: layout.height,
                        child: CustomPaint(
                          painter: _ConnectorPainter(
                            tree: widget.tree,
                            layout: layout,
                            spouseColor: Heritage.gold,
                            lineColor: scheme.brightness == Brightness.dark
                                ? Heritage.mint.withValues(alpha: .8)
                                : Heritage.emerald.withValues(alpha: .75),
                          ),
                        ),
                      ),
                      for (final pos in layout.positions)
                        Positioned(
                          left: pos.x + 64,
                          top: pos.y,
                          width: layout.nodeWidth,
                          height: layout.nodeHeight,
                          child: _PersonCard(
                            member: pos.member,
                            onTap: () => widget.onTapMember(pos.member),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.arrow = false,
    this.heart = false,
  });
  final Color color;
  final String label;
  final bool arrow;
  final bool heart;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 34,
          height: 14,
          child: CustomPaint(
            painter: _LegendPainter(color: color, arrow: arrow, heart: heart),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _LegendPainter extends CustomPainter {
  _LegendPainter({
    required this.color,
    required this.arrow,
    required this.heart,
  });
  final Color color;
  final bool arrow;
  final bool heart;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(1, size.height / 2),
      Offset(size.width - 6, size.height / 2),
      paint,
    );
    if (arrow) {
      final path = Path()
        ..moveTo(size.width, size.height / 2)
        ..lineTo(size.width - 9, size.height / 2 - 5)
        ..lineTo(size.width - 9, size.height / 2 + 5)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }
    if (heart) {
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        5,
        Paint()..color = color,
      );
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        2,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_LegendPainter old) =>
      old.color != color || old.arrow != arrow || old.heart != heart;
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
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [const Color(0xFF173528), const Color(0xFF0C2118)]
              : [Colors.white, tint.withValues(alpha: .35)],
        ),
        border: Border.all(
          color: Heritage.gold.withValues(alpha: .45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Heritage.emeraldDeep.withValues(alpha: dark ? .5 : .16),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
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
                MemberAvatar(member: member, radius: 21),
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
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final glowPaint = Paint()
      ..color = lineColor.withValues(alpha: .16)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    void drawPath(Path path) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, linePaint);
    }

    void dot(Offset at, double r, Color color) =>
        canvas.drawCircle(at, r, Paint()..color = color);

    // Spouse links: a short gold line between the facing card edges,
    // with a heart-dot in the middle. Never crosses a card.
    final drawnCouples = <String>{};
    final coupleMidpoints = <String, Offset>{};
    for (final member in tree.members) {
      final spouse = tree.byId(member.spouseId);
      if (spouse == null) continue;
      final key = ([member.id, spouse.id]..sort()).join('|');
      if (!drawnCouples.add(key)) continue;
      final a = layout.positionOf(member.id);
      final b = layout.positionOf(spouse.id);
      if (a == null || b == null) continue;
      final left = _center(a).dx <= _center(b).dx ? a : b;
      final right = identical(left, a) ? b : a;
      final y = (_center(left).dy + _center(right).dy) / 2;
      final start = Offset(left.x + layout.nodeWidth, y);
      final end = Offset(right.x, y);
      if (end.dx > start.dx) canvas.drawLine(start, end, spousePaint);
      final mid = Offset((_center(a).dx + _center(b).dx) / 2, y);
      coupleMidpoints[key] = mid;
      dot(mid, 8, spouseColor.withValues(alpha: .28));
      dot(mid, 5, spouseColor);
      dot(mid, 2.2, Colors.white);
    }

    // Parent -> children "family bus" connectors. Children of the same
    // parent(s) share one horizontal bus, so sibling lines never cross
    // diagonally: drop from the couple midpoint (or single parent),
    // run along the bus, then straight down into each child with an
    // arrowhead at the child's card.
    final groups = <String, List<Member>>{};
    for (final member in tree.members) {
      if (member.fatherId == null && member.motherId == null) continue;
      final key = '${member.fatherId ?? ''}|${member.motherId ?? ''}';
      groups.putIfAbsent(key, () => []).add(member);
    }
    // Stagger bus lanes per child generation so buses of different
    // families in the same gap do not sit on top of each other.
    final laneByGroup = <String, int>{};
    final groupsByGen = <int, List<String>>{};
    for (final entry in groups.entries) {
      final childPos = layout.positionOf(entry.value.first.id);
      if (childPos == null) continue;
      groupsByGen.putIfAbsent(childPos.generation, () => []).add(entry.key);
    }
    for (final keys in groupsByGen.values) {
      keys.sort();
      for (var i = 0; i < keys.length; i++) {
        laneByGroup[keys[i]] = i % 3;
      }
    }

    for (final entry in groups.entries) {
      final children =
          entry.value
              .map((m) => layout.positionOf(m.id))
              .whereType<NodePosition>()
              .toList()
            ..sort((a, b) => _center(a).dx.compareTo(_center(b).dx));
      if (children.isEmpty) continue;
      final sample = entry.value.first;
      final father = layout.positionOf(sample.fatherId ?? '');
      final mother = layout.positionOf(sample.motherId ?? '');
      final Offset origin;
      if (father != null && mother != null) {
        final key = ([sample.fatherId!, sample.motherId!]..sort()).join('|');
        origin =
            coupleMidpoints[key] ??
            Offset(
              (_center(father).dx + _center(mother).dx) / 2,
              _bottom(father).dy,
            );
      } else if (father != null) {
        origin = _bottom(father);
      } else if (mother != null) {
        origin = _bottom(mother);
      } else {
        continue;
      }
      final childTop = children.map((c) => c.y).reduce((a, b) => a < b ? a : b);
      final lane = laneByGroup[entry.key] ?? 0;
      final busY = childTop - 16 - lane * 11;
      final childCenters = children.map((c) => _center(c).dx).toList();
      final busLeft = [
        origin.dx,
        ...childCenters,
      ].reduce((a, b) => a < b ? a : b);
      final busRight = [
        origin.dx,
        ...childCenters,
      ].reduce((a, b) => a > b ? a : b);

      // Drop from parents to the bus, with rounded corner.
      final drop = Path()..moveTo(origin.dx, origin.dy);
      if ((busY - origin.dy).abs() > 1) {
        drop.lineTo(origin.dx, busY);
      }
      drawPath(drop);
      dot(origin, 4, spouseColor);

      // Horizontal bus.
      if (busRight - busLeft > 1) {
        drawPath(
          Path()
            ..moveTo(busLeft, busY)
            ..lineTo(busRight, busY),
        );
      }
      dot(Offset(origin.dx, busY), 4, lineColor);

      // Straight drops into each child, arrowhead at the card top.
      for (final child in children) {
        final target = _top(child);
        drawPath(
          Path()
            ..moveTo(target.dx, busY)
            ..lineTo(target.dx, target.dy - 7),
        );
        dot(Offset(target.dx, busY), 3.6, lineColor);
        final arrow = Path()
          ..moveTo(target.dx, target.dy)
          ..lineTo(target.dx - 6, target.dy - 10)
          ..lineTo(target.dx + 6, target.dy - 10)
          ..close();
        canvas.drawPath(arrow, Paint()..color = Heritage.gold);
      }
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.tree != tree ||
      old.layout.positions.length != layout.positions.length ||
      old.lineColor != lineColor ||
      old.spouseColor != spouseColor;
}
