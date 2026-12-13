import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gofeira/core/routes/app_routes.dart';
import 'package:gofeira/core/theme/app_theme.dart';
import 'package:gofeira/features/seller/state/seller_controller.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('Seller: sign up, onboard, review, then dashboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final seller = SellerController();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            SellerScope(controller: seller, child: child!),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        onGenerateInitialRoutes: (_) => [
          AppRoutes.onGenerateRoute(
            const RouteSettings(name: AppRoutes.webRole),
          ),
        ],
      ),
    );
    await settle(tester);
    expect(find.text('How will you use Gofeira?'), findsOneWidget);
    await tester.tap(find.text('I’m a seller'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Create your vendor account'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Kemi Adeyemi');
    await tester.enterText(fields.at(1), 'Mama T Fresh');
    await tester.enterText(fields.at(2), 'kemi@example.com');
    await tester.enterText(fields.at(3), '8034567801');
    await tester.enterText(fields.at(4), 'Secret#123');
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Verify your email'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(find.text('Verify'));
    await settle(tester);
    await settle(tester);

    expect(find.text('What’s in your stall?'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tester.tap(find.text('Mile 12 Market').last);
    await settle(tester);
    await tester.tap(find.text('Tomatoes'));
    await tester.pump();
    await tester.ensureVisible(find.text('Continue'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Verify your stall, set up payouts'), findsOneWidget);
    await tester.tap(find.text('Upload ID and a photo of your stall'));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await settle(tester);
    await tester.tap(find.text('GTBank').last);
    await settle(tester);
    await tester.enterText(find.byType(TextField), '0123456789');
    await tester.pump();
    await tester.tap(find.text('Submit for review'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Your application is under review'), findsOneWidget);
    await tester.tap(find.text('Check status'));
    await settle(tester);
    expect(find.text('You’re approved, Kemi'), findsOneWidget);
    await tester.tap(find.text('Go to dashboard'));
    await settle(tester);
    await settle(tester);

    expect(find.text('Good morning, Kemi'), findsOneWidget);
    expect(find.text('Recent orders'), findsOneWidget);

    // Orders: open one, tick the checklist, accept it.
    await tester.tap(find.text('Orders').first);
    await settle(tester);
    expect(find.text('Your orders'), findsOneWidget);
    await tester.tap(find.text('#GF-20481'));
    await settle(tester);
    expect(find.text('Check before you accept'), findsOneWidget);
    await tester.tap(find.text('Everything is in stock'));
    await tester.tap(find.text('Produce is fresh and ready to pack'));
    await tester.pump();
    await tester.tap(find.text('Accept order'));
    await settle(tester);
    expect(find.text('Mark ready for pickup'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await settle(tester);
    expect(find.text('Preparing'), findsWidgets);

    // Inventory: add a product.
    await tester.tap(find.text('Inventory').first);
    await settle(tester);
    await tester.tap(find.text('Add product'));
    await settle(tester);
    final edit = find.byType(TextField);
    await tester.enterText(edit.at(0), 'Garden eggs');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await settle(tester);
    await tester.tap(find.text('Peppers').last);
    await settle(tester);
    await tester.enterText(edit.at(1), '2500');
    await tester.enterText(edit.at(2), '20');
    await tester.pump();
    await tester.tap(find.text('Add product').last);
    await settle(tester);
    expect(find.text('Garden eggs'), findsOneWidget);

    // The remaining tabs all render.
    for (final (tab, heading) in [
      ('Storefront', 'My storefront & market presence'),
      ('Earnings & payouts', 'Earnings & payouts'),
      ('Analytics', null),
      ('Markets', 'Good food starts in your local markets'),
      ('Notifications & settings', 'Notifications & settings'),
    ]) {
      await tester.tap(find.text(tab).first);
      await settle(tester);
      if (heading != null) expect(find.text(heading), findsWidgets);
    }

    // Markets: into a market, then compare.
    await tester.tap(find.text('Markets').first);
    await settle(tester);
    await tester.tap(find.text('Mile 12 Market').first);
    await settle(tester);
    await tester.tap(find.text('Compare prices'));
    await settle(tester);
    expect(find.text('Compare Roma tomatoes, fairly'), findsOneWidget);
  });

  testWidgets('Seller dashboard pages fit a narrow window', (tester) async {
    tester.view.physicalSize = const Size(700, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final seller = SellerController()..signIn();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) =>
            SellerScope(controller: seller, child: child!),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        onGenerateInitialRoutes: (_) => [
          AppRoutes.onGenerateRoute(
            const RouteSettings(name: AppRoutes.sellerDashboard),
          ),
        ],
      ),
    );
    await settle(tester);
    await settle(tester);

    for (final tab in [
      'Orders',
      'Inventory',
      'Storefront',
      'Earnings & payouts',
      'Analytics',
      'Markets',
      'Notifications & settings',
    ]) {
      await tester.tap(find.byTooltip('Menu'));
      await settle(tester);
      await tester.tap(find.text(tab).last);
      await settle(tester);
      await settle(tester);
    }
  });
}
