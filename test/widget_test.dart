import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recomp_mobile/main.dart';

void main() {
  testWidgets('BalanceBiteApp renders bottom navigation tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BalanceBiteApp());
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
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
  });
}
