import 'package:family_tree_builder/app_state.dart';
import 'package:family_tree_builder/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app seeds demo family and opens tree canvas', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    expect(state.trees, hasLength(1));
    expect(state.trees.single.members, hasLength(9));

    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.pumpAndSettle();

    // Home: localized title + seeded family.
    expect(find.text('My Family'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Demo Family'), 300,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Demo Family'), findsOneWidget);

    // Open the family -> tree canvas with person cards.
    await tester.tap(find.text('Demo Family'));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed Khan'), findsOneWidget);
    expect(find.text('Noor Khan'), findsOneWidget);

    // Tap a person -> detail sheet with relatives.
    await tester.tap(find.text('Ahmed Khan'));
    await tester.pumpAndSettle();
    expect(find.text('Fatima Khan'), findsWidgets);

    // Switch locale to Urdu (RTL) and confirm UI re-localizes.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await state.setLocale(const Locale('ur'));
    await tester.pumpAndSettle();
    expect(find.text('شجرہ'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.text('شجرہ')));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('theme toggle and locale font apply and persist', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load(demoName: 'Demo Family');
    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.pumpAndSettle();
    MaterialApp app() => tester.widget(find.byType(MaterialApp));
    expect(app().theme?.textTheme.bodyMedium?.fontFamily, 'Poppins');
    await state.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(app().themeMode, ThemeMode.dark);
    expect(app().darkTheme?.brightness, Brightness.dark);
    await state.setLocale(const Locale('hi'));
    await tester.pumpAndSettle();
    expect(app().theme?.textTheme.bodyMedium?.fontFamily, 'NotoSansDevanagari');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ftb.themeMode'), 'dark');
    expect(prefs.getString('ftb.locale'), 'hi');
  });
}
