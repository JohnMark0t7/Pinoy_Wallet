import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinoy_wallet/main.dart';

void main() {
  testWidgets('register, transfer demo funds, log out, and log back in', (
    tester,
  ) async {
    await tester.pumpWidget(const PinoyWalletApp());

    await tester.enterText(find.byType(TextFormField).at(0), 'Ana Santos');
    await tester.enterText(find.byType(TextFormField).at(1), '09171234567');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret123');
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    expect(find.text('₱12,500.00'), findsOneWidget);
    await tester.tap(find.text('Send money'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '09981234567');
    await tester.enterText(find.byType(TextFormField).at(1), '1000');
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(find.text('-₱1,000.00'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('₱11,500.00'), findsOneWidget);

    await tester.tap(find.text('Send money'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '09981234567');
    await tester.enterText(find.byType(TextFormField).at(1), '20000');
    await tester.tap(find.text('Review transfer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('₱11,500.00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '09171234567');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();

    expect(find.text('₱11,500.00'), findsOneWidget);
  });
}
