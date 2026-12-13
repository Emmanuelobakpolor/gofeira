import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../routes/app_routes.dart';
import '../theme/app_colors.dart';

/// Keeps the buyer app at phone width, centred, when it runs in a wide
/// browser window, so it looks the same as the mobile app. The web entry
/// and the seller portal use the full window.
///
/// Wraps the whole Navigator, so dialogs, bottom sheets and toasts stay
/// inside the frame too. The widget structure never changes, so switching
/// between framed and full width keeps navigation state.
class WebFrame extends StatelessWidget {
  const WebFrame({super.key, required this.fullWidth, required this.child});

  /// True while the top page is the splash, a web page or a seller page.
  final bool fullWidth;
  final Widget child;

  static const double phoneWidth = 430;

  /// Whether a route name belongs to the full-width web experience.
  static bool isFullWidthRoute(String? name) =>
      name == AppRoutes.splash ||
      name == AppRoutes.webRole ||
      (name?.startsWith('/seller') ?? false);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final width = fullWidth
        ? media.size.width
        : min(media.size.width, phoneWidth);
    final framed = !fullWidth && media.size.width > phoneWidth;

    return ColoredBox(
      color: framed ? const Color(0xFFF1F5F1) : Colors.white,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: framed
                  ? const Border.symmetric(
                      vertical: BorderSide(color: AppColors.border),
                    )
                  : null,
            ),
            child: MediaQuery(
              data: media.copyWith(size: Size(width, media.size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tells the [WebFrame] which kind of page is on top.
class WebFrameObserver extends NavigatorObserver {
  /// True when the top page should use the full window.
  final ValueNotifier<bool> fullWidth = ValueNotifier(true);

  void _update(Route<dynamic>? route) {
    if (route is! PageRoute) return;
    final full = WebFrame.isFullWidthRoute(route.settings.name);
    if (full == fullWidth.value) return;
    // Navigation callbacks can arrive mid-build.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      fullWidth.value = full;
    });
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      SchedulerBinding.instance.ensureVisualUpdate();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _update(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update(previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _update(previousRoute);
}
