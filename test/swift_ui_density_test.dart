import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swiftuikit/swiftuikit.dart';

Widget _host(Widget child) => MaterialApp(
  theme: ThemeData(extensions: [SwiftUiThemeData.dark()]),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('the density scales a row\'s type and height', (tester) async {
    Future<(double, double)> measure(double scale) async {
      await tester.pumpWidget(
        _host(
          SwiftUiDensity(
            scale: scale,
            child: const ListSection(
              margin: EdgeInsets.zero,
              children: [GroupedRow(title: 'Title', subtitle: 'Subtitle')],
            ),
          ),
        ),
      );
      final text = tester.widget<Text>(find.text('Title'));
      return (
        text.style!.fontSize!,
        tester.getSize(find.byType(GroupedRow)).height,
      );
    }

    final (fullFont, fullHeight) = await measure(1);
    final (smallFont, smallHeight) = await measure(.5);
    expect(fullFont, 17);
    expect(smallFont, closeTo(8.5, .01));
    expect(smallHeight, lessThan(fullHeight));
  });

  testWidgets('a switch and a slider are drawn smaller and still answer touch', (
    tester,
  ) async {
    var on = false;
    var value = .2;
    await tester.pumpWidget(
      _host(
        SwiftUiDensity(
          scale: .5,
          child: StatefulBuilder(
            builder: (context, set) => SizedBox(
              width: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassSwitch(
                    value: on,
                    onChanged: (v) => set(() => on = v),
                  ),
                  GlassSlider(
                    value: value,
                    onChanged: (v) => set(() => value = v),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GlassSwitch)).width, closeTo(63 / 2, .5));
    expect(tester.getSize(find.byType(GlassSlider)).height, closeTo(20, .5));
    await tester.tap(find.byType(GlassSwitch));
    await tester.pump();
    expect(on, isTrue);
    final box = tester.getRect(find.byType(GlassSlider));
    await tester.tapAt(Offset(box.right - 4, box.center.dy));
    await tester.pump();
    expect(value, greaterThan(.8));
  });

  testWidgets('without a density nothing changes', (tester) async {
    await tester.pumpWidget(
      _host(
        const ListSection(
          margin: EdgeInsets.zero,
          children: [GroupedRow(title: 'Title')],
        ),
      ),
    );
    expect(tester.widget<Text>(find.text('Title')).style!.fontSize, 17);
  });
}
