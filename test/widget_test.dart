import 'package:flutter_test/flutter_test.dart';
import 'package:shopee_uas_app/main.dart';

void main() {
  testWidgets('ShopeeUasApp renders catalog shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ShopeeUasApp());
    expect(find.text('Shopee'), findsOneWidget);
  });
}
