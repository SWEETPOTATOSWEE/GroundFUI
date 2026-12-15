// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=120
// coverage:ignore-file

part of 'floating_bottom_navigation_bar.dart';

// **************************************************************************
// DesignGenerator
// **************************************************************************

/// Provides [copyWith] and [lerp] methods.
extension $FFloatingBottomNavigationBarStyleTransformations on FFloatingBottomNavigationBarStyle {
  /// Returns a copy of this [FFloatingBottomNavigationBarStyle] with the given properties replaced.
  ///
  /// See [customizing widget styles](https://forui.dev/docs/guides/customizing-widget-styles).
  ///
  /// ## Parameters
  /// * [FFloatingBottomNavigationBarStyle.decoration] - The decoration.
  /// * [FFloatingBottomNavigationBarStyle.backgroundFilter] - An optional background filter.
  /// * [FFloatingBottomNavigationBarStyle.margin] - The outer margin around the floating pill.
  /// * [FFloatingBottomNavigationBarStyle.padding] - The inner padding between the pill border and the items.
  /// * [FFloatingBottomNavigationBarStyle.itemSpacing] - The horizontal spacing between items.
  /// * [FFloatingBottomNavigationBarStyle.itemStyle] - The item's style.
  /// * [FFloatingBottomNavigationBarStyle.slideableItems] - Whether the items support pressing an item and sliding to another.
  @useResult
  FFloatingBottomNavigationBarStyle copyWith({
    DecorationDelta? decoration,
    ImageFilter? backgroundFilter = Sentinels.imageFilter,
    EdgeInsetsGeometryDelta? margin,
    EdgeInsetsGeometryDelta? padding,
    double? itemSpacing,
    FFloatingBottomNavigationBarItemStyleDelta? itemStyle,
    FVariantsValueDelta<FPlatformVariantConstraint, FPlatformVariant, bool, Delta>? slideableItems,
  }) => .new(
    decoration: decoration?.call(this.decoration) ?? this.decoration,
    backgroundFilter: backgroundFilter == Sentinels.imageFilter ? this.backgroundFilter : backgroundFilter,
    margin: margin?.call(this.margin) ?? this.margin,
    padding: padding?.call(this.padding) ?? this.padding,
    itemSpacing: itemSpacing ?? this.itemSpacing,
    itemStyle: itemStyle?.call(this.itemStyle) ?? this.itemStyle,
    slideableItems: slideableItems?.call(this.slideableItems) ?? this.slideableItems,
  );

  /// Linearly interpolate between this and another [FFloatingBottomNavigationBarStyle] using the given factor [t].
  @useResult
  FFloatingBottomNavigationBarStyle lerp(FFloatingBottomNavigationBarStyle other, double t) => .new(
    decoration: .lerp(decoration, other.decoration, t) ?? decoration,
    backgroundFilter: t < 0.5 ? backgroundFilter : other.backgroundFilter,
    margin: .lerp(margin, other.margin, t) ?? margin,
    padding: .lerp(padding, other.padding, t) ?? padding,
    itemSpacing: lerpDouble(itemSpacing, other.itemSpacing, t) ?? itemSpacing,
    itemStyle: itemStyle.lerp(other.itemStyle, t),
    slideableItems: t < 0.5 ? slideableItems : other.slideableItems,
  );
}

mixin _$FFloatingBottomNavigationBarStyleFunctions on Diagnosticable implements FFloatingBottomNavigationBarStyleDelta {
  /// Returns itself.
  @override
  FFloatingBottomNavigationBarStyle call(Object _) => this as FFloatingBottomNavigationBarStyle;

  Decoration get decoration;
  ImageFilter? get backgroundFilter;
  EdgeInsetsGeometry get margin;
  EdgeInsetsGeometry get padding;
  double get itemSpacing;
  FFloatingBottomNavigationBarItemStyle get itemStyle;
  FVariants<FPlatformVariantConstraint, FPlatformVariant, bool, Delta> get slideableItems;
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('decoration', decoration, level: .debug))
      ..add(DiagnosticsProperty('backgroundFilter', backgroundFilter, level: .debug))
      ..add(DiagnosticsProperty('margin', margin, level: .debug))
      ..add(DiagnosticsProperty('padding', padding, level: .debug))
      ..add(DoubleProperty('itemSpacing', itemSpacing, level: .debug))
      ..add(DiagnosticsProperty('itemStyle', itemStyle, level: .debug))
      ..add(DiagnosticsProperty('slideableItems', slideableItems, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FFloatingBottomNavigationBarStyle &&
          runtimeType == other.runtimeType &&
          decoration == other.decoration &&
          backgroundFilter == other.backgroundFilter &&
          margin == other.margin &&
          padding == other.padding &&
          itemSpacing == other.itemSpacing &&
          itemStyle == other.itemStyle &&
          slideableItems == other.slideableItems);

  @override
  int get hashCode =>
      decoration.hashCode ^
      backgroundFilter.hashCode ^
      margin.hashCode ^
      padding.hashCode ^
      itemSpacing.hashCode ^
      itemStyle.hashCode ^
      slideableItems.hashCode;
}

/// A delta that applies modifications to a [FFloatingBottomNavigationBarStyle].
///
/// A [FFloatingBottomNavigationBarStyle] is itself a [FFloatingBottomNavigationBarStyleDelta].
abstract class FFloatingBottomNavigationBarStyleDelta with Delta {
  /// Creates a partial modification of a [FFloatingBottomNavigationBarStyle].
  ///
  /// ## Parameters
  /// * [FFloatingBottomNavigationBarStyle.decoration] - The decoration.
  /// * [FFloatingBottomNavigationBarStyle.backgroundFilter] - An optional background filter.
  /// * [FFloatingBottomNavigationBarStyle.margin] - The outer margin around the floating pill.
  /// * [FFloatingBottomNavigationBarStyle.padding] - The inner padding between the pill border and the items.
  /// * [FFloatingBottomNavigationBarStyle.itemSpacing] - The horizontal spacing between items.
  /// * [FFloatingBottomNavigationBarStyle.itemStyle] - The item's style.
  /// * [FFloatingBottomNavigationBarStyle.slideableItems] - Whether the items support pressing an item and sliding to another.
  const factory FFloatingBottomNavigationBarStyleDelta.delta({
    DecorationDelta? decoration,
    ImageFilter? backgroundFilter,
    EdgeInsetsGeometryDelta? margin,
    EdgeInsetsGeometryDelta? padding,
    double? itemSpacing,
    FFloatingBottomNavigationBarItemStyleDelta? itemStyle,
    FVariantsValueDelta<FPlatformVariantConstraint, FPlatformVariant, bool, Delta>? slideableItems,
  }) = _FFloatingBottomNavigationBarStyleDelta;

  /// Creates a delta that returns the [FFloatingBottomNavigationBarStyle] in the current context.
  const factory FFloatingBottomNavigationBarStyleDelta.context() = _FFloatingBottomNavigationBarStyleContext;

  @override
  FFloatingBottomNavigationBarStyle call(covariant FFloatingBottomNavigationBarStyle value);
}

class _FFloatingBottomNavigationBarStyleDelta implements FFloatingBottomNavigationBarStyleDelta {
  const _FFloatingBottomNavigationBarStyleDelta({
    this.decoration,
    this.backgroundFilter = Sentinels.imageFilter,
    this.margin,
    this.padding,
    this.itemSpacing,
    this.itemStyle,
    this.slideableItems,
  });

  final DecorationDelta? decoration;

  final ImageFilter? backgroundFilter;

  final EdgeInsetsGeometryDelta? margin;

  final EdgeInsetsGeometryDelta? padding;

  final double? itemSpacing;

  final FFloatingBottomNavigationBarItemStyleDelta? itemStyle;

  final FVariantsValueDelta<FPlatformVariantConstraint, FPlatformVariant, bool, Delta>? slideableItems;

  @override
  FFloatingBottomNavigationBarStyle call(FFloatingBottomNavigationBarStyle original) =>
      FFloatingBottomNavigationBarStyle(
        decoration: decoration?.call(original.decoration) ?? original.decoration,
        backgroundFilter: backgroundFilter == Sentinels.imageFilter ? original.backgroundFilter : backgroundFilter,
        margin: margin?.call(original.margin) ?? original.margin,
        padding: padding?.call(original.padding) ?? original.padding,
        itemSpacing: itemSpacing ?? original.itemSpacing,
        itemStyle: itemStyle?.call(original.itemStyle) ?? original.itemStyle,
        slideableItems: slideableItems?.call(original.slideableItems) ?? original.slideableItems,
      );
}

class _FFloatingBottomNavigationBarStyleContext implements FFloatingBottomNavigationBarStyleDelta {
  const _FFloatingBottomNavigationBarStyleContext();

  @override
  FFloatingBottomNavigationBarStyle call(FFloatingBottomNavigationBarStyle original) => original;
}
