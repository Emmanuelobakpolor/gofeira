import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/web_frame.dart';
import 'features/customer/state/shop_controller.dart';
import 'features/rider/state/rider_controller.dart';
import 'features/seller/state/seller_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const GofeiraApp());
}

/// Set when the buyer app runs inside the React web page, which already
/// handles the splash, onboarding, Buyer / Seller choice and buyer sign up and
/// sign in, so the app starts on the dashboard.
const _embedded = bool.fromEnvironment('EMBEDDED');

class GofeiraApp extends StatefulWidget {
  const GofeiraApp({super.key});

  @override
  State<GofeiraApp> createState() => _GofeiraAppState();
}

class _GofeiraAppState extends State<GofeiraApp> {
  final _shop = ShopController();
  final _rider = RiderController();
  final _seller = SellerController();
  final _frame = WebFrameObserver();

  @override
  void dispose() {
    _shop.dispose();
    _rider.dispose();
    _seller.dispose();
    _frame.fullWidth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gofeira',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateInitialRoutes: _embedded
          ? (_) => [
              AppRoutes.onGenerateRoute(
                const RouteSettings(name: AppRoutes.customerDashboard),
              ),
            ]
          : null,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      navigatorObservers: [_frame],
      builder: (context, child) => ShopScope(
        controller: _shop,
        child: RiderScope(
          controller: _rider,
          child: SellerScope(
            controller: _seller,
            // Embedded in the React page the app lays itself out for the
            // window width, so it must not be squeezed into a phone frame.
            child: _embedded
                ? child!
                : ValueListenableBuilder<bool>(
                    valueListenable: _frame.fullWidth,
                    builder: (context, full, _) =>
                        WebFrame(fullWidth: full, child: child!),
                  ),
          ),
        ),
      ),
    );
  }
}
