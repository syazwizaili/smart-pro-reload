import 'package:flutter/material.dart';
import 'package:flutter_custom_icons/flutter_custom_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_pro_reload/src/app/app.dart';
import 'package:smart_pro_reload/src/core/storage/in_memory_local_storage.dart';
import 'package:smart_pro_reload/src/core/storage/local_storage_provider.dart';

void main() {
  testWidgets('shows the welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartProReloadApp()));
    await tester.pumpAndSettle();

    expect(find.text('Your laundry\nwallet, upgraded'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('navigates to phone number screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartProReloadApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your phone number'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
  });

  testWidgets('continues to name step after five phone digits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SmartProReloadApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsNothing);

    await tester.enterText(find.byType(EditableText), '12345');
    await tester.pumpAndSettle();

    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('+60 12345'), findsOneWidget);
    expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
  });

  testWidgets('stores account and redirects to dashboard', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStorageProvider.overrideWithValue(storage)],
        child: const SmartProReloadApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '12345');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'Amin');
    await tester.pumpAndSettle();

    expect(find.text('Submit'), findsOneWidget);

    await tester.tap(find.text('Submit'));
    await tester.pump();

    expect(find.text('Creating your account'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3800));

    expect(find.text('Success, Your account is ready'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Welcome, Amin'), findsOneWidget);
    expect(find.byIcon(FluentIcons.notification), findsOneWidget);
    expect(find.text('Main'), findsWidgets);
    expect(find.text('Credit Balance'), findsOneWidget);
    expect(find.text('24.80'), findsOneWidget);
    expect(find.text('pts'), findsWidgets);
    expect(find.text('Reload'), findsOneWidget);
    expect(find.text('RFID Cards'), findsOneWidget);
    expect(find.byIcon(FluentIcons.receipt_text), findsOneWidget);
    expect(find.byIcon(FluentIcons.profile), findsOneWidget);

    await tester.tap(find.text('Reload'));
    await tester.pumpAndSettle();
    expect(find.text('Choose reload package'), findsOneWidget);
    expect(find.text('Reload RM100'), findsOneWidget);
    expect(find.text('Get 110 pts credit'), findsOneWidget);
    await tester.drag(find.byType(Scrollable), const Offset(0, -360));
    await tester.pumpAndSettle();
    expect(find.text('Enter custom amount'), findsOneWidget);
    expect(find.text('Pay RM100'), findsOneWidget);

    await tester.tap(find.text('Enter custom amount'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your reload amount'), findsOneWidget);
    expect(find.text('Reload RM100'), findsNothing);
    expect(find.text('Pay'), findsOneWidget);

    for (final key in ['2', '5', '.', '5', '0']) {
      await tester.tap(find.text(key));
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.pumpAndSettle();
    expect(find.text('Pay RM25.50'), findsOneWidget);

    await tester.tap(find.text('Pay RM25.50'));
    await tester.pump(const Duration(milliseconds: 650));
    expect(
      find.byKey(const ValueKey('reload-payment-spinner')),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('SPR-20260722-1004'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Credit Balance'), findsOneWidget);
    expect(find.text('50.30'), findsOneWidget);

    await tester.tap(find.byIcon(FluentIcons.notification));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Reload completed'), findsOneWidget);

    await tester.tap(find.text('Reload completed'));
    await tester.pumpAndSettle();
    expect(find.text('Reload completed'), findsOneWidget);
    expect(find.textContaining('50.00 pts'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byIcon(FluentIcons.receipt_text), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);

    await tester.tap(find.byIcon(FluentIcons.arrow_left_2));
    await tester.pumpAndSettle();
    expect(find.text('Credit Balance'), findsOneWidget);

    final account = await storage.readJson('onboarding.account');
    expect(account?['phoneNumber'], '+60 12345');
    expect(account?['name'], 'Amin');
  });

  testWidgets('dashboard switches bottom navigation tabs', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [localStorageProvider.overrideWithValue(storage)],
        child: const SmartProReloadApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '12345');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Amin');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(FluentIcons.receipt_text));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsWidgets);
    expect(find.byIcon(FluentIcons.notification), findsNothing);
    expect(find.text('Search transactions'), findsOneWidget);
    expect(find.text('Wallet reload'), findsWidgets);
    expect(find.text('RFID card reload'), findsWidgets);
    expect(find.text('Failed'), findsWidgets);

    await tester.tap(find.text('Wallet reload').first);
    await tester.pumpAndSettle();
    expect(find.text('SPR-20260727-1008'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.byIcon(FluentIcons.arrow_left_2), findsNothing);
    expect(find.byIcon(FluentIcons.receipt_text), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Search transactions'), findsOneWidget);

    await tester.tap(find.byIcon(FluentIcons.profile));
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Update profile'), findsOneWidget);
    expect(find.text('Change phone number'), findsOneWidget);
    expect(find.text('RFID cards'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Biometrics'), findsOneWidget);
    expect(find.text('FAQ'), findsOneWidget);
    expect(find.text('Terms & Conditions'), findsOneWidget);
    expect(find.text('Privacy Policies'), findsOneWidget);

    await tester.drag(find.byType(Scrollable), const Offset(0, -260));
    await tester.pumpAndSettle();

    expect(find.text('Logout'), findsOneWidget);
  });
}
