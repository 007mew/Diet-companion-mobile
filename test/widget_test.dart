import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recomp_mobile/main.dart';

void main() {
  testWidgets('BalanceBiteApp renders bottom navigation tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const BalanceBiteApp());
    await tester.pumpAndSettle();

    expect(find.text('BalanceBite'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Diet'), findsOneWidget);
    expect(find.text('Exercise'), findsOneWidget);
    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
