import 'package:flutter/material.dart';

import '../../features/auth/customer/create_password_screen.dart';
import '../../features/auth/customer/customer_login_screen.dart';
import '../../features/auth/customer/customer_signup_screen.dart';
import '../../features/auth/customer/forgot_password_screen.dart';
import '../../features/auth/customer/otp_verification_screen.dart';
import '../../features/auth/customer/password_reset_success_screen.dart';
import '../../features/auth/customer/reset_password_screen.dart';
import '../../features/customer/checkout/checkout_screen.dart';
import '../../features/customer/checkout/order_placed_screen.dart';
import '../../features/customer/checkout/payment_gateway_screen.dart';
import '../../features/customer/dashboard/customer_dashboard_screen.dart';
import '../../features/customer/location/choose_location_screen.dart';
import '../../features/customer/models/placed_order.dart';
import '../../features/customer/product/product_details_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/rider/auth/rider_create_password_screen.dart';
import '../../features/rider/auth/rider_forgot_password_screen.dart';
import '../../features/rider/auth/rider_login_screen.dart';
import '../../features/rider/auth/rider_signup_screen.dart';
import '../../features/rider/home/rider_home_screen.dart';
import '../../features/rider/jobs/delivery_job.dart';
import '../../features/rider/jobs/screens/delivery_screens.dart';
import '../../features/rider/jobs/screens/handover_failed_screen.dart';
import '../../features/rider/jobs/screens/job_details_screen.dart';
import '../../features/rider/jobs/screens/new_assignment_screen.dart';
import '../../features/rider/models/rider_application.dart';
import '../../features/rider/verification/review_application_screen.dart';
import '../../features/rider/welcome/rider_welcome_screen.dart';
import '../../features/role_selection/role_selection_screen.dart';
import '../../features/seller/auth/seller_auth_screens.dart';
import '../widgets/responsive.dart';
import '../../features/seller/dashboard/seller_shell.dart';
import '../../features/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String roleSelection = '/role-selection';

  // Customer auth
  static const String customerSignup = '/customer/signup';
  static const String customerOtp = '/customer/otp';
  static const String customerCreatePassword = '/customer/create-password';
  static const String customerLogin = '/customer/login';
  static const String customerForgotPassword = '/customer/forgot-password';
  static const String customerResetPassword = '/customer/reset-password';
  static const String customerPasswordResetSuccess =
      '/customer/password-reset-success';

  // Customer app
  static const String customerDashboard = '/customer/dashboard';
  static const String customerProduct = '/customer/product';
  static const String customerCheckout = '/customer/checkout';
  static const String customerPaymentGateway = '/customer/payment';
  static const String customerOrderPlaced = '/customer/order-placed';
  static const String customerLocation = '/customer/location';

  // Rider (driver)
  static const String riderWelcome = '/rider/welcome';
  static const String riderSignup = '/rider/signup';
  static const String riderOtp = '/rider/otp';
  static const String riderCreatePassword = '/rider/create-password';
  static const String riderLogin = '/rider/login';
  static const String riderForgotPassword = '/rider/forgot-password';
  static const String riderResetPassword = '/rider/reset-password';
  static const String riderPasswordResetSuccess =
      '/rider/password-reset-success';
  static const String riderHome = '/rider/home';
  static const String riderReviewApplication = '/rider/review-application';
  // Web: role choice and seller portal
  static const String webRole = '/web';
  static const String sellerSignup = '/seller/signup';
  static const String sellerVerify = '/seller/verify';
  static const String sellerStore = '/seller/store';
  static const String sellerPayouts = '/seller/payouts';
  static const String sellerReview = '/seller/review';
  static const String sellerLogin = '/seller/login';
  static const String sellerDashboard = '/seller/dashboard';

  static const String riderNewAssignment = '/rider/new-assignment';
  static const String riderJobDetails = '/rider/job-details';
  static const String riderOnTheWay = '/rider/on-the-way';
  static const String riderReachedCustomer = '/rider/reached-customer';
  static const String riderProofOfDelivery = '/rider/proof-of-delivery';
  static const String riderDelivered = '/rider/delivered';
  static const String riderOrderComplete = '/rider/order-complete';
  static const String riderHandoverFailed = '/rider/handover-failed';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _page(const SplashScreen(), settings);
      case onboarding:
        return _fade(const OnboardingScreen(), settings);
      case roleSelection:
        return _page(const RoleSelectionScreen(), settings);
      case customerSignup:
        return _page(const CustomerSignupScreen(), settings);
      case customerOtp:
        final args = settings.arguments as OtpArgs;
        return _page(OtpVerificationScreen(args: args), settings);
      case customerCreatePassword:
        return _page(const CreatePasswordScreen(), settings);
      case customerLogin:
        return _page(const CustomerLoginScreen(), settings);
      case customerForgotPassword:
        final email = settings.arguments as String? ?? '';
        return _page(ForgotPasswordScreen(initialEmail: email), settings);
      case customerResetPassword:
        final email = settings.arguments as String? ?? '';
        return _page(ResetPasswordScreen(email: email), settings);
      case customerPasswordResetSuccess:
        return _page(const PasswordResetSuccessScreen(), settings);
      case customerDashboard:
        return _fade(const CustomerDashboardScreen(), settings);
      case customerProduct:
        final args = settings.arguments as ProductDetailsArgs;
        return _page(ProductDetailsScreen(args: args), settings);
      case customerCheckout:
        return _page(const CheckoutScreen(), settings);
      case customerOrderPlaced:
        final order = settings.arguments as PlacedOrder;
        return _fade(OrderPlacedScreen(order: order), settings);
      case customerPaymentGateway:
        final args = settings.arguments as PaymentGatewayArgs;
        return _page(PaymentGatewayScreen(args: args), settings);
      case customerLocation:
        return _page(const ChooseLocationScreen(), settings);
      case riderWelcome:
        return _page(const RiderWelcomeScreen(), settings);
      case riderSignup:
        return _page(const RiderSignupScreen(), settings);
      case riderOtp:
        final args = settings.arguments as OtpArgs;
        return _page(OtpVerificationScreen(args: args), settings);
      case riderCreatePassword:
        final rider = settings.arguments as RiderApplication?;
        return _page(RiderCreatePasswordScreen(rider: rider), settings);
      case riderLogin:
        return _page(const RiderLoginScreen(), settings);
      case riderForgotPassword:
        return _page(const RiderForgotPasswordScreen(), settings);
      case riderResetPassword:
        final email = settings.arguments as String? ?? '';
        return _page(
          ResetPasswordScreen(email: email, forRider: true),
          settings,
        );
      case riderPasswordResetSuccess:
        return _page(
          const PasswordResetSuccessScreen(loginRoute: riderLogin),
          settings,
        );
      case riderHome:
        return _fade(const RiderHomeScreen(), settings);
      case riderReviewApplication:
        return _page(const ReviewApplicationScreen(), settings);
      case riderNewAssignment:
        return _page(
          NewAssignmentScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderJobDetails:
        return _page(
          JobDetailsScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderOnTheWay:
        return _page(
          OnTheWayScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderReachedCustomer:
        return _page(
          ReachedCustomerScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderProofOfDelivery:
        return _page(
          ProofOfDeliveryScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderDelivered:
        return _fade(
          DeliveredScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderOrderComplete:
        return _page(
          OrderCompleteScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case riderHandoverFailed:
        return _page(
          HandoverFailedScreen(job: settings.arguments as DeliveryJob),
          settings,
        );
      case webRole:
        return _page(const WebRoleScreen(), settings);
      case sellerSignup:
        return _page(const SellerSignupScreen(), settings);
      case sellerVerify:
        return _page(const SellerVerifyScreen(), settings);
      case sellerStore:
        return _page(const SellerStoreScreen(), settings);
      case sellerPayouts:
        return _page(const SellerPayoutsScreen(), settings);
      case sellerReview:
        return _page(const SellerReviewScreen(), settings);
      case sellerLogin:
        return _page(const SellerLoginScreen(), settings);
      case sellerDashboard:
        return _fade(const SellerShell(), settings);
      default:
        return _page(const SplashScreen(), settings);
    }
  }

  static MaterialPageRoute _page(Widget child, RouteSettings settings) =>
      MaterialPageRoute(
        builder: (_) => _fit(child, settings),
        settings: settings,
      );

  static PageRouteBuilder _fade(Widget child, RouteSettings settings) =>
      PageRouteBuilder(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => _fit(child, settings),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      );
}

/// Phone-shaped customer screens (product, checkout, sign in...) keep a
/// readable width in a wide browser. The dashboard handles its own layout,
/// and seller / web pages use the full window.
Widget _fit(Widget child, RouteSettings settings) {
  final name = settings.name ?? '';
  final phoneShaped =
      name.startsWith('/customer/') && name != AppRoutes.customerDashboard;
  return phoneShaped ? ContentWidth(child: child) : child;
}
