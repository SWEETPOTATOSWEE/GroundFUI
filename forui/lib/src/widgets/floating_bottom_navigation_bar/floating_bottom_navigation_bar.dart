import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';
import 'package:forui/src/foundation/annotations.dart';
import 'package:forui/src/foundation/debug.dart';
import 'package:forui/src/foundation/inner_path_clipper.dart';

@SentinelValues(FFloatingBottomNavigationBarStyle, {'backgroundFilter': 'Sentinels.imageFilter'})
part 'floating_bottom_navigation_bar.design.dart';

/// A pill-shaped floating bottom navigation bar.
///
/// A floating bottom navigation bar hovers above the bottom of the screen, allowing content to scroll behind it while
/// highlighting the active destination in a pill capsule.
///
/// See:
/// * [FFloatingBottomNavigationBarStyle] for customizing a floating bottom navigation bar's appearance.
/// * [FFloatingBottomNavigationBarItem] for the items in a floating bottom navigation bar.
class FFloatingBottomNavigationBar extends StatelessWidget {
  /// The style.
  ///
  /// To modify the current style:
  /// ```dart
  /// style: .delta(...)
  /// ```
  ///
  /// To replace the style:
  /// ```dart
  /// style: FFloatingBottomNavigationBarStyle(...)
  /// ```
  final FFloatingBottomNavigationBarStyleDelta style;

  /// Whether to avoid system intrusions on the top. Defaults to false.
  final bool safeAreaTop;

  /// Whether to avoid system intrusions on the bottom. Defaults to true.
  final bool safeAreaBottom;

  /// The index of the currently selected item.
  final int index;

  /// A callback for when an item is selected.
  final ValueChanged<int>? onChange;

  /// The children.
  final List<Widget> children;

  /// Creates a [FFloatingBottomNavigationBar] with [FFloatingBottomNavigationBarItem]s.
  const FFloatingBottomNavigationBar({
    required this.children,
    this.style = const .context(),
    this.safeAreaTop = false,
    this.safeAreaBottom = true,
    this.index = -1,
    this.onChange,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final style = this.style(context.theme.floatingBottomNavigationBarStyle);

    Widget row = Row(
      mainAxisSize: .min,
      spacing: style.itemSpacing,
      children: [
        for (final (i, child) in children.indexed)
          Flexible(
            child: FFloatingBottomNavigationBarData(
              itemStyle: style.itemStyle,
              selected: i == index,
              index: i,
              length: children.length,
              onChange: onChange,
              child: child,
            ),
          ),
      ],
    );

    if (style.slideableItems.resolve({context.platformVariant})) {
      row = FTappableGroup(child: row);
    }

    Widget pill = DecoratedBox(
      decoration: style.decoration,
      child: Padding(padding: style.padding, child: row),
    );

    if (style.backgroundFilter case final filter?) {
      pill = Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: InnerPathClipper(
                decoration: style.decoration,
                direction: Directionality.maybeOf(context) ?? .ltr,
              ),
              child: BackdropFilter(filter: filter, child: const SizedBox.expand()),
            ),
          ),
          pill,
        ],
      );
    }

    return SafeArea(
      top: safeAreaTop,
      bottom: safeAreaBottom,
      child: Padding(padding: style.margin, child: pill),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('style', style))
      ..add(ObjectFlagProperty.has('onChange', onChange))
      ..add(IntProperty('index', index))
      ..add(FlagProperty('safeAreaTop', value: safeAreaTop, ifTrue: 'safeAreaTop'))
      ..add(FlagProperty('safeAreaBottom', value: safeAreaBottom, ifTrue: 'safeAreaBottom'));
  }
}

/// A [FFloatingBottomNavigationBar]'s data.
class FFloatingBottomNavigationBarData extends InheritedWidget {
  /// Returns the [FFloatingBottomNavigationBarItemStyle] and current states of the [FFloatingBottomNavigationBar] in
  /// the given [context].
  @useResult
  static FFloatingBottomNavigationBarData of(BuildContext context) {
    assert(debugCheckHasAncestor<FFloatingBottomNavigationBarData>('$FFloatingBottomNavigationBar', context));
    return context.dependOnInheritedWidgetOfExactType<FFloatingBottomNavigationBarData>()!;
  }

  /// The item's style.
  final FFloatingBottomNavigationBarItemStyle itemStyle;

  /// True if the item is selected.
  final bool selected;

  /// The item's index.
  final int index;

  /// The total number of items in the floating bottom navigation bar.
  final int length;

  /// A callback for when an item is selected.
  final ValueChanged<int>? onChange;

  /// Creates a [FFloatingBottomNavigationBarData].
  const FFloatingBottomNavigationBarData({
    required this.itemStyle,
    required this.selected,
    required this.index,
    required this.length,
    required this.onChange,
    required super.child,
    super.key,
  });

  @override
  bool updateShouldNotify(FFloatingBottomNavigationBarData old) =>
      old.itemStyle != itemStyle || old.selected != selected || old.index != index || old.length != length;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('itemStyle', itemStyle))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected', ifFalse: 'not selected'))
      ..add(IntProperty('index', index))
      ..add(IntProperty('length', length))
      ..add(ObjectFlagProperty.has('onChange', onChange));
  }
}

/// [FFloatingBottomNavigationBar]'s style.
class FFloatingBottomNavigationBarStyle with Diagnosticable, _$FFloatingBottomNavigationBarStyleFunctions {
  /// The decoration.
  @override
  final Decoration decoration;

  /// An optional background filter. This only takes effect if the [decoration] has a transparent or translucent
  /// background color.
  @override
  final ImageFilter? backgroundFilter;

  /// The outer margin around the floating pill. Defaults to `EdgeInsets.fromLTRB(16, 0, 16, 16)`.
  @override
  final EdgeInsetsGeometry margin;

  /// The inner padding between the pill border and the items. Defaults to `EdgeInsets.all(6)`.
  @override
  final EdgeInsetsGeometry padding;

  /// The horizontal spacing between items. Defaults to 4.
  @override
  final double itemSpacing;

  /// The item's style.
  @override
  final FFloatingBottomNavigationBarItemStyle itemStyle;

  /// Whether the items support pressing an item and sliding to another. Defaults to true.
  @override
  final FVariants<FPlatformVariantConstraint, FPlatformVariant, bool, Delta> slideableItems;

  /// Creates a [FFloatingBottomNavigationBarStyle].
  const FFloatingBottomNavigationBarStyle({
    required this.decoration,
    required this.itemStyle,
    this.backgroundFilter,
    this.margin = const .fromLTRB(16, 0, 16, 16),
    this.padding = const .all(6),
    this.itemSpacing = 4,
    this.slideableItems = const .all(true),
  });

  /// Creates a [FFloatingBottomNavigationBarStyle] that inherits its properties.
  FFloatingBottomNavigationBarStyle.inherit({
    required FColors colors,
    required FTypography typography,
    required FStyle style,
  }) : this(
         decoration: ShapeDecoration(
           shape: FG2PillBorder(
             side: BorderSide(color: colors.border, width: style.borderWidth),
             borderRadius: style.borderRadius.pill,
           ),
           color: colors.card.withValues(alpha: 0.9),
           shadows: const [
             BoxShadow(color: Color(0x14000000), offset: Offset(0, 8), blurRadius: 24, spreadRadius: -4),
             BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 6),
           ],
         ),
         backgroundFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
         itemStyle: .inherit(colors: colors, typography: typography, style: style),
       );
}
