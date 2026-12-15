// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=120
// coverage:ignore-file

part of 'floating_bottom_navigation_bar_item.dart';

// **************************************************************************
// DesignGenerator
// **************************************************************************

/// Provides [copyWith] and [lerp] methods.
extension $FFloatingBottomNavigationBarItemStyleTransformations on FFloatingBottomNavigationBarItemStyle {
  /// Returns a copy of this [FFloatingBottomNavigationBarItemStyle] with the given properties replaced.
  ///
  /// See [customizing widget styles](https://forui.dev/docs/guides/customizing-widget-styles).
  ///
  /// ## Parameters
  /// * [FFloatingBottomNavigationBarItemStyle.decoration] - The item's decoration.
  /// * [FFloatingBottomNavigationBarItemStyle.backgroundFilter] - An optional blur/filter layer placed directly over the selected indicator decoration and beneath the icon.
  /// * [FFloatingBottomNavigationBarItemStyle.iconStyle] - The icon's style.
  /// * [FFloatingBottomNavigationBarItemStyle.textStyle] - The text style.
  /// * [FFloatingBottomNavigationBarItemStyle.padding] - The padding.
  /// * [FFloatingBottomNavigationBarItemStyle.spacing] - The spacing between the icon and the label.
  /// * [FFloatingBottomNavigationBarItemStyle.tappableStyle] - The item's tappable's style.
  /// * [FFloatingBottomNavigationBarItemStyle.focusedOutlineStyle] - The item's focused outline style.
  @useResult
  FFloatingBottomNavigationBarItemStyle copyWith({
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta>? decoration,
    ImageFilter? Function()? backgroundFilter,
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle,
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, TextStyle, TextStyleDelta>? textStyle,
    EdgeInsetsGeometryDelta? padding,
    double? spacing,
    FTappableStyleDelta? tappableStyle,
    FFocusedOutlineStyleDelta? focusedOutlineStyle,
  }) => .new(
    decoration: decoration?.call(this.decoration) ?? this.decoration,
    backgroundFilter: backgroundFilter == null ? this.backgroundFilter : backgroundFilter(),
    iconStyle: iconStyle?.call(this.iconStyle) ?? this.iconStyle,
    textStyle: textStyle?.call(this.textStyle) ?? this.textStyle,
    padding: padding?.call(this.padding) ?? this.padding,
    spacing: spacing ?? this.spacing,
    tappableStyle: tappableStyle?.call(this.tappableStyle) ?? this.tappableStyle,
    focusedOutlineStyle: focusedOutlineStyle?.call(this.focusedOutlineStyle) ?? this.focusedOutlineStyle,
  );

  /// Linearly interpolate between this and another [FFloatingBottomNavigationBarItemStyle] using the given factor [t].
  @useResult
  FFloatingBottomNavigationBarItemStyle lerp(FFloatingBottomNavigationBarItemStyle other, double t) => .new(
    decoration: .lerpDecoration(decoration, other.decoration, t),
    backgroundFilter: t < 0.5 ? backgroundFilter : other.backgroundFilter,
    iconStyle: .lerpIconThemeData(iconStyle, other.iconStyle, t),
    textStyle: .lerpTextStyle(textStyle, other.textStyle, t),
    padding: .lerp(padding, other.padding, t) ?? padding,
    spacing: lerpDouble(spacing, other.spacing, t) ?? spacing,
    tappableStyle: tappableStyle.lerp(other.tappableStyle, t),
    focusedOutlineStyle: focusedOutlineStyle.lerp(other.focusedOutlineStyle, t),
  );
}

mixin _$FFloatingBottomNavigationBarItemStyleFunctions on Diagnosticable
    implements FFloatingBottomNavigationBarItemStyleDelta {
  /// Returns itself.
  @override
  FFloatingBottomNavigationBarItemStyle call(Object _) => this as FFloatingBottomNavigationBarItemStyle;

  FVariants<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta> get decoration;
  ImageFilter? get backgroundFilter;
  FVariants<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta> get iconStyle;
  FVariants<FTappableVariantConstraint, FTappableVariant, TextStyle, TextStyleDelta> get textStyle;
  EdgeInsetsGeometry get padding;
  double get spacing;
  FTappableStyle get tappableStyle;
  FFocusedOutlineStyle get focusedOutlineStyle;
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('decoration', decoration, level: .debug))
      ..add(DiagnosticsProperty('backgroundFilter', backgroundFilter, level: .debug))
      ..add(DiagnosticsProperty('iconStyle', iconStyle, level: .debug))
      ..add(DiagnosticsProperty('textStyle', textStyle, level: .debug))
      ..add(DiagnosticsProperty('padding', padding, level: .debug))
      ..add(DoubleProperty('spacing', spacing, level: .debug))
      ..add(DiagnosticsProperty('tappableStyle', tappableStyle, level: .debug))
      ..add(DiagnosticsProperty('focusedOutlineStyle', focusedOutlineStyle, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FFloatingBottomNavigationBarItemStyle &&
          runtimeType == other.runtimeType &&
          decoration == other.decoration &&
          backgroundFilter == other.backgroundFilter &&
          iconStyle == other.iconStyle &&
          textStyle == other.textStyle &&
          padding == other.padding &&
          spacing == other.spacing &&
          tappableStyle == other.tappableStyle &&
          focusedOutlineStyle == other.focusedOutlineStyle);

  @override
  int get hashCode =>
      decoration.hashCode ^
      backgroundFilter.hashCode ^
      iconStyle.hashCode ^
      textStyle.hashCode ^
      padding.hashCode ^
      spacing.hashCode ^
      tappableStyle.hashCode ^
      focusedOutlineStyle.hashCode;
}

/// A delta that applies modifications to a [FFloatingBottomNavigationBarItemStyle].
///
/// A [FFloatingBottomNavigationBarItemStyle] is itself a [FFloatingBottomNavigationBarItemStyleDelta].
abstract class FFloatingBottomNavigationBarItemStyleDelta with Delta {
  /// Creates a partial modification of a [FFloatingBottomNavigationBarItemStyle].
  ///
  /// ## Parameters
  /// * [FFloatingBottomNavigationBarItemStyle.decoration] - The item's decoration.
  /// * [FFloatingBottomNavigationBarItemStyle.backgroundFilter] - An optional blur/filter layer placed directly over the selected indicator decoration and beneath the icon.
  /// * [FFloatingBottomNavigationBarItemStyle.iconStyle] - The icon's style.
  /// * [FFloatingBottomNavigationBarItemStyle.textStyle] - The text style.
  /// * [FFloatingBottomNavigationBarItemStyle.padding] - The padding.
  /// * [FFloatingBottomNavigationBarItemStyle.spacing] - The spacing between the icon and the label.
  /// * [FFloatingBottomNavigationBarItemStyle.tappableStyle] - The item's tappable's style.
  /// * [FFloatingBottomNavigationBarItemStyle.focusedOutlineStyle] - The item's focused outline style.
  const factory FFloatingBottomNavigationBarItemStyleDelta.delta({
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta>? decoration,
    ImageFilter? Function()? backgroundFilter,
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle,
    FVariantsDelta<FTappableVariantConstraint, FTappableVariant, TextStyle, TextStyleDelta>? textStyle,
    EdgeInsetsGeometryDelta? padding,
    double? spacing,
    FTappableStyleDelta? tappableStyle,
    FFocusedOutlineStyleDelta? focusedOutlineStyle,
  }) = _FFloatingBottomNavigationBarItemStyleDelta;

  /// Creates a delta that returns the [FFloatingBottomNavigationBarItemStyle] in the current context.
  const factory FFloatingBottomNavigationBarItemStyleDelta.context() = _FFloatingBottomNavigationBarItemStyleContext;

  @override
  FFloatingBottomNavigationBarItemStyle call(covariant FFloatingBottomNavigationBarItemStyle value);
}

class _FFloatingBottomNavigationBarItemStyleDelta implements FFloatingBottomNavigationBarItemStyleDelta {
  const _FFloatingBottomNavigationBarItemStyleDelta({
    this.decoration,
    this.backgroundFilter,
    this.iconStyle,
    this.textStyle,
    this.padding,
    this.spacing,
    this.tappableStyle,
    this.focusedOutlineStyle,
  });

  final FVariantsDelta<FTappableVariantConstraint, FTappableVariant, Decoration, DecorationDelta>? decoration;

  final ImageFilter? Function()? backgroundFilter;

  final FVariantsDelta<FTappableVariantConstraint, FTappableVariant, IconThemeData, IconThemeDataDelta>? iconStyle;

  final FVariantsDelta<FTappableVariantConstraint, FTappableVariant, TextStyle, TextStyleDelta>? textStyle;

  final EdgeInsetsGeometryDelta? padding;

  final double? spacing;

  final FTappableStyleDelta? tappableStyle;

  final FFocusedOutlineStyleDelta? focusedOutlineStyle;

  @override
  FFloatingBottomNavigationBarItemStyle call(FFloatingBottomNavigationBarItemStyle original) =>
      FFloatingBottomNavigationBarItemStyle(
        decoration: decoration?.call(original.decoration) ?? original.decoration,
        backgroundFilter: backgroundFilter == null ? original.backgroundFilter : backgroundFilter!(),
        iconStyle: iconStyle?.call(original.iconStyle) ?? original.iconStyle,
        textStyle: textStyle?.call(original.textStyle) ?? original.textStyle,
        padding: padding?.call(original.padding) ?? original.padding,
        spacing: spacing ?? original.spacing,
        tappableStyle: tappableStyle?.call(original.tappableStyle) ?? original.tappableStyle,
        focusedOutlineStyle: focusedOutlineStyle?.call(original.focusedOutlineStyle) ?? original.focusedOutlineStyle,
      );
}

class _FFloatingBottomNavigationBarItemStyleContext implements FFloatingBottomNavigationBarItemStyleDelta {
  const _FFloatingBottomNavigationBarItemStyleContext();

  @override
  FFloatingBottomNavigationBarItemStyle call(FFloatingBottomNavigationBarItemStyle original) => original;
}
