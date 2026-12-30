import 'dart:io';

import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/main.dart';
import 'package:family_tree_builder/notifications_sync.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = await File(f).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  const noto = '/usr/share/fonts/truetype/noto';
  await load('Poppins', [
    '$noto/NotoSans-Regular.ttf',
    '$noto/NotoSans-Medium.ttf',
    '$noto/NotoSans-SemiBold.ttf',
    '$noto/NotoSans-Bold.ttf',
  ]);
  await load('NotoNastaliqUrdu', [
    '$noto/NotoNastaliqUrdu-Regular.ttf',
    '$noto/NotoNastaliqUrdu-Bold.ttf',
  ]);
  await load('NotoSansArabic', [
    '$noto/NotoSansArabic-Regular.ttf',
    '$noto/NotoSansArabic-Bold.ttf',
  ]);
  await load('NotoSansDevanagari', [
    '$noto/NotoSansDevanagari-Regular.ttf',
    '$noto/NotoSansDevanagari-Bold.ttf',
  ]);
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      '${Platform.environment['HOME']}/workspace/tools/flutter';
  await load('MaterialIcons', [
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ]);
}

void main() {
  testWidgets('screenshots', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = const Size(980, 1950);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'ftb.onboardingSeen': true});
    final state = await AppState.load(demoName: 'Demo Family');
    await state.markOnboardingSeen();
    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.runAsync(() async {
      final context = tester.element(find.byType(MaterialApp));
      for (final id in [
        'ggp1',
        'ggp2',
        'gp1',
        'gp2',
        'p1',
        'p2',
        'a1',
        'c1',
        'c2',
      ]) {
        await precacheImage(AssetImage('assets/demo/$id.jpg'), context);
      }
    });
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/home-light.png',
      ),
    );

    // Dashboard scrolled: map preview + reminders.
    await tester.drag(find.byType(ListView).first, const Offset(0, -520));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/dashboard-light.png',
      ),
    );
    // Family map: pins/clusters + city list.
    await tester.tap(find.text('View map'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/map-light.png',
      ),
    );
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.scrollUntilVisible(
      find.text('Demo Family'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Demo Family').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/tree-light.png',
      ),
    );

    await tester.tap(find.text('Insights'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/insights-light.png',
      ),
    );

    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byIcon(Icons.people_outline).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/connect-light.png',
      ),
    );
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    // Photo albums + notification centre.
    await tester.scrollUntilVisible(find.text('Photo albums'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Photo albums'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../your_files/family-tree-screenshots/albums-light.png'));
    await tester.tap(find.text('Family gatherings'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../your_files/family-tree-screenshots/album-detail-light.png'));
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    // Family events list + event detail (RSVP + event album).
    await tester.scrollUntilVisible(find.text('Family events'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Family events'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../your_files/family-tree-screenshots/events-light.png'));
    await tester.scrollUntilVisible(find.text('Eid family gathering'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Eid family gathering'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../your_files/family-tree-screenshots/event-detail-light.png'));
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    state.notifications.insertAll(0, [
      AppNotification(id: 'shot-b', kind: 'birthday', title: 'Ayesha Khan',
          memberName: 'Ayesha Khan', daysAway: 3, years: 49),
      AppNotification(id: 'shot-a', kind: 'anniversary',
          title: 'Bilal Khan & Ayesha Khan',
          memberName: 'Bilal Khan & Ayesha Khan', daysAway: 5, years: 20),
      AppNotification(id: 'shot-n', kind: 'new_member', title: 'New Cousin',
          memberName: 'New Cousin'),
    ]);
    await tester.scrollUntilVisible(find.byIcon(Icons.notifications_outlined), -300,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.byIcon(Icons.notifications_outlined).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('../../your_files/family-tree-screenshots/notifications-light.png'));
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    // Settings light via popup menu
    await tester.tapAt(const Offset(465, 28));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Settings').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/settings-light.png',
      ),
    );

    await state.setThemeMode(ThemeMode.dark);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/settings-dark.png',
      ),
    );
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.scrollUntilVisible(find.text('Demo Family'), 400,
        scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Demo Family').last);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/tree-dark.png',
      ),
    );
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    await state.setThemeMode(ThemeMode.light);
    await state.setLocale(const Locale('ur'));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        '../../your_files/family-tree-screenshots/home-urdu.png',
      ),
    );
  });
}
