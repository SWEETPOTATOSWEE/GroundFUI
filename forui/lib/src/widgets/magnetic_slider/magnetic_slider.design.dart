// GENERATED CODE - DO NOT MODIFY BY HAND

// dart format width=120
// coverage:ignore-file

part of 'magnetic_slider.dart';

// **************************************************************************
// DesignGenerator
// **************************************************************************

/// Provides [copyWith] and [lerp] methods.
extension $FMagneticSliderStyleTransformations on FMagneticSliderStyle {
  /// Returns a copy of this [FMagneticSliderStyle] with the given properties replaced.
  ///
  /// See [customizing widget styles](https://forui.dev/docs/guides/customizing-widget-styles).
  ///
  /// ## Parameters
  /// * [FMagneticSliderStyle.activeTrackColor] - The active track's color.
  /// * [FMagneticSliderStyle.inactiveTrackColor] - The inactive track's color.
  /// * [FMagneticSliderStyle.activeStopColor] - The stop indicator color along the active portion of the track.
  /// * [FMagneticSliderStyle.inactiveStopColor] - The stop indicator color along the inactive portion of the track.
  /// * [FMagneticSliderStyle.thumbDecoration] - The thumb's decoration.
  /// * [FMagneticSliderStyle.trackHeight] - The track's height.
  /// * [FMagneticSliderStyle.thumbSize] - The thumb's diameter.
  /// * [FMagneticSliderStyle.stopSize] - The stop dot's diameter.
  /// * [FMagneticSliderStyle.labelSpacing] - The vertical spacing between the track and stop labels.
  /// * [FMagneticSliderStyle.labelTextStyle] - The default label text style for inactive stops.
  /// * [FMagneticSliderStyle.activeLabelTextStyle] - The label text style for the active stop.
  /// * [FMagneticSliderStyle.snapDuration] - The duration of the snap-back animation when releasing the thumb.
  /// * [FMagneticSliderStyle.snapHapticFeedback] - The haptic feedback invoked when snapping to a new stop.
  @useResult
  FMagneticSliderStyle copyWith({
    Color? activeTrackColor,
    Color? inactiveTrackColor,
    Color? activeStopColor,
    Color? inactiveStopColor,
    DecorationDelta? thumbDecoration,
    double? trackHeight,
    double? thumbSize,
    double? stopSize,
    double? labelSpacing,
    TextStyleDelta? labelTextStyle,
    TextStyleDelta? activeLabelTextStyle,
    Duration? snapDuration,
    Future<void> Function()? snapHapticFeedback,
  }) => .new(
    activeTrackColor: activeTrackColor ?? this.activeTrackColor,
    inactiveTrackColor: inactiveTrackColor ?? this.inactiveTrackColor,
    activeStopColor: activeStopColor ?? this.activeStopColor,
    inactiveStopColor: inactiveStopColor ?? this.inactiveStopColor,
    thumbDecoration: thumbDecoration?.call(this.thumbDecoration) ?? this.thumbDecoration,
    trackHeight: trackHeight ?? this.trackHeight,
    thumbSize: thumbSize ?? this.thumbSize,
    stopSize: stopSize ?? this.stopSize,
    labelSpacing: labelSpacing ?? this.labelSpacing,
    labelTextStyle: labelTextStyle?.call(this.labelTextStyle) ?? this.labelTextStyle,
    activeLabelTextStyle: activeLabelTextStyle?.call(this.activeLabelTextStyle) ?? this.activeLabelTextStyle,
    snapDuration: snapDuration ?? this.snapDuration,
    snapHapticFeedback: snapHapticFeedback ?? this.snapHapticFeedback,
  );

  /// Linearly interpolate between this and another [FMagneticSliderStyle] using the given factor [t].
  @useResult
  FMagneticSliderStyle lerp(FMagneticSliderStyle other, double t) => .new(
    activeTrackColor: FColors.lerpColor(activeTrackColor, other.activeTrackColor, t) ?? activeTrackColor,
    inactiveTrackColor: FColors.lerpColor(inactiveTrackColor, other.inactiveTrackColor, t) ?? inactiveTrackColor,
    activeStopColor: FColors.lerpColor(activeStopColor, other.activeStopColor, t) ?? activeStopColor,
    inactiveStopColor: FColors.lerpColor(inactiveStopColor, other.inactiveStopColor, t) ?? inactiveStopColor,
    thumbDecoration: .lerp(thumbDecoration, other.thumbDecoration, t) ?? thumbDecoration,
    trackHeight: lerpDouble(trackHeight, other.trackHeight, t) ?? trackHeight,
    thumbSize: lerpDouble(thumbSize, other.thumbSize, t) ?? thumbSize,
    stopSize: lerpDouble(stopSize, other.stopSize, t) ?? stopSize,
    labelSpacing: lerpDouble(labelSpacing, other.labelSpacing, t) ?? labelSpacing,
    labelTextStyle: .lerp(labelTextStyle, other.labelTextStyle, t) ?? labelTextStyle,
    activeLabelTextStyle: .lerp(activeLabelTextStyle, other.activeLabelTextStyle, t) ?? activeLabelTextStyle,
    snapDuration: t < 0.5 ? snapDuration : other.snapDuration,
    snapHapticFeedback: t < 0.5 ? snapHapticFeedback : other.snapHapticFeedback,
  );
}

mixin _$FMagneticSliderStyleFunctions on Diagnosticable implements FMagneticSliderStyleDelta {
  /// Returns itself.
  @override
  FMagneticSliderStyle call(Object _) => this as FMagneticSliderStyle;

  Color get activeTrackColor;
  Color get inactiveTrackColor;
  Color get activeStopColor;
  Color get inactiveStopColor;
  Decoration get thumbDecoration;
  double get trackHeight;
  double get thumbSize;
  double get stopSize;
  double get labelSpacing;
  TextStyle get labelTextStyle;
  TextStyle get activeLabelTextStyle;
  Duration get snapDuration;
  Future<void> Function() get snapHapticFeedback;
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('activeTrackColor', activeTrackColor, level: .debug))
      ..add(ColorProperty('inactiveTrackColor', inactiveTrackColor, level: .debug))
      ..add(ColorProperty('activeStopColor', activeStopColor, level: .debug))
      ..add(ColorProperty('inactiveStopColor', inactiveStopColor, level: .debug))
      ..add(DiagnosticsProperty('thumbDecoration', thumbDecoration, level: .debug))
      ..add(DoubleProperty('trackHeight', trackHeight, level: .debug))
      ..add(DoubleProperty('thumbSize', thumbSize, level: .debug))
      ..add(DoubleProperty('stopSize', stopSize, level: .debug))
      ..add(DoubleProperty('labelSpacing', labelSpacing, level: .debug))
      ..add(DiagnosticsProperty('labelTextStyle', labelTextStyle, level: .debug))
      ..add(DiagnosticsProperty('activeLabelTextStyle', activeLabelTextStyle, level: .debug))
      ..add(DiagnosticsProperty('snapDuration', snapDuration, level: .debug))
      ..add(DiagnosticsProperty('snapHapticFeedback', snapHapticFeedback, level: .debug));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FMagneticSliderStyle &&
          runtimeType == other.runtimeType &&
          activeTrackColor == other.activeTrackColor &&
          inactiveTrackColor == other.inactiveTrackColor &&
          activeStopColor == other.activeStopColor &&
          inactiveStopColor == other.inactiveStopColor &&
          thumbDecoration == other.thumbDecoration &&
          trackHeight == other.trackHeight &&
          thumbSize == other.thumbSize &&
          stopSize == other.stopSize &&
          labelSpacing == other.labelSpacing &&
          labelTextStyle == other.labelTextStyle &&
          activeLabelTextStyle == other.activeLabelTextStyle &&
          snapDuration == other.snapDuration &&
          snapHapticFeedback == other.snapHapticFeedback);

  @override
  int get hashCode =>
      activeTrackColor.hashCode ^
      inactiveTrackColor.hashCode ^
      activeStopColor.hashCode ^
      inactiveStopColor.hashCode ^
      thumbDecoration.hashCode ^
      trackHeight.hashCode ^
      thumbSize.hashCode ^
      stopSize.hashCode ^
      labelSpacing.hashCode ^
      labelTextStyle.hashCode ^
      activeLabelTextStyle.hashCode ^
      snapDuration.hashCode ^
      snapHapticFeedback.hashCode;
}

/// A delta that applies modifications to a [FMagneticSliderStyle].
///
/// A [FMagneticSliderStyle] is itself a [FMagneticSliderStyleDelta].
abstract class FMagneticSliderStyleDelta with Delta {
  /// Creates a partial modification of a [FMagneticSliderStyle].
  ///
  /// ## Parameters
  /// * [FMagneticSliderStyle.activeTrackColor] - The active track's color.
  /// * [FMagneticSliderStyle.inactiveTrackColor] - The inactive track's color.
  /// * [FMagneticSliderStyle.activeStopColor] - The stop indicator color along the active portion of the track.
  /// * [FMagneticSliderStyle.inactiveStopColor] - The stop indicator color along the inactive portion of the track.
  /// * [FMagneticSliderStyle.thumbDecoration] - The thumb's decoration.
  /// * [FMagneticSliderStyle.trackHeight] - The track's height.
  /// * [FMagneticSliderStyle.thumbSize] - The thumb's diameter.
  /// * [FMagneticSliderStyle.stopSize] - The stop dot's diameter.
  /// * [FMagneticSliderStyle.labelSpacing] - The vertical spacing between the track and stop labels.
  /// * [FMagneticSliderStyle.labelTextStyle] - The default label text style for inactive stops.
  /// * [FMagneticSliderStyle.activeLabelTextStyle] - The label text style for the active stop.
  /// * [FMagneticSliderStyle.snapDuration] - The duration of the snap-back animation when releasing the thumb.
  /// * [FMagneticSliderStyle.snapHapticFeedback] - The haptic feedback invoked when snapping to a new stop.
  const factory FMagneticSliderStyleDelta.delta({
    Color? activeTrackColor,
    Color? inactiveTrackColor,
    Color? activeStopColor,
    Color? inactiveStopColor,
    DecorationDelta? thumbDecoration,
    double? trackHeight,
    double? thumbSize,
    double? stopSize,
    double? labelSpacing,
    TextStyleDelta? labelTextStyle,
    TextStyleDelta? activeLabelTextStyle,
    Duration? snapDuration,
    Future<void> Function()? snapHapticFeedback,
  }) = _FMagneticSliderStyleDelta;

  /// Creates a delta that returns the [FMagneticSliderStyle] in the current context.
  const factory FMagneticSliderStyleDelta.context() = _FMagneticSliderStyleContext;

  @override
  FMagneticSliderStyle call(covariant FMagneticSliderStyle value);
}

class _FMagneticSliderStyleDelta implements FMagneticSliderStyleDelta {
  const _FMagneticSliderStyleDelta({
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.activeStopColor,
    this.inactiveStopColor,
    this.thumbDecoration,
    this.trackHeight,
    this.thumbSize,
    this.stopSize,
    this.labelSpacing,
    this.labelTextStyle,
    this.activeLabelTextStyle,
    this.snapDuration,
    this.snapHapticFeedback,
  });

  final Color? activeTrackColor;

  final Color? inactiveTrackColor;

  final Color? activeStopColor;

  final Color? inactiveStopColor;

  final DecorationDelta? thumbDecoration;

  final double? trackHeight;

  final double? thumbSize;

  final double? stopSize;

  final double? labelSpacing;

  final TextStyleDelta? labelTextStyle;

  final TextStyleDelta? activeLabelTextStyle;

  final Duration? snapDuration;

  final Future<void> Function()? snapHapticFeedback;

  @override
  FMagneticSliderStyle call(FMagneticSliderStyle original) => FMagneticSliderStyle(
    activeTrackColor: activeTrackColor ?? original.activeTrackColor,
    inactiveTrackColor: inactiveTrackColor ?? original.inactiveTrackColor,
    activeStopColor: activeStopColor ?? original.activeStopColor,
    inactiveStopColor: inactiveStopColor ?? original.inactiveStopColor,
    thumbDecoration: thumbDecoration?.call(original.thumbDecoration) ?? original.thumbDecoration,
    trackHeight: trackHeight ?? original.trackHeight,
    thumbSize: thumbSize ?? original.thumbSize,
    stopSize: stopSize ?? original.stopSize,
    labelSpacing: labelSpacing ?? original.labelSpacing,
    labelTextStyle: labelTextStyle?.call(original.labelTextStyle) ?? original.labelTextStyle,
    activeLabelTextStyle: activeLabelTextStyle?.call(original.activeLabelTextStyle) ?? original.activeLabelTextStyle,
    snapDuration: snapDuration ?? original.snapDuration,
    snapHapticFeedback: snapHapticFeedback ?? original.snapHapticFeedback,
  );
}

class _FMagneticSliderStyleContext implements FMagneticSliderStyleDelta {
  const _FMagneticSliderStyleContext();

  @override
  FMagneticSliderStyle call(FMagneticSliderStyle original) => original;
}
