import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftuikit/swiftuikit.dart';

void main() {
  for (final fromEdge in [false, true]) {
    testWidgets(
      'a two-finger trackpad swipe goes back${fromEdge ? ' (edge only)' : ''}',
      (tester) async {
        final navigatorKey = GlobalKey<NavigatorState>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigatorKey,
            home: const SizedBox.expand(),
          ),
        );
        final route = SwiftPageRoute<void>(
          settings: const RouteSettings(name: 'page'),
          canOnlySwipeFromEdge: fromEdge,
          child: const ColoredBox(key: ValueKey('page'), color: Colors.white),
        );
        navigatorKey.currentState!.push(route);
        await tester.pumpAndSettle();
        expect(route.isCurrent, isTrue);

        // A trackpad swipe is a pan/zoom sequence, not a pointer that is down.
        final start = fromEdge ? const Offset(4, 400) : const Offset(300, 400);
        final pad = await tester.createGesture(kind: PointerDeviceKind.trackpad);
        await pad.panZoomStart(start);
        await tester.pump();
        for (var i = 1; i <= 8; i++) {
          await pad.panZoomUpdate(start, pan: Offset(60.0 * i, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(route.animation!.value, lessThan(1.0));
        await pad.panZoomEnd();
        await tester.pumpAndSettle();

        expect(route.isActive, isFalse);
      },
    );
  }
}
