import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recomp_mobile/main.dart';

void main() {
  testWidgets('BalanceBiteApp renders bottom navigation tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BalanceBiteApp(showSplash: false));
    await tester.pumpAndSettle();

    final navBar = find.byKey(const Key('bottom_nav'));
    expect(find.text('BalanceBite'), findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.text('Today')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Diet')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Exercise')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Sleep')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Settings')),
      findsOneWidget,
    );

    // Default Meals schedule should start clean without forced prefilled meals.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Diet')));
    await tester.pumpAndSettle();
    expect(
      find.text('No meals added yet — build your menu below'),
      findsOneWidget,
    );

    // Sleep & Biometrics renders the new recovery summary and untruncated Uric Acid field.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Sleep')));
    await tester.pumpAndSettle();
    expect(find.text('Circadian & Recovery'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Uric Acid (mg/dL)'),
      300,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('Uric Acid (mg/dL)'), findsOneWidget);

    // Settings renders the updated personalization header & vibrant palette cards.
    await tester.tap(find.descendant(of: navBar, matching: find.text('Settings')));
    await tester.pumpAndSettle();
    expect(find.text('Personalize & Goals'), findsOneWidget);
    expect(find.text('Appearance & Vibe'), findsOneWidget);
  });

  testWidgets('BalanceBiteApp shows splash screen before main shell',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BalanceBiteApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Smart Recomp & Uric-Acid Companion'), findsOneWidget);
    expect(find.byKey(const Key('bottom_nav')), findsNothing);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('bottom_nav')), findsOneWidget);

    // Swiping left navigates cleanly from Today -> Diet and updates the header pill.
    expect(find.text('Focus'), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('Fuel'), findsOneWidget);
  });
}
