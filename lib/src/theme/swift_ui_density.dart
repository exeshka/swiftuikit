import 'package:flutter/widgets.dart';

/// How big the kit draws its widgets, as a factor on the sizes it was
/// measured at.
///
/// The kit's widgets are laid out in iPhone points: 17 pt row titles, 14 pt
/// captions, 52-64 pt rows, a 63 x 28 switch. That is right on a phone and a
/// size too large in a desktop window. Wrap a subtree in a [SwiftUiDensity]
/// with a [scale] under 1 and every widget that reads it draws its type, its
/// rows and its controls at that fraction; the default, 1, changes nothing.
///
/// ```dart
/// SwiftUiDensity(scale: 0.78, child: ListSection(children: [...]))
/// ```
///
/// [SwiftUiDensity.scaled] is what a widget calls for a size of its own. A widget scales its own lengths; scaling its picture with a
/// `Transform` is not an option for the glass ones, whose shader samples what is behind them in screen pixels.
class SwiftUiDensity extends InheritedWidget {
  const SwiftUiDensity({super.key, required this.scale, required super.child})
    : assert(scale > 0);

  /// The factor on the kit's measured sizes: 1 is the iPhone's.
  final double scale;

  /// The factor in force at [context], 1 outside a [SwiftUiDensity].
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SwiftUiDensity>()?.scale ??
      1.0;

  /// [size] (a size measured on an iPhone) at the density of [context].
  static double scaled(BuildContext context, double size) => size * of(context);

  @override
  bool updateShouldNotify(SwiftUiDensity oldWidget) => scale != oldWidget.scale;
}
