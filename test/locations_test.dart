import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/locations.dart';
import 'package:family_tree_builder/main.dart';
import 'package:family_tree_builder/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Member _m(
  String id,
  String name, {
  String city = '',
  String country = '',
  bool show = false,
  bool dead = false,
}) => Member(
  id: id,
  name: name,
  livingCity: city,
  livingCountry: country,
  showOnMap: show,
  deathDate: dead ? DateTime(2020) : null,
);

void main() {
  test('locations: opt-in only, grouped by city, biggest first', () {
    final tree = FamilyTree(
      id: 't',
      name: 'T',
      members: [
        _m('1', 'Bilal', city: 'Lahore', country: 'Pakistan', show: true),
        _m('2', 'Ayesha', city: 'lahore', country: 'Pakistan', show: true),
        _m('3', 'Sara', city: 'Dubai', country: 'UAE', show: true),
        _m('4', 'Shy', city: 'Karachi', country: 'Pakistan'),
        _m('5', 'NoCity', show: true),
        _m(
          '6',
          'Late',
          city: 'Lahore',
          country: 'Pakistan',
          show: true,
          dead: true,
        ),
      ],
    );
    final groups = familyLocations(tree);
    expect(groups.length, 2);
    expect(groups.first.city, 'Lahore');
    expect(groups.first.members.length, 2);
    expect(groups.first.coord, isNotNull);
    expect(locationCountryCount(tree), 2);
    expect(hiddenFromMapCount(tree), 2);
    expect(cityCoord('Hyderabad', 'India')!.lat, greaterThan(17));
    expect(cityCoord('Hyderabad', 'Pakistan')!.lat, lessThan(26));
    expect(cityCoord('Nowhereville'), isNull);
  });

  test('member json round-trips living location, default opt-out', () {
    final m = _m('1', 'Bilal', city: 'Lahore', country: 'Pakistan', show: true);
    final back = Member.fromJson(m.toJson());
    expect(back.livingCity, 'Lahore');
    expect(back.showOnMap, isTrue);
    expect(Member(id: 'x', name: 'X').showOnMap, isFalse);
    expect(demoTree('Demo').members.where((e) => e.showOnMap).length, 6);
  });

  testWidgets('dashboard + family map render with demo locations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(980, 1950);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
    final state = await AppState.load(demoName: 'Demo Family');
    await state.markOnboardingSeen();
    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Where relatives live'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('View map').first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('View map').first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('View map').first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Family map'), findsWidgets);
    expect(find.text('Lahore, Pakistan'), findsOneWidget);
    expect(find.text('Dubai, UAE'), findsOneWidget);
  });
}
