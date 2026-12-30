import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../locations.dart';
import '../models.dart';
import '../widgets/design.dart';
import '../widgets/tree_canvas.dart';
import 'member_screens.dart';

/// Where relatives are living — a stylized dotted world map with a pin
/// (cluster) per city, plus the list underneath. City-level only:
/// pins sit on city centres, exact homes are never stored or shown,
/// and a relative appears only after opting in (Member.showOnMap).
class FamilyMapScreen extends StatelessWidget {
  const FamilyMapScreen({super.key, required this.tree});
  final FamilyTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.familyMap)),
      body: HeritageBackground(child: FamilyMapView(tree: tree)),
    );
  }
}

class FamilyMapView extends StatefulWidget {
  const FamilyMapView({super.key, required this.tree, this.preview = false});
  final FamilyTree tree;

  /// Compact, non-interactive version for the dashboard card.
  final bool preview;

  @override
  State<FamilyMapView> createState() => _FamilyMapViewState();
}

class _FamilyMapViewState extends State<FamilyMapView> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = familyLocations(widget.tree);
    final map = _WorldMap(
      groups: groups,
      selected: _selected,
      onSelect: widget.preview
          ? null
          : (g) => setState(() => _selected = g?.label),
    );
    if (widget.preview) return map;
    final hidden = hiddenFromMapCount(widget.tree);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        Text(
          l10n.whereRelativesLive,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatPill(
              icon: Icons.location_city_rounded,
              label: l10n.citiesCount(groups.length),
            ),
            StatPill(
              icon: Icons.public_rounded,
              label: l10n.countriesCount(locationCountryCount(widget.tree)),
            ),
            StatPill(
              icon: Icons.people_rounded,
              label: l10n.relativesHere(
                groups.fold(0, (a, g) => a + g.members.length),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        map,
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lock_outline, size: 16, color: Heritage.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.mapPrivacyNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (groups.isEmpty)
          GlassCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const Medallion(icon: Icons.map_outlined, size: 58),
                const SizedBox(height: 12),
                Text(l10n.noMapLocations, textAlign: TextAlign.center),
              ],
            ),
          )
        else
          for (final g in groups) _groupCard(context, g),
        if (hidden > 0) ...[
          const SizedBox(height: 6),
          Text(
            l10n.hiddenFromMap(hidden),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _groupCard(BuildContext context, LocationGroup g) {
    final l10n = AppLocalizations.of(context);
    final selected = _selected == g.label;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      onTap: () => setState(() => _selected = selected ? null : g.label),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected
                      ? Heritage.goldGradient
                      : Heritage.heroGradient(Theme.of(context).brightness),
                  border: Border.all(color: Heritage.goldLight, width: 1.4),
                ),
                child: const Icon(
                  Icons.place_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.label,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      l10n.relativesHere(g.members.length),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${g.members.length}',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: Heritage.gold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in g.members)
                ActionChip(
                  avatar: MemberAvatar(member: m, radius: 12),
                  label: Text(m.name),
                  onPressed: () => showMemberDetail(context, widget.tree, m),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dotted world map (code-drawn, no tile service) with city pins.
class _WorldMap extends StatelessWidget {
  const _WorldMap({required this.groups, this.selected, this.onSelect});
  final List<LocationGroup> groups;
  final String? selected;
  final ValueChanged<LocationGroup?>? onSelect;

  // Crop to the inhabited band so pins get room.
  static const _latTop = 78.0, _latBottom = -58.0;

  static Offset _project(CityCoord c, Size size) => Offset(
    (c.lng + 180) / 360 * size.width,
    (_latTop - c.lat) / (_latTop - _latBottom) * size.height,
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pinned = groups.where((g) => g.coord != null).toList();
    return Container(
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF0A2E3A), Color(0xFF062B20), Color(0xFF041F18)]
              : const [Color(0xFFDDEEE6), Color(0xFFF3EAD3), Color(0xFFE4F0E2)],
        ),
        border: Border.all(color: Heritage.gold.withValues(alpha: .45)),
        boxShadow: [
          BoxShadow(
            color: Heritage.emeraldDeep.withValues(alpha: dark ? .4 : .16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, 300);
            // Spiderfy: push overlapping pins apart (biggest cluster
            // stays put) so nearby cities never hide each other.
            final placed = <(LocationGroup, Offset)>[];
            final sorted = [...pinned]
              ..sort((a, b) => b.members.length.compareTo(a.members.length));
            for (final g in sorted) {
              var at = _project(g.coord!, size);
              for (var i = 0; i < 24; i++) {
                final clash = placed.where((p) => (p.$2 - at).distance < 54);
                if (clash.isEmpty) break;
                final angle = i * 2.4;
                at =
                    _project(g.coord!, size) +
                    Offset(math.cos(angle), math.sin(angle)) * (30 + i * 7);
              }
              placed.add((g, at));
            }
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LandPainter(dark: dark, project: _project),
                  ),
                ),
                for (final (g, at) in placed) _pin(context, g, at),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _pin(BuildContext context, LocationGroup g, Offset at) {
    final isSel = selected == g.label;
    final r = 13.0 + math.min(g.members.length, 8) * 1.6;
    return Positioned(
      left: at.dx - 44,
      top: at.dy - r - 22,
      width: 88,
      child: GestureDetector(
        onTap: onSelect == null ? null : () => onSelect!(isSel ? null : g),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: isSel
                    ? Heritage.gold
                    : Heritage.emeraldDeep.withValues(alpha: .88),
              ),
              child: Text(
                g.city,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: r * 2,
              height: r * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSel
                    ? Heritage.goldGradient
                    : const LinearGradient(
                        colors: [Heritage.jade, Heritage.emerald],
                      ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Heritage.emeraldDeep.withValues(alpha: .45),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                '${g.members.length}',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: r * .85,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simplified continent outlines as (lng, lat) polygons, drawn as dots.
const _land = <List<(double, double)>>[
  // North America
  [
    (-168, 66),
    (-140, 70),
    (-125, 71),
    (-110, 68),
    (-95, 69),
    (-85, 66),
    (-80, 62),
    (-78, 58),
    (-65, 50),
    (-55, 47),
    (-65, 44),
    (-70, 42),
    (-74, 39),
    (-76, 35),
    (-80, 32),
    (-81, 26),
    (-84, 30),
    (-89, 30),
    (-94, 29),
    (-97, 26),
    (-97, 22),
    (-94, 18),
    (-90, 21),
    (-87, 16),
    (-83, 9),
    (-79, 9),
    (-83, 15),
    (-88, 14),
    (-92, 15),
    (-97, 16),
    (-102, 18),
    (-105, 20),
    (-110, 24),
    (-114, 29),
    (-117, 33),
    (-122, 37),
    (-124, 46),
    (-130, 54),
    (-150, 60),
    (-165, 60),
  ],
  // South America
  [
    (-79, 9),
    (-72, 12),
    (-64, 10),
    (-52, 5),
    (-44, -3),
    (-35, -8),
    (-39, -13),
    (-40, -21),
    (-48, -26),
    (-52, -33),
    (-58, -39),
    (-62, -41),
    (-65, -45),
    (-67, -50),
    (-68, -55),
    (-71, -54),
    (-73, -46),
    (-73, -37),
    (-71, -30),
    (-70, -20),
    (-75, -15),
    (-79, -8),
    (-80, -4),
    (-77, 4),
  ],
  // Africa
  [
    (-6, 35),
    (10, 37),
    (20, 32),
    (30, 31),
    (33, 27),
    (35, 23),
    (39, 20),
    (43, 12),
    (48, 11),
    (51, 12),
    (48, 5),
    (42, -2),
    (40, -10),
    (38, -18),
    (35, -24),
    (32, -29),
    (27, -34),
    (19, -35),
    (16, -29),
    (14, -22),
    (12, -15),
    (13, -10),
    (9, -2),
    (9, 4),
    (-8, 5),
    (-13, 8),
    (-17, 15),
    (-16, 20),
    (-13, 28),
    (-9, 32),
  ],
  // Europe + Asia (one landmass, simplified)
  [
    (-9, 43),
    (-2, 44),
    (0, 46),
    (-5, 48),
    (0, 50),
    (5, 53),
    (8, 55),
    (8, 57),
    (12, 56),
    (18, 56),
    (21, 55),
    (24, 58),
    (28, 59),
    (30, 60),
    (28, 66),
    (32, 70),
    (45, 68),
    (60, 69),
    (75, 72),
    (90, 75),
    (105, 77),
    (120, 73),
    (140, 72),
    (160, 70),
    (178, 66),
    (178, 64),
    (162, 60),
    (156, 51),
    (142, 50),
    (141, 42),
    (135, 35),
    (129, 33),
    (122, 31),
    (120, 25),
    (110, 20),
    (109, 15),
    (107, 9),
    (104, 2),
    (100, 6),
    (98, 10),
    (94, 17),
    (91, 22),
    (88, 22),
    (84, 19),
    (80, 15),
    (77, 8),
    (73, 16),
    (70, 21),
    (66, 25),
    (61, 25),
    (57, 27),
    (52, 26),
    (50, 29),
    (48, 30),
    (43, 12),
    (39, 21),
    (35, 28),
    (36, 36),
    (30, 36),
    (27, 37),
    (23, 36),
    (19, 40),
    (15, 38),
    (16, 40),
    (12, 44),
    (7, 44),
    (3, 43),
    (3, 42),
    (0, 39),
    (-2, 37),
    (-6, 36),
    (-9, 37),
    (-9, 43),
  ],
  // Britain / Ireland / Japan / SE-Asia islands (rough)
  [(-5, 50), (-3, 53), (-5, 55), (-3, 58), (-1, 57), (1, 52), (-1, 51)],
  [(-10, 52), (-6, 52), (-6, 55), (-10, 54)],
  [
    (130, 31),
    (133, 34),
    (137, 35),
    (140, 36),
    (141, 40),
    (142, 44),
    (140, 43),
    (139, 38),
    (135, 34),
    (131, 33),
  ],
  [
    (95, 5),
    (100, 0),
    (105, -5),
    (110, -7),
    (115, -8),
    (120, -9),
    (125, -9),
    (120, -5),
    (112, -2),
    (105, 0),
    (98, 3),
  ],
  // Australia + NZ
  [
    (113, -22),
    (114, -28),
    (115, -34),
    (118, -35),
    (124, -33),
    (130, -32),
    (135, -35),
    (138, -36),
    (140, -38),
    (145, -38),
    (150, -37),
    (153, -30),
    (153, -25),
    (151, -20),
    (146, -19),
    (143, -15),
    (142, -11),
    (141, -13),
    (141, -17),
    (136, -15),
    (135, -12),
    (132, -11),
    (130, -13),
    (126, -14),
    (122, -17),
    (118, -20),
    (114, -21),
  ],
  [
    (167, -45),
    (172, -41),
    (174, -37),
    (178, -38),
    (176, -40),
    (174, -42),
    (169, -46),
  ],
];

bool _inside(double lng, double lat, List<(double, double)> poly) {
  var inside = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final (xi, yi) = poly[i];
    final (xj, yj) = poly[j];
    if ((yi > lat) != (yj > lat) &&
        lng < (xj - xi) * (lat - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}

class _LandPainter extends CustomPainter {
  _LandPainter({required this.dark, required this.project});
  final bool dark;
  final Offset Function(CityCoord, Size) project;

  @override
  void paint(Canvas canvas, Size size) {
    // Graticule.
    final grid = Paint()
      ..color = (dark ? Colors.white : Heritage.emerald).withValues(alpha: .07)
      ..strokeWidth = 1;
    for (var lng = -150; lng < 180; lng += 30) {
      final x = project(CityCoord(0, lng.toDouble()), size).dx;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var lat = -30; lat < 78; lat += 30) {
      final y = project(CityCoord(lat.toDouble(), 0), size).dy;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    // Land dots.
    final dot = Paint()
      ..color = (dark ? Heritage.mint : Heritage.emerald).withValues(
        alpha: dark ? .38 : .34,
      );
    final gold = Paint()..color = Heritage.gold.withValues(alpha: .5);
    var row = 0;
    for (var lat = 76.0; lat > -58; lat -= 2.6, row++) {
      for (var lng = -180.0 + (row.isOdd ? 1.3 : 0); lng < 180; lng += 2.6) {
        if (!_land.any((p) => _inside(lng, lat, p))) continue;
        final at = project(CityCoord(lat, lng), size);
        canvas.drawCircle(at, 1.7, (lng + lat).round() % 17 == 0 ? gold : dot);
      }
    }
  }

  @override
  bool shouldRepaint(_LandPainter old) => old.dark != dark;
}
