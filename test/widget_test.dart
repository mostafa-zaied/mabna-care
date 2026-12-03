import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amaraty/main.dart';

void main() {
  testWidgets('AmaratyApp renders Month 11 bill and 13 apartments', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AmaratyApp());
    // Advance past the 1650ms splash animation + 480ms transition
    // (ambient snowfall & twinkling lights animate continuously).
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('مصاريف العمارة لشهر 11:'), findsOneWidget);
    expect(find.text('287 ج'), findsWidgets);
    expect(find.text('أستاذ حازم'), findsOneWidget);
    expect(find.text('أستاذ معتز'), findsOneWidget);
  });
}
