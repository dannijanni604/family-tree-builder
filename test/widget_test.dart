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
    expect(state.trees.single.members, hasLength(7));

    await tester.pumpWidget(FamilyTreeApp(state: state));
    await tester.pumpAndSettle();

    // Home: localized title + seeded family.
    expect(find.text('My Families'), findsOneWidget);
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
}
