import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:meta/meta.dart';

import 'package:forui/forui.dart';

part 'magnetic_slider.design.dart';

/// A discrete stop on an [FMagneticSlider].
class FMagneticSliderStop<T> with Diagnosticable {
  /// The value represented by this stop.
  final T value;

  /// The label displayed beneath this stop.
  final Widget label;

  /// An optional semantic label for accessibility.
  final String? semanticsLabel;

  /// Creates an [FMagneticSliderStop].
  const FMagneticSliderStop({required this.value, required this.label, this.semanticsLabel});

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('value', value))
      ..add(StringProperty('semanticsLabel', semanticsLabel));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FMagneticSliderStop<T> &&
          runtimeType == other.runtimeType &&
          value == other.value &&
          label == other.label &&
          semanticsLabel == other.semanticsLabel;

  @override
  int get hashCode => value.hashCode ^ label.hashCode ^ semanticsLabel.hashCode;
}

/// A tactile discrete slider whose thumb magnetically resists leaving the nearest stop and snaps cleanly on release.
///
/// See:
/// * [FMagneticSliderStop] for defining discrete stops.
/// * [FMagneticSliderStyle] for customizing the slider's appearance.
class FMagneticSlider<T> extends StatefulWidget {
  /// The stops along the track. Must contain at least 2 stops.
  final List<FMagneticSliderStop<T>> stops;

  /// The currently selected stop value.
  final T value;

  /// Called whenever the nearest stop changes during dragging or tapping.
  final ValueChanged<T> onChange;

  /// Called when the user finishes interacting with the slider.
  final ValueChanged<T>? onChangeEnd;

  /// The style.
  final FMagneticSliderStyleDelta style;

  /// How strongly the thumb pulls toward the nearest stop in `[0, 1]`. Defaults to `0.55`.
  final double magnetStrength;

  /// Whether user interaction is enabled. Defaults to `true`.
  final bool enabled;

  /// Creates an [FMagneticSlider].
  const FMagneticSlider({
    required this.stops,
    required this.value,
    required this.onChange,
    this.onChangeEnd,
    this.style = const .context(),
    this.magnetStrength = 0.55,
    this.enabled = true,
    super.key,
  }) : assert(stops.length >= 2, 'stops must contain at least 2 items'),
       assert(0 <= magnetStrength && magnetStrength <= 1, 'magnetStrength must be between 0 and 1');

  @override
  State<FMagneticSlider<T>> createState() => _FMagneticSliderState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty('stops', stops))
      ..add(DiagnosticsProperty('value', value))
      ..add(ObjectFlagProperty.has('onChange', onChange))
      ..add(ObjectFlagProperty.has('onChangeEnd', onChangeEnd))
      ..add(DiagnosticsProperty('style', style))
      ..add(DoubleProperty('magnetStrength', magnetStrength))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled', ifFalse: 'disabled'));
  }
}

class _FMagneticSliderState<T> extends State<FMagneticSlider<T>> with SingleTickerProviderStateMixin {
  late AnimationController _snapController;
  Animation<double>? _snapAnimation;
  late double _position;
  late int _activeIndex;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(vsync: this)..addListener(_onSnapTick);
    _activeIndex = _indexForValue(widget.value);
    _position = _stopPosition(_activeIndex);
  }

  @override
  void didUpdateWidget(FMagneticSlider<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextIndex = _indexForValue(widget.value);
    if (!_dragging && nextIndex != _activeIndex) {
      _activeIndex = nextIndex;
      _animateTo(_stopPosition(nextIndex), context.theme.magneticSliderStyle.snapDuration);
    }
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  int _indexForValue(T value) {
    final idx = widget.stops.indexWhere((s) => s.value == value);
    return idx == -1 ? 0 : idx;
  }

  double _stopPosition(int index) => index / (widget.stops.length - 1);

  void _onSnapTick() {
    if (_snapAnimation case final animation?) {
      setState(() => _position = animation.value);
    }
  }

  void _animateTo(double target, Duration duration) {
    _snapController
      ..stop()
      ..duration = duration;
    _snapAnimation = Tween<double>(
      begin: _position,
      end: target,
    ).animate(CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic));
    _snapController.forward(from: 0);
  }

  double _rawFromLocalDx(double dx, double width, double thumbSize) {
    final radius = thumbSize / 2;
    final usable = math.max(1.0, width - thumbSize);
    return ((dx - radius) / usable).clamp(0.0, 1.0);
  }

  void _updateDrag(double dx, double width, FMagneticSliderStyle style) {
    final n = widget.stops.length;
    final rawT = _rawFromLocalDx(dx, width, style.thumbSize);
    final nearest = (rawT * (n - 1)).round().clamp(0, n - 1);
    final stopT = _stopPosition(nearest);
    final halfStep = 0.5 / (n - 1);

    final dist = (rawT - stopT).abs();
    final normalizedDist = (dist / halfStep).clamp(0.0, 1.0);
    final warped = math.pow(normalizedDist, 1.0 + widget.magnetStrength * 2.2).toDouble();
    final visualT = (stopT + (rawT - stopT).sign * warped * halfStep).clamp(0.0, 1.0);

    final changed = nearest != _activeIndex;
    setState(() {
      _position = visualT;
      _activeIndex = nearest;
    });

    if (changed) {
      style.snapHapticFeedback();
      widget.onChange(widget.stops[nearest].value);
    }
  }

  void _finishDrag(FMagneticSliderStyle style) {
    setState(() => _dragging = false);
    _animateTo(_stopPosition(_activeIndex), style.snapDuration);
    widget.onChangeEnd?.call(widget.stops[_activeIndex].value);
  }

  void _selectStop(int index, FMagneticSliderStyle style) {
    final clamped = index.clamp(0, widget.stops.length - 1);
    final changed = clamped != _activeIndex;
    setState(() => _activeIndex = clamped);
    _animateTo(_stopPosition(clamped), style.snapDuration);
    if (changed) {
      style.snapHapticFeedback();
      widget.onChange(widget.stops[clamped].value);
    }
    widget.onChangeEnd?.call(widget.stops[clamped].value);
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style(context.theme.magneticSliderStyle);
    final hitHeight = math.max(style.thumbSize + 12, 36.0);
    final n = widget.stops.length;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        SizedBox(
          height: hitHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final radius = style.thumbSize / 2;
              final usable = math.max(1.0, width - style.thumbSize);
              final thumbCenter = radius + _position * usable;
              final activeWidth = thumbCenter.clamp(0.0, width);

              return GestureDetector(
                behavior: .opaque,
                onTapUp: widget.enabled
                    ? (details) {
                        final rawT = _rawFromLocalDx(details.localPosition.dx, width, style.thumbSize);
                        final nearest = (rawT * (n - 1)).round().clamp(0, n - 1);
                        _selectStop(nearest, style);
                      }
                    : null,
                onHorizontalDragStart: widget.enabled
                    ? (details) {
                        _snapController.stop();
                        setState(() => _dragging = true);
                        _updateDrag(details.localPosition.dx, width, style);
                      }
                    : null,
                onHorizontalDragUpdate: widget.enabled
                    ? (details) => _updateDrag(details.localPosition.dx, width, style)
                    : null,
                onHorizontalDragEnd: widget.enabled ? (_) => _finishDrag(style) : null,
                onHorizontalDragCancel: widget.enabled ? () => _finishDrag(style) : null,
                child: Stack(
                  alignment: .centerLeft,
                  clipBehavior: .none,
                  children: [
                    // Inactive full-width pill track
                    Positioned(
                      left: radius - style.trackHeight / 2,
                      right: radius - style.trackHeight / 2,
                      child: SizedBox(
                        height: style.trackHeight,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: const StadiumBorder(),
                            color: style.inactiveTrackColor,
                          ),
                        ),
                      ),
                    ),
                    // Active filled track
                    Positioned(
                      left: radius - style.trackHeight / 2,
                      width: math.max(style.trackHeight, activeWidth - (radius - style.trackHeight / 2)),
                      child: SizedBox(
                        height: style.trackHeight,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            shape: const StadiumBorder(),
                            color: style.activeTrackColor,
                          ),
                        ),
                      ),
                    ),
                    // Magnetic stop dots
                    for (var i = 0; i < n; i++)
                      Positioned(
                        left: radius + _stopPosition(i) * usable - style.stopSize / 2,
                        child: SizedBox.square(
                          dimension: style.stopSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: .circle,
                              color: _stopPosition(i) <= _position + 0.001
                                  ? style.activeStopColor
                                  : style.inactiveStopColor,
                            ),
                          ),
                        ),
                      ),
                    // Tactile thumb
                    Positioned(
                      left: thumbCenter - radius,
                      child: AnimatedScale(
                        scale: _dragging ? 1.12 : 1.0,
                        duration: const Duration(milliseconds: 120),
                        child: SizedBox.square(
                          dimension: style.thumbSize,
                          child: DecoratedBox(decoration: style.thumbDecoration),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SizedBox(height: style.labelSpacing),
        Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            for (var i = 0; i < n; i++)
              Semantics(
                button: true,
                selected: i == _activeIndex,
                label: widget.stops[i].semanticsLabel,
                child: GestureDetector(
                  behavior: .opaque,
                  onTap: widget.enabled ? () => _selectStop(i, style) : null,
                  child: Padding(
                    padding: const .symmetric(horizontal: 4, vertical: 4),
                    child: DefaultTextStyle.merge(
                      style: i == _activeIndex ? style.activeLabelTextStyle : style.labelTextStyle,
                      child: widget.stops[i].label,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// [FMagneticSlider]'s style.
class FMagneticSliderStyle with Diagnosticable, _$FMagneticSliderStyleFunctions {
  /// The active track's color.
  @override
  final Color activeTrackColor;

  /// The inactive track's color.
  @override
  final Color inactiveTrackColor;

  /// The stop indicator color along the active portion of the track.
  @override
  final Color activeStopColor;

  /// The stop indicator color along the inactive portion of the track.
  @override
  final Color inactiveStopColor;

  /// The thumb's decoration.
  @override
  final Decoration thumbDecoration;

  /// The track's height. Defaults to `6`.
  @override
  final double trackHeight;

  /// The thumb's diameter. Defaults to `22`.
  @override
  final double thumbSize;

  /// The stop dot's diameter. Defaults to `6`.
  @override
  final double stopSize;

  /// The vertical spacing between the track and stop labels. Defaults to `10`.
  @override
  final double labelSpacing;

  /// The default label text style for inactive stops.
  @override
  final TextStyle labelTextStyle;

  /// The label text style for the active stop.
  @override
  final TextStyle activeLabelTextStyle;

  /// The duration of the snap-back animation when releasing the thumb.
  @override
  final Duration snapDuration;

  /// The haptic feedback invoked when snapping to a new stop.
  @override
  final Future<void> Function() snapHapticFeedback;

  /// Creates an [FMagneticSliderStyle].
  const FMagneticSliderStyle({
    required this.activeTrackColor,
    required this.inactiveTrackColor,
    required this.activeStopColor,
    required this.inactiveStopColor,
    required this.thumbDecoration,
    required this.labelTextStyle,
    required this.activeLabelTextStyle,
    required this.snapHapticFeedback,
    this.trackHeight = 6,
    this.thumbSize = 22,
    this.stopSize = 6,
    this.labelSpacing = 10,
    this.snapDuration = const Duration(milliseconds: 220),
  });

  /// Creates an [FMagneticSliderStyle] that inherits its properties.
  FMagneticSliderStyle.inherit({
    required FColors colors,
    required FTypography typography,
    required FStyle style,
    required FHapticFeedback hapticFeedback,
  }) : this(
         activeTrackColor: colors.primary,
         inactiveTrackColor: colors.secondary,
         activeStopColor: colors.card,
         inactiveStopColor: colors.mutedForeground.withValues(alpha: 0.45),
         thumbDecoration: ShapeDecoration(
           shape: CircleBorder(side: BorderSide(color: colors.primary, width: style.borderWidth * 2)),
           color: colors.card,
           shadows: const [BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 6)],
         ),
         labelTextStyle: typography.body.xs.copyWith(color: colors.mutedForeground, fontWeight: .w500),
         activeLabelTextStyle: typography.body.xs.copyWith(color: colors.foreground, fontWeight: .w600),
         snapHapticFeedback: hapticFeedback.selectionClick,
       );
}
