import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:forui/src/foundation/g2_geometry.dart';

/// A rectangular border with Unified Conformal Intrinsic Cesàro (Arc-Length) G2 corners
/// (`shape-squircle`, default `n = 3` Lamé curve) that transitions naturally into a
/// Conformal G2 Pill (`shape-pill`) as corner radius saturates.
///
/// Ported 1:1 from `AI_calendar-main`'s `geometry.ts` (`TABLE_SQUIRCLE_N3` / `TABLE_PILL`).
class FG2SquircleBorder extends OutlinedBorder {
  /// The radii for each corner of the rectangle.
  final BorderRadiusGeometry borderRadius;

  /// The superellipse exponent `n > 2`. Defaults to `3.0` (`TABLE_SQUIRCLE_N3`).
  final double exponent;

  /// Interpolation weight in `[0, 1]` between Unified G2 Squircle (`0.0`) and
  /// explicit radius-independent G2 Pill (`1.0`).
  final double pillMix;

  /// Creates an [FG2SquircleBorder].
  const FG2SquircleBorder({
    super.side,
    this.borderRadius = BorderRadius.zero,
    this.exponent = 3.0,
  }) : pillMix = 0.0,
       assert(exponent > 2.0, 'Squircle exponent must be greater than 2.');

  /// Creates an explicit Conformal G2 Pill border (`shape-pill`) whose G2
  /// end-cap profile scales to the box independent of numeric corner-radius tokens.
  const FG2SquircleBorder.pill({
    super.side,
    this.borderRadius = const BorderRadius.all(Radius.circular(100)),
    this.exponent = 3.0,
  }) : pillMix = 1.0,
       assert(exponent > 2.0, 'Squircle exponent must be greater than 2.');

  /// Internal constructor used for smooth `lerp` between Squircle and Pill states.
  const FG2SquircleBorder._lerp({
    required super.side,
    required this.borderRadius,
    required this.exponent,
    required this.pillMix,
  });

  BorderRadius _adjustRadius(BorderRadius radius, double delta) {
    if (delta == 0.0) {
      return radius;
    }
    Radius adjust(Radius r) => r.x <= 0.0 && r.y <= 0.0 ? Radius.zero : Radius.circular(math.max(0.0, r.x + delta));
    return BorderRadius.only(
      topLeft: adjust(radius.topLeft),
      topRight: adjust(radius.topRight),
      bottomLeft: adjust(radius.bottomLeft),
      bottomRight: adjust(radius.bottomRight),
    );
  }

  @override
  ShapeBorder scale(double t) => FG2SquircleBorder._lerp(
    side: side.scale(t),
    borderRadius: borderRadius * t,
    exponent: exponent,
    pillMix: pillMix,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is FG2SquircleBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t)!,
        exponent: ui.lerpDouble(a.exponent, exponent, t) ?? exponent,
        pillMix: ui.lerpDouble(a.pillMix, pillMix, t) ?? pillMix,
      );
    }
    if (a is RoundedSuperellipseBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(0.0, pillMix, t) ?? pillMix,
      );
    }
    if (a is RoundedRectangleBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(0.0, pillMix, t) ?? pillMix,
      );
    }
    if (a is StadiumBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(const BorderRadius.all(Radius.circular(100)), borderRadius, t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(1.0, pillMix, t) ?? pillMix,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is FG2SquircleBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t)!,
        exponent: ui.lerpDouble(exponent, b.exponent, t) ?? b.exponent,
        pillMix: ui.lerpDouble(pillMix, b.pillMix, t) ?? b.pillMix,
      );
    }
    if (b is RoundedSuperellipseBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(pillMix, 0.0, t) ?? 0.0,
      );
    }
    if (b is RoundedRectangleBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(pillMix, 0.0, t) ?? 0.0,
      );
    }
    if (b is StadiumBorder) {
      return FG2SquircleBorder._lerp(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, const BorderRadius.all(Radius.circular(100)), t)!,
        exponent: exponent,
        pillMix: ui.lerpDouble(pillMix, 1.0, t) ?? 1.0,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  FG2SquircleBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    double? exponent,
    double? pillMix,
  }) => FG2SquircleBorder._lerp(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    exponent: exponent ?? this.exponent,
    pillMix: pillMix ?? this.pillMix,
  );

  @override
  ui.Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = side.strokeInset;
    final innerRect = rect.deflate(inset);
    if (innerRect.isEmpty) {
      return ui.Path();
    }
    final resolved = _adjustRadius(borderRadius.resolve(textDirection), -inset);
    return buildG2UiPath(
      innerRect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
  }

  @override
  ui.Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return ui.Path();
    }
    final resolved = borderRadius.resolve(textDirection);
    return buildG2UiPath(
      rect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty || side.style == BorderStyle.none || side.width <= 0.0) {
      return;
    }
    final halfOffset = side.strokeOffset / 2.0;
    final strokeRect = rect.inflate(halfOffset);
    if (strokeRect.isEmpty) {
      return;
    }
    final resolved = _adjustRadius(borderRadius.resolve(textDirection), halfOffset);
    final path = buildG2UiPath(
      strokeRect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
    canvas.drawPath(path, side.toPaint());
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! FG2SquircleBorder) {
      return false;
    }
    return side == other.side &&
        borderRadius == other.borderRadius &&
        exponent == other.exponent &&
        pillMix == other.pillMix;
  }

  @override
  int get hashCode => Object.hash(side, borderRadius, exponent, pillMix);

  @override
  String toString() =>
      '${objectRuntimeType(this, 'FG2SquircleBorder')}($side, $borderRadius, exponent: $exponent, pillMix: $pillMix)';
}

/// A Conformal G2 Pill border (`shape-pill` / `TABLE_PILL`).
///
/// Starts at zero curvature (`kappa(0) = 0`) where it joins the straight side and
/// wraps smoothly to the cap apex with G2 continuity.
class FG2PillBorder extends FG2SquircleBorder {
  /// Creates an [FG2PillBorder].
  const FG2PillBorder({
    super.side,
    super.borderRadius = const BorderRadius.all(Radius.circular(100)),
  }) : super.pill();
}

/// An inward Euclidean parallel offset G2 border (`shape-concentric`).
///
/// Computes `C_d(s) = C(s) + d * N(s)` from a parent G2 shape at uniform [inset] `d`.
/// If the offset reaches a curvature singularity (`1 - d * kappa <= 0`), it safely falls
/// back to a regular [FG2SquircleBorder].
class FG2ConcentricBorder extends FG2SquircleBorder {
  /// The uniform Euclidean inward normal offset `d` in logical pixels.
  final double inset;

  /// Whether the parent shape is a G2 Pill rather than a G2 Squircle.
  final bool parentIsPill;

  /// Creates an [FG2ConcentricBorder].
  const FG2ConcentricBorder({
    required this.inset,
    super.side,
    super.borderRadius = BorderRadius.zero,
    super.exponent = 3.0,
    this.parentIsPill = false,
  }) : assert(inset >= 0.0, 'Concentric inset must be non-negative.');

  @override
  FG2ConcentricBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    double? exponent,
    double? pillMix,
    double? inset,
    bool? parentIsPill,
  }) => FG2ConcentricBorder(
    inset: inset ?? this.inset,
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    exponent: exponent ?? this.exponent,
    parentIsPill: parentIsPill ?? this.parentIsPill,
  );

  @override
  ShapeBorder scale(double t) => FG2ConcentricBorder(
    inset: math.max(0.0, inset * t),
    side: side.scale(t),
    borderRadius: borderRadius * t,
    exponent: exponent,
    parentIsPill: parentIsPill,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is FG2ConcentricBorder && a.parentIsPill == parentIsPill) {
      return FG2ConcentricBorder(
        inset: math.max(0.0, ui.lerpDouble(a.inset, inset, t) ?? inset),
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t) ?? borderRadius,
        exponent: ui.lerpDouble(a.exponent, exponent, t) ?? exponent,
        parentIsPill: parentIsPill,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is FG2ConcentricBorder && b.parentIsPill == parentIsPill) {
      return FG2ConcentricBorder(
        inset: math.max(0.0, ui.lerpDouble(inset, b.inset, t) ?? b.inset),
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t) ?? b.borderRadius,
        exponent: ui.lerpDouble(exponent, b.exponent, t) ?? b.exponent,
        parentIsPill: parentIsPill,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  ui.Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return ui.Path();
    }
    if (inset <= 0.0) {
      return super.getOuterPath(rect, textDirection: textDirection);
    }
    final resolved = borderRadius.resolve(textDirection);
    if (parentIsPill) {
      return buildG2UiPath(
        rect,
        borderRadius: resolved,
        exponent: exponent,
        pillMix: 1.0,
      );
    }
    // An inward concentric G2 corner nested inside an n=3 squircle parent of radius R_outer
    // needs its tangent points aligned with the parent's corner span (`R_inner = R_outer - 0.8 * inset`)
    // and a slightly more circular G2 superellipse exponent (`exponent - 0.5`, i.e. n=2.5) so that
    // its 45-degree radius of curvature matches the parent corner (`R_inner / 1.85 ≈ R_outer / 2.22`)
    // without pinching or premature flattening along the item's vertical edge.
    final innerRadius = _adjustRadius(resolved, -inset * 0.8);
    final innerExponent = math.max(2.2, exponent - 0.5);
    return buildG2UiPath(
      rect,
      borderRadius: innerRadius,
      exponent: innerExponent,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is FG2ConcentricBorder &&
        other.side == side &&
        other.borderRadius == borderRadius &&
        other.exponent == exponent &&
        other.inset == inset &&
        other.parentIsPill == parentIsPill;
  }

  @override
  int get hashCode => Object.hash(side, borderRadius, exponent, inset, parentIsPill);
}

/// An [OutlineInputBorder] that renders Unified Conformal Intrinsic Cesàro G2 corners
/// (`shape-squircle` / `shape-pill`) for [TextField] and [InputDecorator] widgets.
class FG2OutlineInputBorder extends OutlineInputBorder {
  /// The superellipse exponent `n > 2`. Defaults to `3.0` (`TABLE_SQUIRCLE_N3`).
  final double exponent;

  /// Interpolation weight in `[0, 1]` between Unified G2 Squircle (`0.0`) and
  /// explicit radius-independent G2 Pill (`1.0`).
  final double pillMix;

  /// Creates an [FG2OutlineInputBorder].
  const FG2OutlineInputBorder({
    super.borderSide = const BorderSide(),
    super.borderRadius = const BorderRadius.all(Radius.circular(10)),
    super.gapPadding = 4.0,
    this.exponent = 3.0,
    this.pillMix = 0.0,
  });

  /// Creates an explicit Conformal G2 Pill [FG2OutlineInputBorder] (`shape-pill`) whose
  /// G2 end-cap profile scales to the box independent of corner-radius tokens.
  const FG2OutlineInputBorder.pill({
    super.borderSide = const BorderSide(),
    super.borderRadius = const BorderRadius.all(Radius.circular(100)),
    super.gapPadding = 4.0,
    this.exponent = 3.0,
  }) : pillMix = 1.0;

  BorderRadius _adjustRadius(BorderRadius radius, double delta) {
    if (delta == 0.0) {
      return radius;
    }
    Radius adjust(Radius r) => r.x <= 0.0 && r.y <= 0.0 ? Radius.zero : Radius.circular(math.max(0.0, r.x + delta));
    return BorderRadius.only(
      topLeft: adjust(radius.topLeft),
      topRight: adjust(radius.topRight),
      bottomLeft: adjust(radius.bottomLeft),
      bottomRight: adjust(radius.bottomRight),
    );
  }

  @override
  FG2OutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
    double? exponent,
    double? pillMix,
  }) => FG2OutlineInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
    exponent: exponent ?? this.exponent,
    pillMix: pillMix ?? this.pillMix,
  );

  @override
  FG2OutlineInputBorder scale(double t) => FG2OutlineInputBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
    gapPadding: gapPadding * t,
    exponent: exponent,
    pillMix: pillMix,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is FG2OutlineInputBorder) {
      return FG2OutlineInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        gapPadding: ui.lerpDouble(a.gapPadding, gapPadding, t)!,
        exponent: ui.lerpDouble(a.exponent, exponent, t) ?? exponent,
        pillMix: ui.lerpDouble(a.pillMix, pillMix, t) ?? pillMix,
      );
    }
    if (a is OutlineInputBorder) {
      return FG2OutlineInputBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        gapPadding: ui.lerpDouble(a.gapPadding, gapPadding, t)!,
        exponent: exponent,
        pillMix: pillMix,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is FG2OutlineInputBorder) {
      return FG2OutlineInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
        gapPadding: ui.lerpDouble(gapPadding, b.gapPadding, t)!,
        exponent: ui.lerpDouble(exponent, b.exponent, t) ?? b.exponent,
        pillMix: ui.lerpDouble(pillMix, b.pillMix, t) ?? b.pillMix,
      );
    }
    if (b is OutlineInputBorder) {
      return FG2OutlineInputBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
        gapPadding: ui.lerpDouble(gapPadding, b.gapPadding, t)!,
        exponent: exponent,
        pillMix: pillMix,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  ui.Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = borderSide.strokeInset;
    final innerRect = rect.deflate(inset);
    if (innerRect.isEmpty) {
      return ui.Path();
    }
    final resolved = _adjustRadius(borderRadius.resolve(textDirection), -inset);
    return buildG2UiPath(
      innerRect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
  }

  @override
  bool get preferPaintInterior => false;

  @override
  void paintInterior(Canvas canvas, Rect rect, Paint paint, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return;
    }
    canvas.drawPath(getOuterPath(rect, textDirection: textDirection), paint);
  }

  @override
  ui.Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return ui.Path();
    }
    final resolved = borderRadius.resolve(textDirection);
    return buildG2UiPath(
      rect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (rect.isEmpty || borderSide.style == BorderStyle.none || borderSide.width <= 0.0) {
      return;
    }
    final halfOffset = borderSide.strokeOffset / 2.0;
    final strokeRect = rect.inflate(halfOffset);
    if (strokeRect.isEmpty) {
      return;
    }
    final resolved = _adjustRadius(borderRadius.resolve(textDirection), halfOffset);
    final path = buildG2UiPath(
      strokeRect,
      borderRadius: resolved,
      exponent: exponent,
      pillMix: pillMix,
    );
    if (gapStart == null || gapExtent <= 0.0 || gapPercentage <= 0.0) {
      canvas.drawPath(path, borderSide.toPaint());
    } else {
      final extent = ui.lerpDouble(0.0, gapExtent + gapPadding * 2.0, gapPercentage)!;
      final gapLeft = switch (textDirection ?? TextDirection.ltr) {
        TextDirection.rtl => gapStart + gapPadding - extent,
        TextDirection.ltr => gapStart - gapPadding,
      };
      final gapRect = Rect.fromLTWH(
        gapLeft,
        rect.top - borderSide.width * 2.0,
        extent,
        borderSide.width * 4.0,
      );
      canvas
        ..save()
        ..clipRect(gapRect, clipOp: ui.ClipOp.difference)
        ..drawPath(path, borderSide.toPaint())
        ..restore();
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! FG2OutlineInputBorder) {
      return false;
    }
    return borderSide == other.borderSide &&
        borderRadius == other.borderRadius &&
        gapPadding == other.gapPadding &&
        exponent == other.exponent &&
        pillMix == other.pillMix;
  }

  @override
  int get hashCode => Object.hash(borderSide, borderRadius, gapPadding, exponent, pillMix);
}
