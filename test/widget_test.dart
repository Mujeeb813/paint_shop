import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paint_shop/main.dart';

void main() {
  testWidgets('SettingsScreen renders correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PaintShopApp());

    // Verify AppBar title.
    expect(find.text('Settings'), findsOneWidget);

    // Verify visible section titles.
    expect(find.text('General'), findsOneWidget);
    expect(find.text('Billing'), findsOneWidget);

    // Verify some visible tile titles.
    expect(find.text('Workshop Name'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Invoice Prefix'), findsOneWidget);

    // Scroll to reveal bottom content.
    await tester.scrollUntilVisible(
      find.text('Version 1.0.0'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Verify version footer is now visible.
    expect(find.text('Version 1.0.0'), findsOneWidget);
  });
}
