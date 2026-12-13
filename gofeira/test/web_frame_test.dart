import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gofeira/core/routes/app_routes.dart';
import 'package:gofeira/core/widgets/app_dialog.dart';
import 'package:gofeira/main.dart';

void main() {
  testWidgets('Buyer pages keep phone width in a wide window', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const GofeiraApp());
    // Let the splash run its course.
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(seconds: 2));

    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    double pageWidth() => tester.getSize(find.byType(Scaffold).last).width;

    // Buyer screen: phone width.
    nav.pushNamed(AppRoutes.customerLogin);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(pageWidth(), lessThanOrEqualTo(430));

    // A dialog stays inside the same frame.
    showAppDialog(
      nav.context,
      title: 'Check width',
      message: 'Inside the frame',
      primaryLabel: 'OK',
      secondaryLabel: 'Cancel',
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(Dialog)).width, lessThanOrEqualTo(430));
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Web role screen: the full window.
    nav.pushNamed(AppRoutes.webRole);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(pageWidth(), 1400);

    // Back to the buyer screen: phone width again.
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(pageWidth(), lessThanOrEqualTo(430));
  });
}
