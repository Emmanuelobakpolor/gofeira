import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gofeira/core/routes/app_routes.dart';
import 'package:gofeira/core/theme/app_theme.dart';
import 'package:gofeira/core/widgets/primary_button.dart';
import 'package:gofeira/features/customer/dashboard/customer_dashboard_screen.dart';
import 'package:gofeira/features/customer/data/mock_catalog.dart';
import 'package:gofeira/features/customer/models/product.dart';
import 'package:gofeira/features/customer/state/shop_controller.dart';
import 'package:gofeira/features/rider/state/rider_controller.dart';
import 'package:gofeira/main.dart';

/// The blinking OTP cursor never settles, so pump a fixed duration instead
/// of pumpAndSettle while it is on screen.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

/// Starts the app directly on [route], skipping the splash timer.
Widget appAt(String route, {ShopController? shop}) => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => ShopScope(
    controller: shop ?? ShopController(),
    child: RiderScope(controller: RiderController(), child: child!),
  ),
  onGenerateRoute: AppRoutes.onGenerateRoute,
  onGenerateInitialRoutes: (_) => [
    AppRoutes.onGenerateRoute(RouteSettings(name: route)),
  ],
);

void main() {
  riderTests();

  testWidgets('Signup: splash to account created', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GofeiraApp());

    // Splash moves on to onboarding by itself.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 1500));

    // Onboarding: two slides, swiped through, then Continue to App.
    expect(find.text('Skip'), findsOneWidget);
    expect(find.textContaining('Ready-to-Eat Meals'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.textContaining('packed with care'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    await tester.tap(find.text('Continue to App'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    // Role selection.
    await tester.tap(find.text('Sign up as a Customer'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Signup.
    await tester.enterText(find.byType(TextField).at(0), 'John Olamide');
    await tester.enterText(find.byType(TextField).at(1), 'johnola@gmail.com');
    await tester.pump();
    await tester.tap(find.text('Verify email'));
    await settle(tester);

    // OTP: a wrong code shows the error, the mock code moves on.
    expect(find.textContaining('johnola@gmail.com'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '111111');
    await tester.pump();
    expect(find.text('Incorrect otp. Use correct otp'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    // Secure account: Next unlocks once rules are met and passwords match.
    expect(find.text('You will need a password'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'secret12');
    await tester.enterText(find.byType(TextField).at(1), 'secret1');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Account Created Successful'), findsNothing);

    await tester.enterText(find.byType(TextField).at(1), 'secret12');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Account Created Successful'), findsOneWidget);

    await tester.tap(find.text('Proceed to Dashboard'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerDashboardScreen), findsOneWidget);

    // Let the error toast timer finish.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Forgot password: login to password changed', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(appAt(AppRoutes.customerLogin));
    expect(find.bySemanticsLabel('Gofeira'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'johnola@gmail.com');
    await tester.tap(find.text('Forgot Password'));
    await tester.pumpAndSettle();

    // Email carries over from the login screen.
    expect(find.text('Forgot password 🔒'), findsOneWidget);
    expect(find.text('johnola@gmail.com'), findsOneWidget);
    await tester.tap(find.text('Send code'));
    await settle(tester);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();

    expect(find.text('New password'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'NewPass#1');
    await tester.enterText(find.byType(TextField).at(1), 'NewPass#1');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Great! Your password has been changed'), findsOneWidget);
    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Gofeira'), findsOneWidget);
  });

  testWidgets('Home: choose a mode, order in bulk, switch to retail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController();
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();

    // First launch asks for a mode; Continue waits for a choice.
    expect(find.text('How do you want to shop?'), findsOneWidget);
    await tester.tap(find.text('Wholesale').last);
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.wholesale);
    expect(find.text('Min. 5 bags'), findsWidgets);

    // + opens the bulk sheet at the minimum order with tier pricing.
    await tester.tap(find.bySemanticsLabel('Add').first);
    await tester.pumpAndSettle();
    expect(find.text('5–19 bags'), findsOneWidget);
    expect(find.text('₦182,500'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pump();
    expect(find.text('₦219,000'), findsOneWidget);
    await tester.tap(find.text('Add to bulk order'));
    await tester.pumpAndSettle();
    expect(shop.cartCount, 1);
    expect(shop.cartLines.single.qty, 6);

    // Switching with a wholesale basket asks first; keeping it changes nothing.
    await tester.tap(find.text('Retail').first);
    await tester.pumpAndSettle();
    expect(find.text('Switch to Retail?'), findsOneWidget);
    expect(find.textContaining('(1 item)'), findsOneWidget);
    await tester.tap(find.text('Keep wholesale'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.wholesale);
    expect(shop.cartCount, 1);

    // Confirming clears the basket and swaps prices and hero copy.
    await tester.tap(find.text('Retail').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch to Retail'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.retail);
    expect(shop.cartCount, 0);
    expect(find.text('Real food.\nReally fresh.'), findsOneWidget);
    expect(find.text('Min. 5 bags'), findsNothing);
    expect(find.text('Retail', findRichText: true), findsWidgets);

    // Undo restores the mode and the cleared basket.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.wholesale);
    expect(shop.cartLines.single.qty, 6);

    // Let the toast timers finish.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('Product details: pick a size and quantity', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController()..setMode(ShopMode.retail);
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Premium Grain Rice').first);
    await tester.pumpAndSettle();
    expect(find.text('Size'), findsOneWidget);
    expect(find.text('₦25,590'), findsOneWidget);

    await tester.tap(find.text('Large · 8 kg'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('Add to cart · ₦79,800'), findsOneWidget);

    await tester.tap(find.text('Add to cart · ₦79,800'));
    await tester.pumpAndSettle();
    final line = shop.cartLines.single;
    expect(line.size!.unit, 'Bag · 8 kg');
    expect(line.qty, 2);

    // The basket button leaves the page and opens the Cart tab.
    await tester.tap(find.byTooltip('Basket'));
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Cart: remove, schedule, then check out', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController()..setMode(ShopMode.retail);
    final catalogue = {
      for (final p in [..._products]) p.id: p,
    };
    shop
      ..addToCart(catalogue['tomatoes']!, ShopMode.retail, 2)
      ..addToCart(catalogue['rice']!, ShopMode.retail, 1)
      ..addToCart(catalogue['onions']!, ShopMode.retail, 1);
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('3 items added to your cart.'), findsOneWidget);

    // Removing asks first.
    await tester.tap(find.byTooltip('Remove').last);
    await tester.pumpAndSettle();
    expect(find.text('Remove Red Onions?'), findsOneWidget);
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(shop.cartCount, 2);
    // 2 x ₦4,200 tomatoes + ₦25,590 rice + ₦1,500 delivery.
    expect(find.text('₦35,490'), findsOneWidget);

    // Schedule a delivery slot.
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Schedule delivery'), findsOneWidget);
    await tester.tap(find.textContaining('Confirm '));
    await tester.pumpAndSettle();
    expect(shop.schedule, isNotNull);
    expect(find.text(shop.schedule!.label), findsOneWidget);

    // Prepare: cleaning on by default (2 x ₦250), add Cook for me.
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('₦35,990'), findsOneWidget);
    await tester.ensureVisible(find.text('Cook for me'));
    await tester.tap(find.text('Cook for me'));
    await tester.pumpAndSettle();
    expect(find.text('What should we cook?'), findsOneWidget);
    expect(find.text('₦38,490'), findsOneWidget);

    // Per-item cleaning: switching one item off drops ₦250.
    await tester.drag(find.byType(ListView).last, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose per item'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₦38,240'), findsOneWidget);

    // Delivery, then Review & pay lists the chosen services.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Delivery'), findsWidgets);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Review & pay'), findsOneWidget);
    expect(find.text('Cook for me · Jollof rice, 4 servings'), findsOneWidget);
    expect(find.text('Card — 4242'), findsOneWidget);

    // Payment method sheet: transfer isn't available yet.
    await tester.tap(find.text('Change').last);
    await tester.pumpAndSettle();
    expect(find.text('Coming soon'), findsOneWidget);
    await tester.tap(find.text('Use this method'));
    await tester.pumpAndSettle();

    // Gateway: a declined card stays put, a good one places the order.
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    final payButton = find.widgetWithText(PrimaryButton, 'Pay NGN 38,240.00');
    expect(payButton, findsOneWidget);
    await tester.tap(find.text('Declined'));
    await tester.pump();
    await tester.tap(payButton);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(find.text('This card was declined. Try another card.'), findsOne);

    await tester.tap(find.text('Success'));
    await tester.pump();
    await tester.tap(payButton);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(find.text('Payment successful'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    // Order placed: the tracker follows the services chosen.
    expect(find.text('Order placed!'), findsOneWidget);
    expect(find.text('Cleaning & packing'), findsOneWidget);
    expect(find.text('Jollof rice for 4, cooked fresh'), findsOneWidget);
    expect(shop.cartIsEmpty, isTrue);
    expect(shop.orders, hasLength(1));

    // Track order opens the Orders tab on this order.
    await tester.tap(find.text('Track order'));
    await tester.pumpAndSettle();
    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('Order #${shop.orders.single.number}'), findsOneWidget);
    expect(find.text('Out for delivery'), findsOneWidget);
  });

  testWidgets('Saved: unliking removes an item, with undo', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController()..setMode(ShopMode.retail);
    shop
      ..toggleSaved(_products.firstWhere((p) => p.id == 'tomatoes'))
      ..toggleSaved(_products.firstWhere((p) => p.id == 'rice'));
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Items'), findsOneWidget);
    expect(find.text('2 items from Ikeja markets'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Remove from saved').first);
    await tester.pumpAndSettle();
    expect(find.text('1 item from Ikeja markets'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 items from Ikeja markets'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.bySemanticsLabel('Remove from saved').first);
      await tester.pumpAndSettle();
    }
    expect(find.text('Nothing saved yet'), findsOneWidget);
    // Wait for the Undo snackbar to clear the button.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Browse markets'));
    await tester.pumpAndSettle();
    expect(find.text('Hot🔥 Deals For You'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Account: switch mode, change location, log out', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController()..setMode(ShopMode.retail);
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('JOHN OLAMIDE'), findsOneWidget);

    // An empty basket switches straight away.
    await tester.tap(find.text('Wholesale'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.wholesale);

    // Saved items -> Switch location -> Abuja, Wuse.
    await tester.tap(find.text('Saved items'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing saved yet'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Where are you shopping from?'), findsOneWidget);
    await tester.tap(find.text('Abuja (FCT)'));
    await tester.pumpAndSettle();
    expect(find.text('City or area in Abuja'), findsOneWidget);
    await tester.tap(find.text('Wuse'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm your location'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();

    // Home opens and asks for the mode again.
    expect(shop.location.label, 'Wuse, Abuja');
    expect(find.text('How do you want to shop?'), findsOneWidget);
    await tester.tap(find.text('Retail').last);
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(shop.mode, ShopMode.retail);
    expect(find.text('Wuse, Abuja'), findsOneWidget);

    // Log out asks first, then returns to sign in.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log Out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Gofeira'), findsOneWidget);
  });

  testWidgets('Wholesale basket: minimum order fix', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final shop = ShopController()..setMode(ShopMode.wholesale);
    final tomatoes = _products.firstWhere((p) => p.id == 'tomatoes');
    shop.addToCart(tomatoes, ShopMode.wholesale, 1);
    await tester.pumpWidget(appAt(AppRoutes.customerDashboard, shop: shop));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Your bulk order'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Minimum order not met'), findsOneWidget);
    await tester.tap(find.text('Add 1 crate'));
    await tester.pumpAndSettle();
    expect(shop.cartLines.single.qty, 2);
    expect(shop.lineBelowMinimum, isNull);
  });
}

void riderTests() {
  testWidgets('Rider: welcome to application dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // The welcome photo and OTP cursor animate forever, so pump fixed
    // durations instead of pumpAndSettle.
    await tester.pumpWidget(appAt(AppRoutes.roleSelection));
    await tester.tap(find.text('Sign up as a Driver'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    expect(find.text('Fresh from market.\nDelivered with care.'), findsOne);

    await tester.tap(find.text('Become a Gofeira rider'));
    await settle(tester);
    expect(find.text('Let’s get you started'), findsOneWidget);

    // Create account waits for a full name, a 10-digit number and an email.
    await tester.enterText(find.byType(TextField).at(0), 'Chidi Okafor');
    await tester.enterText(find.byType(TextField).at(1), '08034567801');
    await tester.pump();
    expect(find.text('803 456 7801'), findsOneWidget);
    await tester.tap(find.text('Create account'));
    await settle(tester);
    expect(find.text('Let’s get you started'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).at(2),
      'chidi.okafor@example.com',
    );
    await tester.pump();
    await tester.tap(find.text('Create account'));
    await settle(tester);

    // OTP goes to the phone.
    expect(find.text('Verify your phone'), findsOneWidget);
    expect(find.text('Check your SMS'), findsOneWidget);
    expect(find.textContaining('+234 803 456 7801'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '111111');
    await tester.pump();
    expect(find.text('Incorrect otp. Use correct otp'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);

    // Password, then the success sheet and the application dashboard.
    expect(find.text('Next: verify your identity'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Ride2work!');
    await tester.enterText(find.byType(TextField).at(1), 'Ride2work!');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Account Created Successful'), findsOneWidget);
    await tester.tap(find.text('Proceed to Dashboard'));
    await settle(tester);

    // Verification: both documents unlock Submit application.
    expect(find.text('Upload documents'), findsOneWidget);
    for (final (upload, source) in [
      ('Upload ID photos', 'Take photos'),
      ('Upload licence', 'Choose from gallery'),
    ]) {
      await tester.tap(find.text(upload));
      await settle(tester);
      await tester.tap(find.text(source));
      await settle(tester);
    }
    expect(find.text('Ready to submit'), findsOneWidget);
    await tester.tap(find.text('Submit application'));
    await settle(tester);

    // Review waits for the confirmation tick.
    expect(find.text('Review your application'), findsOneWidget);
    await tester.tap(find.text('Submit rider application'));
    await settle(tester);
    expect(find.text('Review your application'), findsOneWidget);
    await tester.tap(find.textContaining('These details'));
    await tester.pump();
    await tester.tap(find.text('Submit rider application'));
    await settle(tester);
    expect(find.text('You’re in the review queue'), findsOneWidget);

    // The dashboard stays locked until a status check approves.
    await tester.tap(find.text('Proceed to dashboard'));
    await settle(tester);
    expect(find.text('Application under review'), findsOneWidget);
    await tester.tap(find.text('Check status'));
    await settle(tester);
    await settle(tester);
    expect(find.text('You’re approved, Chidi'), findsOneWidget);
    await tester.tap(find.text('Proceed to Dashboard'));
    await settle(tester);
    expect(find.text('You’re offline'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('You’re online'), findsOneWidget);

    // An offer turns up a few seconds after going online.
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Live offer'), findsOneWidget);
    await tester.tap(find.text('Review assignment'));
    await settle(tester);
    await settle(tester);
    expect(find.text('A fresh delivery for you'), findsOneWidget);
    await tester.tap(find.text('Accept assignment'));
    await settle(tester);
    await settle(tester);

    // Collect both pickups, then start the delivery.
    expect(find.text('Your collection route'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Collected at Balogun Hub'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Collected at Balogun Hub'));
    await tester.tap(find.text('Collected at Mile 12 Market'));
    await tester.pump();
    await tester.tap(find.text('Start delivery'));
    await settle(tester);
    await settle(tester);
    expect(find.text('On your way to Ikeja'), findsOneWidget);
    await tester.tap(find.text('I’ve reached the customer'));
    await settle(tester);
    await settle(tester);
    expect(find.text('You’ve reached the customer'), findsOneWidget);
    await tester.tap(find.text('Continue to handover'));
    await settle(tester);
    await settle(tester);

    // A wrong code is refused; the right one with both checks completes.
    expect(find.text('Request for code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1111');
    await tester.tap(find.textContaining('has received the order'));
    await tester.tap(find.textContaining('good condition'));
    await tester.pump();
    await tester.tap(find.text('Confirm delivery'));
    await tester.pump();
    expect(find.text('Incorrect code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '4821');
    await tester.pump();
    await tester.tap(find.text('Confirm delivery'));
    await settle(tester);
    await settle(tester);
    expect(find.text('Delivered with care'), findsOneWidget);
    await tester.tap(find.text('Send receipt to buyer'));
    await settle(tester);
    await settle(tester);
    expect(find.text('Buyer receipt confirmed'), findsOneWidget);
    await tester.tap(find.text('Back to home'));
    await settle(tester);
    await settle(tester);
    expect(find.text('₦4,200'), findsWidgets);

    // Offline again so no offer timer is left running.
    await tester.tap(find.byType(Switch));
    await tester.pump();
  });

  testWidgets('Rider: sign in, then reset a forgotten password', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(appAt(AppRoutes.riderWelcome));
    await settle(tester);
    await tester.tap(find.text('I already have an account'));
    await settle(tester);
    expect(find.text('Welcome back'), findsOneWidget);

    // Forgot password: email, OTP, new password, back to rider sign in.
    await tester.tap(find.text('Forgot password?'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'chidi@example.com');
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    expect(find.text('You will need a password'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'NewRide#1');
    await tester.enterText(find.byType(TextField).at(1), 'NewRide#1');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(find.text('Great! Your password has been changed'), findsOneWidget);
    await tester.tap(find.text('Back to Login'));
    await settle(tester);
    expect(find.text('Welcome back'), findsOneWidget);

    // Sign in lands an existing rider on the dashboard.
    await tester.enterText(find.byType(TextField).at(0), '08034567801');
    await tester.enterText(find.byType(TextField).at(1), 'NewRide#1');
    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.textContaining('Chidi'), findsWidgets);
    expect(find.text('You’re offline'), findsOneWidget);
  });
}

const _products = MockCatalog.products;
