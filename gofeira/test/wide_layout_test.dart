import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gofeira/core/routes/app_routes.dart';
import 'package:gofeira/core/theme/app_theme.dart';
import 'package:gofeira/features/customer/dashboard/widgets/dashboard_nav_bar.dart';
import 'package:gofeira/features/customer/state/shop_controller.dart';
import 'package:gofeira/features/rider/state/rider_controller.dart';

Widget _app() => MaterialApp(
  theme: AppTheme.light,
  builder: (context, child) => ShopScope(
    controller: ShopController(),
    child: RiderScope(controller: RiderController(), child: child!),
  ),
  onGenerateRoute: AppRoutes.onGenerateRoute,
  onGenerateInitialRoutes: (_) => [
    AppRoutes.onGenerateRoute(
      const RouteSettings(name: AppRoutes.customerDashboard),
    ),
  ],
);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('Wide window: sidebar instead of the bottom bar', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await _settle(tester);

    expect(find.byType(DashboardSideNav), findsOneWidget);
    expect(find.byType(DashboardNavBar), findsNothing);

    // Switching tabs from the sidebar works.
    await tester.tap(
      find.descendant(
        of: find.byType(DashboardSideNav),
        matching: find.text('Saved'),
      ),
    );
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Phone window: bottom bar, no sidebar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());
    await _settle(tester);

    expect(find.byType(DashboardNavBar), findsOneWidget);
    expect(find.byType(DashboardSideNav), findsNothing);
  });
}
