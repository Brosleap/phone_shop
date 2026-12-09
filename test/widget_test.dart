import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_shop/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App starts on the login page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: PhoneShopApp()));
    await tester.pumpAndSettle();

    expect(find.text('Phone Shop'), findsOneWidget);
    expect(find.text('ចូល'), findsOneWidget);
  });
}
