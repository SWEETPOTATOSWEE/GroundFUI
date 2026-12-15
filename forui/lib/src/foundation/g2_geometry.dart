import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// A 2D point `(x, y)` in logical pixels, clockwise.
typedef FG2Point = (double, double);

/// A cubic Bézier segment `(p0, p1, p2, p3)`.
typedef FG2Cubic = (FG2Point, FG2Point, FG2Point, FG2Point);

/// A segment in a G2 shape contour: either a straight line (2 points) or a cubic Bézier (4 points).
@immutable
sealed class FG2Segment {
  const FG2Segment();

  /// Starting point of the segment.
  FG2Point get start;

  /// Ending point of the segment.
  FG2Point get end;

  /// Control points as a list (length 2 for line, length 4 for cubic).
  List<FG2Point> get points;
}

/// A straight line segment `(p0, p1)`.
@immutable
final class FG2LineSegment extends FG2Segment {
  /// The start point.
  final FG2Point p0;

  /// The end point.
  final FG2Point p1;

  /// Creates an [FG2LineSegment].
  const FG2LineSegment(this.p0, this.p1);

  @override
  FG2Point get start => p0;

  @override
  FG2Point get end => p1;

  @override
  List<FG2Point> get points => [p0, p1];
}

/// A cubic Bézier segment `(p0, p1, p2, p3)`.
@immutable
final class FG2CubicSegment extends FG2Segment {
  /// The cubic control points.
  final FG2Cubic cubic;

  /// Creates an [FG2CubicSegment].
  const FG2CubicSegment(this.cubic);

  @override
  FG2Point get start => cubic.$1;

  @override
  FG2Point get end => cubic.$4;

  @override
  List<FG2Point> get points => [cubic.$1, cubic.$2, cubic.$3, cubic.$4];
}

/// Physical corners retained by edge-group shapes.
@immutable
final class FG2Corners {
  /// Whether the top-left corner is rounded.
  final bool topLeft;

  /// Whether the top-right corner is rounded.
  final bool topRight;

  /// Whether the bottom-right corner is rounded.
  final bool bottomRight;

  /// Whether the bottom-left corner is rounded.
  final bool bottomLeft;

  /// Creates an [FG2Corners].
  const FG2Corners({
    this.topLeft = true,
    this.topRight = true,
    this.bottomRight = true,
    this.bottomLeft = true,
  });

  /// True if all four corners are rounded.
  bool get allEnabled => topLeft && topRight && bottomRight && bottomLeft;

  /// A compact 4-character bitmask key for caching.
  String get cacheKey =>
      '${topLeft ? '1' : '0'}${topRight ? '1' : '0'}${bottomRight ? '1' : '0'}${bottomLeft ? '1' : '0'}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FG2Corners &&
          topLeft == other.topLeft &&
          topRight == other.topRight &&
          bottomRight == other.bottomRight &&
          bottomLeft == other.bottomLeft;

  @override
  int get hashCode => Object.hash(topLeft, topRight, bottomRight, bottomLeft);
}

/// Input parameters for generating a G2 shape.
@immutable
final class FG2ShapeInput {
  /// Box width in logical pixels.
  final double width;

  /// Box height in logical pixels.
  final double height;

  /// Requested corner radius in logical pixels.
  final double? radius;

  /// Superellipse exponent for Squircle geometry. Values greater than 2 retain G2 straight-edge joins.
  final double? exponent;

  /// Physical corners retained by edge-group shapes. Omitted means all corners.
  final FG2Corners? corners;

  /// Creates an [FG2ShapeInput].
  const FG2ShapeInput({
    required this.width,
    required this.height,
    this.radius,
    this.exponent,
    this.corners,
  });
}

/// Output geometry for a G2 shape.
@immutable
class FG2ShapeGeometry {
  /// The input parameters used to generate this shape.
  final FG2ShapeInput input;

  /// Ordered clockwise contour segments.
  final List<FG2Segment> segments;

  /// Serialized SVG path string (`M ... L ... C ... Z`).
  final String path;

  /// Creates an [FG2ShapeGeometry].
  const FG2ShapeGeometry({
    required this.input,
    required this.segments,
    required this.path,
  });

  /// Converts the segments into a Flutter [ui.Path] offset by [offset].
  ui.Path toUiPath([Offset offset = Offset.zero]) {
    final uiPath = ui.Path();
    if (segments.isEmpty) {
      return uiPath;
    }
    final dx = offset.dx;
    final dy = offset.dy;
    final first = segments.first.start;
    uiPath.moveTo(first.$1 + dx, first.$2 + dy);
    for (final segment in segments) {
      switch (segment) {
        case FG2LineSegment(:final p1):
          uiPath.lineTo(p1.$1 + dx, p1.$2 + dy);
        case FG2CubicSegment(:final cubic):
          uiPath.cubicTo(
            cubic.$2.$1 + dx,
            cubic.$2.$2 + dy,
            cubic.$3.$1 + dx,
            cubic.$3.$2 + dy,
            cubic.$4.$1 + dx,
            cubic.$4.$2 + dy,
          );
      }
    }
    uiPath.close();
    return uiPath;
  }
}

/// Result of an inward Euclidean parallel offset operation.
@immutable
final class FG2ShapeOffsetResult {
  /// True if the inward parallel offset is free of curvature singularities.
  final bool valid;

  /// The resulting offset geometry when [valid] is true.
  final FG2ShapeGeometry? geometry;

  /// Failure reason (`negative-inset`, `curvature-singularity`, or `fit-failed`) when [valid] is false.
  final String? reason;

  /// Creates an [FG2ShapeOffsetResult].
  const FG2ShapeOffsetResult({
    required this.valid,
    required this.geometry,
    this.reason,
  });
}

/// Diagnostic metrics for a Unified G2 shape.
@immutable
final class FG2UnifiedMetrics {
  /// Horizontal saturation factor in `[0, 1]`.
  final double sigmaX;

  /// Vertical saturation factor in `[0, 1]`.
  final double sigmaY;

  /// Horizontal corner extent in logical pixels.
  final double extentX;

  /// Vertical corner extent in logical pixels.
  final double extentY;

  /// Curvature at the straight-edge join (`u = 0`).
  final double startCurvature;

  /// Curvature immediately before the corner midpoint (`u = 0.5-`).
  final double shoulderCurvature1;

  /// Curvature immediately after the corner midpoint (`u = 0.5+`).
  final double shoulderCurvature2;

  /// Absolute curvature jump across the corner midpoint.
  final double shoulderCurvatureDiff;

  /// Curvature at the corner end (`u = 1`).
  final double endCurvature;

  /// Active geometric regime (`G2 Squircle`, `G2 Morphing`, `G2 Pill`, or `G2 Circle`).
  final String regime;

  /// Creates an [FG2UnifiedMetrics].
  const FG2UnifiedMetrics({
    required this.sigmaX,
    required this.sigmaY,
    required this.extentX,
    required this.extentY,
    required this.startCurvature,
    required this.shoulderCurvature1,
    required this.shoulderCurvature2,
    required this.shoulderCurvatureDiff,
    required this.endCurvature,
    required this.regime,
  });
}

/// Full Unified G2 geometry with cubics, lines, shoulders, and curvature metrics.
@immutable
final class FG2UnifiedGeometry extends FG2ShapeGeometry {
  /// All cubic Bézier segments across the four corners.
  final List<FG2Cubic> cubics;

  /// The four straight-edge line segments.
  final List<(FG2Point, FG2Point)> lines;

  /// The four corner midpoint shoulder positions.
  final List<FG2Point> shoulders;

  /// Differential geometry and regime metrics.
  final FG2UnifiedMetrics metrics;

  /// Creates an [FG2UnifiedGeometry].
  const FG2UnifiedGeometry({
    required super.input,
    required super.segments,
    required super.path,
    required this.cubics,
    required this.lines,
    required this.shoulders,
    required this.metrics,
  });
}

/// Differential geometry sample at parameter `t`.
@immutable
final class FG2Sample {
  /// Evaluated point on the curve.
  final FG2Point point;

  /// Unit tangent vector at [point].
  final FG2Point tangent;

  /// Signed curvature `kappa` at [point].
  final double curvature;

  /// Parametric speed `|C'(t)|` at [point].
  final double speed;

  /// Creates an [FG2Sample].
  const FG2Sample({
    required this.point,
    required this.tangent,
    required this.curvature,
    required this.speed,
  });
}

typedef _FG2Curve = FG2Sample Function(double t);

const int _segmentsPerCorner = 6;
const double _pillEndSlope = -2.4;
const double _pillCurvatureMean = 2.0 / 3.0 - _pillEndSlope / 6.0;

@pragma('vm:prefer-inline')
FG2Point _add(FG2Point a, FG2Point b) => (a.$1 + b.$1, a.$2 + b.$2);

@pragma('vm:prefer-inline')
FG2Point _sub(FG2Point a, FG2Point b) => (a.$1 - b.$1, a.$2 - b.$2);

@pragma('vm:prefer-inline')
FG2Point _scale(FG2Point a, double n) => (a.$1 * n, a.$2 * n);

@pragma('vm:prefer-inline')
double _cross(FG2Point a, FG2Point b) => a.$1 * b.$2 - a.$2 * b.$1;

@pragma('vm:prefer-inline')
double _length(FG2Point p) => math.sqrt(p.$1 * p.$1 + p.$2 * p.$2);

@pragma('vm:prefer-inline')
double _clamp01(double n) => n < 0.0 ? 0.0 : (n > 1.0 ? 1.0 : n);

@pragma('vm:prefer-inline')
double _mix(double a, double b, double t) => a + (b - a) * t;

@pragma('vm:prefer-inline')
double _smoothstep(double t) {
  final u = _clamp01(t);
  return u * u * (3.0 - 2.0 * u);
}

// 8-point Gauss-Legendre quadrature on [-1, 1] for exact arc-length position integration.
const List<double> _gaussNodes = [
  -0.9602898564975363,
  -0.7966664774136267,
  -0.525532409916329,
  -0.1834346424956498,
  0.1834346424956498,
  0.525532409916329,
  0.7966664774136267,
  0.9602898564975363,
];

const List<double> _gaussWeights = [
  0.1012285362903763,
  0.2223810344533745,
  0.3137066458778873,
  0.362683783378362,
  0.362683783378362,
  0.3137066458778873,
  0.2223810344533745,
  0.1012285362903763,
];

final LinkedHashMap<String, FG2UnifiedGeometry> _shapeCache = LinkedHashMap<String, FG2UnifiedGeometry>();
final LinkedHashMap<String, List<FG2Cubic>> _unitQuarterCache = LinkedHashMap<String, List<FG2Cubic>>();

const List<double> _lanczosCoefficients = [
  0.99999999999980993,
  676.5203681218851,
  -1259.1392167224028,
  771.32342877765313,
  -176.61502916214059,
  12.507343278686905,
  -0.13857109526572012,
  9.9843695780195716e-6,
  1.5056327351493116e-7,
];

double _logGamma(double value) {
  final shifted = value - 1.0;
  var series = _lanczosCoefficients[0];
  for (var i = 1; i < _lanczosCoefficients.length; i++) {
    series += _lanczosCoefficients[i] / (shifted + i);
  }
  final t = shifted + 7.5;
  return 0.5 * math.log(2.0 * math.pi) + (shifted + 0.5) * math.log(t) - t + math.log(series);
}

/// Radius multiplier that preserves removed-corner area in a round fallback for a superellipse N.
double squircleRoundFallbackScale(double exponent) {
  if (!exponent.isFinite || exponent <= 2.0) {
    throw RangeError('Squircle exponent must be greater than 2');
  }
  final logQuarterArea = 2.0 * _logGamma(1.0 + 1.0 / exponent) - _logGamma(1.0 + 2.0 / exponent);
  // -expm1(x) == 1 - exp(x)
  final superellipseCornerArea = 1.0 - math.exp(logQuarterArea);
  const roundCornerArea = 1.0 - math.pi / 4.0;
  return math.sqrt(superellipseCornerArea / roundCornerArea);
}

/// Evaluates a Bézier control polygon at parameter `t` in `[0, 1]` using De Casteljau's algorithm.
FG2Point evaluateBezier(List<FG2Point> points, double t) {
  final n = points.length;
  final wx = List<double>.generate(n, (i) => points[i].$1, growable: false);
  final wy = List<double>.generate(n, (i) => points[i].$2, growable: false);
  for (var k = n - 1; k > 0; k--) {
    for (var i = 0; i < k; i++) {
      wx[i] = _mix(wx[i], wx[i + 1], t);
      wy[i] = _mix(wy[i], wy[i + 1], t);
    }
  }
  return (wx[0], wy[0]);
}

List<FG2Point> _derivative(List<FG2Point> points) {
  final degree = (points.length - 1).toDouble();
  return List<FG2Point>.generate(
    points.length - 1,
    (i) => _scale(_sub(points[i + 1], points[i]), degree),
    growable: false,
  );
}

/// Samples position, unit tangent, speed, and signed curvature of a Bézier segment at `t`.
FG2Sample sampleBezier(FG2Segment segment, double t) => sampleBezierPoints(segment.points, t);

/// Samples position, unit tangent, speed, and signed curvature of control points at `t`.
FG2Sample sampleBezierPoints(List<FG2Point> points, double t) {
  final first = _derivative(points);
  final v = evaluateBezier(first, t);
  final speed = _length(v);
  if (speed <= 1e-12) {
    return FG2Sample(point: evaluateBezier(points, t), tangent: (1.0, 0.0), speed: 0.0, curvature: 0.0);
  }
  final a = first.length > 1 ? evaluateBezier(_derivative(first), t) : (0.0, 0.0);
  return FG2Sample(
    point: evaluateBezier(points, t),
    tangent: _scale(v, 1.0 / speed),
    speed: speed,
    curvature: _cross(v, a) / (speed * speed * speed),
  );
}

/// Intrinsic Cesàro (Arc-Length) tangent angle profile `theta(u)` for `u` in `[0, 1]`.
double _intrinsicHeading(double u, double wSquircle, double wPill, double wCircle) {
  final t = _clamp01(u);
  final hSquircle = 3.0 * t * t - 2.0 * t * t * t;
  final hPill =
      ((1.0 - _pillEndSlope / 2.0) * t * t - ((1.0 - _pillEndSlope) / 3.0) * t * t * t) / _pillCurvatureMean;
  final hCircle = t;
  return (math.pi / 2.0) * (wSquircle * hSquircle + wPill * hPill + wCircle * hCircle);
}

/// Intrinsic Cesàro (Arc-Length) curvature profile `theta'(u)` for `u` in `[0, 1]`.
double _intrinsicCurvature(double u, double wSquircle, double wPill, double wCircle) {
  final t = _clamp01(u);
  final kSquircle = 6.0 * t * (1.0 - t);
  final kPill = (1.0 - (1.0 - t) * (1.0 - t) - _pillEndSlope * t * (1.0 - t)) / _pillCurvatureMean;
  const kCircle = 1.0;
  return (math.pi / 2.0) * (wSquircle * kSquircle + wPill * kPill + wCircle * kCircle);
}

FG2Point _integrateIntrinsicArc(
  double u0,
  double u1,
  double wSquircle,
  double wPill,
  double wCircle,
) {
  final mid = 0.5 * (u0 + u1);
  final half = 0.5 * (u1 - u0);
  var dx = 0.0;
  var dy = 0.0;
  for (var i = 0; i < _gaussNodes.length; i++) {
    final u = mid + half * _gaussNodes[i];
    final theta = _intrinsicHeading(u, wSquircle, wPill, wCircle);
    final w = _gaussWeights[i];
    dx += w * math.cos(theta);
    dy += w * math.sin(theta);
  }
  return (dx * half, dy * half);
}

final FG2Point _pillIntrinsicEnd = _integrateIntrinsicArc(0.0, 1.0, 0.0, 1.0, 0.0);

/// Aspect ratio of the intrinsic G2 Pill end-cap (`dx / dy`).
final double pillCapAspectRatio = _pillIntrinsicEnd.$1 / _pillIntrinsicEnd.$2;

final class _Kinematics {
  final FG2Point point;
  final FG2Point first;
  final FG2Point second;

  const _Kinematics({required this.point, required this.first, required this.second});
}

/// Exact, regular parameterization of `x^n + (1-y)^n = 1` from top to side for custom exponents.
_Kinematics _superellipseKinematics(double t, double exponent) {
  final u = _clamp01(t);
  if (u == 0.0) {
    return const _Kinematics(point: (0.0, 0.0), first: (1.0, 0.0), second: (2.0, 0.0));
  }
  if (u == 1.0) {
    return const _Kinematics(point: (1.0, 1.0), first: (0.0, 1.0), second: (0.0, 0.0));
  }

  final oneMinusU = 1.0 - u;
  final q = u / oneMinusU;
  final qPrime = 1.0 / (oneMinusU * oneMinusU);
  final qSecond = 2.0 / (oneMinusU * oneMinusU * oneMinusU);
  final qN = math.pow(q, exponent).toDouble();
  final sum = 1.0 + qN;
  final root = math.pow(sum, -1.0 / exponent).toDouble();
  final derivativeFactor = math.pow(sum, -1.0 - 1.0 / exponent).toDouble();
  final dx = qPrime * derivativeFactor;
  final qExpMinus1 = math.pow(q, exponent - 1.0).toDouble();
  final dx2 =
      qSecond * derivativeFactor -
      (exponent + 1.0) * qExpMinus1 * qPrime * qPrime * math.pow(sum, -2.0 - 1.0 / exponent).toDouble();
  return _Kinematics(
    point: (q * root, 1.0 - root),
    first: (dx, qExpMinus1 * dx),
    second: (
      dx2,
      (exponent - 1.0) * math.pow(q, exponent - 2.0).toDouble() * qPrime * dx + qExpMinus1 * dx2,
    ),
  );
}

/// Solves the two endpoint-curvature equations for positive cubic handles `(a, b)`:
///   `k0 * a^2 = (2/3) * (A - b * s)`
///   `k1 * b^2 = (2/3) * (B - a * s)`
FG2Cubic? _fit(_FG2Curve curve, double t0, double t1) {
  final start = curve(t0);
  final end = curve(t1);
  final chord = _sub(end.point, start.point);
  final size = _length(chord);
  if (size <= 1e-12 || !size.isFinite) {
    return null;
  }
  final s = _cross(start.tangent, end.tangent);
  final A = _cross(start.tangent, chord) / size;
  final B = _cross(chord, end.tangent) / size;
  final k0 = math.max(0.0, start.curvature) * size;
  final k1 = math.max(0.0, end.curvature) * size;

  final aInit = (start.speed * (t1 - t0)) / (3.0 * size);
  final bInit = (end.speed * (t1 - t0)) / (3.0 * size);
  var a = aInit;
  var b = bInit;

  if (k0 <= 1e-14 && k1 <= 1e-14) {
    a = 1.0 / 3.0;
    b = 1.0 / 3.0;
  } else if (k0 <= 1e-14 && s > 1e-12) {
    b = A / s;
    a = (B - 1.5 * k1 * b * b) / s;
  } else if (k1 <= 1e-14 && s > 1e-12) {
    a = B / s;
    b = (A - 1.5 * k0 * a * a) / s;
  } else {
    var converged = false;
    for (var i = 0; i < 30; i++) {
      final f = k0 * a * a - (2.0 / 3.0) * (A - b * s);
      final g = k1 * b * b - (2.0 / 3.0) * (B - a * s);
      if (math.max(f.abs(), g.abs()) < 1e-13) {
        converged = true;
        break;
      }
      final j00 = 2.0 * k0 * a;
      final j11 = 2.0 * k1 * b;
      final j01 = (2.0 / 3.0) * s;
      final det = j00 * j11 - j01 * j01;
      if (det.abs() < 1e-24) {
        break;
      }
      final da = (f * j11 - g * j01) / det;
      final db = (g * j00 - f * j01) / det;
      var step = 1.0;
      while ((a - step * da <= 0.0 || b - step * db <= 0.0) && step > 1e-6) {
        step /= 2.0;
      }
      a -= step * da;
      b -= step * db;
      if (!(a + b).isFinite || a > 3.0 || b > 3.0) {
        break;
      }
    }
    if (!converged && s > 1e-12 && A > 0.0) {
      final aMax = math.min(3.0, math.sqrt((2.0 * A) / (3.0 * k0)));
      double evalG(double av) {
        final bv = (A - 1.5 * k0 * av * av) / s;
        return k1 * bv * bv - (2.0 / 3.0) * (B - av * s);
      }

      const samples = 64;
      var prevA = aMax * 1e-9;
      var prevG = evalG(prevA);
      var bestDist = double.infinity;
      var found = false;
      for (var i = 1; i <= samples; i++) {
        final currA = aMax * (i / (samples + 1));
        final currG = evalG(currA);
        if (prevG * currG <= 0.0) {
          var lo = prevA;
          var hi = currA;
          var gLo = prevG;
          for (var iter = 0; iter < 60; iter++) {
            final mid = 0.5 * (lo + hi);
            final gMid = evalG(mid);
            if (gLo * gMid <= 0.0) {
              hi = mid;
            } else {
              lo = mid;
              gLo = gMid;
            }
          }
          final rootA = 0.5 * (lo + hi);
          final rootB = (A - 1.5 * k0 * rootA * rootA) / s;
          if (rootA > 0.0 && rootB > 0.0 && rootA <= 3.0 && rootB <= 3.0) {
            final dist = (rootA - aInit) * (rootA - aInit) + (rootB - bInit) * (rootB - bInit);
            if (dist < bestDist) {
              bestDist = dist;
              a = rootA;
              b = rootB;
              found = true;
            }
          }
        }
        prevA = currA;
        prevG = currG;
      }
      if (!found) {
        return null;
      }
    } else if (!converged) {
      return null;
    }
  }

  if (a <= 0.0 || b <= 0.0 || !(a + b).isFinite) {
    return null;
  }
  final result = (
    start.point,
    _add(start.point, _scale(start.tangent, a * size)),
    _sub(end.point, _scale(end.tangent, b * size)),
    end.point,
  );
  final pts = [result.$1, result.$2, result.$3, result.$4];
  if ((sampleBezierPoints(pts, 0.0).curvature - start.curvature).abs() * size > 1e-6 ||
      (sampleBezierPoints(pts, 1.0).curvature - end.curvature).abs() * size > 1e-6) {
    return null;
  }
  return result;
}

List<FG2Cubic> _createIntrinsicQuarterTable(
  double wSquircle,
  double wPill,
  double wCircle,
) {
  const n = _segmentsPerCorner;
  const du = 1.0 / n;
  final points = <FG2Point>[(0.0, 0.0)];
  for (var i = 0; i < n; i++) {
    final step = _integrateIntrinsicArc(i * du, (i + 1) * du, wSquircle, wPill, wCircle);
    final prev = points[i];
    points.add((prev.$1 + step.$1, prev.$2 + step.$2));
  }
  final end = points[n];
  final invX = 1.0 / end.$1;
  final invY = 1.0 / end.$2;

  FG2Sample sampleAt(int idx) {
    final u = idx * du;
    final theta = _intrinsicHeading(u, wSquircle, wPill, wCircle);
    final k = _intrinsicCurvature(u, wSquircle, wPill, wCircle);
    final tangent = idx == 0
        ? const (1.0, 0.0)
        : idx == n
            ? const (0.0, 1.0)
            : (math.cos(theta), math.sin(theta));
    return FG2Sample(
      point: points[idx],
      tangent: tangent,
      speed: 1.0,
      curvature: k,
    );
  }

  final cubics = <FG2Cubic>[];
  for (var i = 0; i < n; i++) {
    final s0 = sampleAt(i);
    final s1 = sampleAt(i + 1);
    final fitted = _fit((t) => t <= i * du + 1e-9 ? s0 : s1, i * du, (i + 1) * du);
    final rawCubic =
        fitted ??
        (
          s0.point,
          _add(s0.point, _scale(s0.tangent, du / 3.0)),
          _sub(s1.point, _scale(s1.tangent, du / 3.0)),
          s1.point,
        );
    cubics.add((
      (rawCubic.$1.$1 * invX, rawCubic.$1.$2 * invY),
      (rawCubic.$2.$1 * invX, rawCubic.$2.$2 * invY),
      (rawCubic.$3.$1 * invX, rawCubic.$3.$2 * invY),
      (rawCubic.$4.$1 * invX, rawCubic.$4.$2 * invY),
    ));
  }
  return List<FG2Cubic>.unmodifiable(cubics);
}

List<FG2Cubic> _createSuperellipseQuarterTable(double exponent) {
  const n = _segmentsPerCorner;
  const du = 1.0 / n;
  FG2Sample base(double t) {
    final sample = _superellipseKinematics(t, exponent);
    final speed = _length(sample.first);
    return FG2Sample(
      point: sample.point,
      tangent: _scale(sample.first, 1.0 / speed),
      speed: speed,
      curvature: _cross(sample.first, sample.second) / (speed * speed * speed),
    );
  }

  final cubics = <FG2Cubic>[];
  for (var i = 0; i < n; i++) {
    final u0 = i * du;
    final u1 = (i + 1) * du;
    final fitted = _fit(base, u0, u1);
    if (fitted != null) {
      cubics.add(fitted);
    } else {
      final s0 = base(u0);
      final s1 = base(u1);
      cubics.add((
        s0.point,
        _add(s0.point, _scale(s0.tangent, (s0.speed * du) / 3.0)),
        _sub(s1.point, _scale(s1.tangent, (s1.speed * du) / 3.0)),
        s1.point,
      ));
    }
  }
  return List<FG2Cubic>.unmodifiable(cubics);
}

/// Precomputed normalized `[0, 1] x [0, 1]` G2 Squircle (`n = 3`) table for `O(1)` runtime evaluation.
final List<FG2Cubic> tableSquircleN3 = _createIntrinsicQuarterTable(1.0, 0.0, 0.0);

/// Precomputed normalized `[0, 1] x [0, 1]` G2 Pill table for `O(1)` runtime evaluation.
final List<FG2Cubic> tablePill = _createIntrinsicQuarterTable(0.0, 1.0, 0.0);

/// Precomputed normalized `[0, 1] x [0, 1]` G2 Circle table for `O(1)` runtime evaluation.
final List<FG2Cubic> tableCircle = _createIntrinsicQuarterTable(0.0, 0.0, 1.0);

List<FG2Cubic> _getNormalizedQuarterCubics(
  double sigmaShort,
  double sigmaLong,
  double exponent,
) {
  if (sigmaShort == 0.0 && (exponent - 3.0).abs() < 1e-9) {
    return tableSquircleN3;
  }
  if (sigmaShort == 1.0 && sigmaLong == 0.0) {
    return tablePill;
  }
  if (sigmaShort == 1.0 && sigmaLong == 1.0) {
    return tableCircle;
  }
  final key = '${sigmaShort.toStringAsFixed(6)}:${sigmaLong.toStringAsFixed(6)}:${exponent.toStringAsFixed(6)}';
  final cached = _unitQuarterCache[key];
  if (cached != null) {
    return cached;
  }

  final built = sigmaShort == 0.0
      ? _createSuperellipseQuarterTable(exponent)
      : _createIntrinsicQuarterTable(
          1.0 - sigmaShort,
          sigmaShort * (1.0 - sigmaLong),
          sigmaShort * sigmaLong,
        );
  _unitQuarterCache[key] = built;
  if (_unitQuarterCache.length > 128) {
    _unitQuarterCache.remove(_unitQuarterCache.keys.first);
  }
  return built;
}

List<FG2Cubic> _buildQuarterCubics(
  double a,
  double b,
  double sigmaShort,
  double sigmaLong,
  double exponent,
) {
  final unit = _getNormalizedQuarterCubics(sigmaShort, sigmaLong, exponent);
  return List<FG2Cubic>.generate(
    unit.length,
    (i) {
      final c = unit[i];
      return (
        (c.$1.$1 * a, c.$1.$2 * b),
        (c.$2.$1 * a, c.$2.$2 * b),
        (c.$3.$1 * a, c.$3.$2 * b),
        (c.$4.$1 * a, c.$4.$2 * b),
      );
    },
    growable: false,
  );
}

String _formatNumber(double n) {
  final fixed = n.toStringAsFixed(7);
  // Match JS Number(n.toFixed(7)).toString() behavior by stripping trailing zeros.
  var end = fixed.length;
  if (fixed.contains('.')) {
    while (end > 0 && fixed.codeUnitAt(end - 1) == 0x30 /* '0' */) {
      end--;
    }
    if (end > 0 && fixed.codeUnitAt(end - 1) == 0x2E /* '.' */) {
      end--;
    }
  }
  final result = fixed.substring(0, end);
  return result == '-0' ? '0' : result;
}

String _formatPoint(FG2Point p) => '${_formatNumber(p.$1)} ${_formatNumber(p.$2)}';

/// Serializes segments into an SVG path string matching `geometry.ts`.
String serializeG2Segments(List<FG2Segment> segments) {
  if (segments.isEmpty) {
    return '';
  }
  final buffer = StringBuffer('M${_formatPoint(segments.first.start)} ');
  for (var i = 0; i < segments.length; i++) {
    if (i > 0) {
      buffer.write(' ');
    }
    switch (segments[i]) {
      case FG2LineSegment(:final p1):
        buffer.write('L${_formatPoint(p1)}');
      case FG2CubicSegment(:final cubic):
        buffer.write('C${_formatPoint(cubic.$2)} ${_formatPoint(cubic.$3)} ${_formatPoint(cubic.$4)}');
    }
  }
  buffer.write(' Z');
  return buffer.toString();
}

String _serializeFixedTopology(List<List<FG2Cubic>> corners) {
  final tr = corners[0];
  final br = corners[1];
  final bl = corners[2];
  final tl = corners[3];
  const lastIdx = _segmentsPerCorner - 1;
  String formatCubic(FG2Cubic c) => 'C${_formatPoint(c.$2)} ${_formatPoint(c.$3)} ${_formatPoint(c.$4)}';
  return [
    'M${_formatPoint(tl[lastIdx].$4)}',
    'L${_formatPoint(tr[0].$1)}',
    ...tr.map(formatCubic),
    'L${_formatPoint(br[0].$1)}',
    ...br.map(formatCubic),
    'L${_formatPoint(bl[0].$1)}',
    ...bl.map(formatCubic),
    'L${_formatPoint(tl[0].$1)}',
    ...tl.map(formatCubic),
    'Z',
  ].join(' ');
}

enum _FG2Mode { unified, pill, circle }

FG2UnifiedGeometry _createUnifiedShapeInternal(
  FG2ShapeInput input,
  _FG2Mode mode,
) {
  final rawRadius = input.radius ?? 0.0;
  final exponent = input.exponent ?? 3.0;
  if (!input.width.isFinite ||
      !input.height.isFinite ||
      (mode == _FG2Mode.unified && (!rawRadius.isFinite || !exponent.isFinite || exponent <= 2.0))) {
    throw ArgumentError('Non-finite shape input');
  }

  const emptyMetrics = FG2UnifiedMetrics(
    sigmaX: 0.0,
    sigmaY: 0.0,
    extentX: 0.0,
    extentY: 0.0,
    startCurvature: 0.0,
    shoulderCurvature1: 0.0,
    shoulderCurvature2: 0.0,
    shoulderCurvatureDiff: 0.0,
    endCurvature: 0.0,
    regime: 'G2 Squircle',
  );
  if (input.width <= 0.0 || input.height <= 0.0) {
    return FG2UnifiedGeometry(
      input: input,
      segments: const [],
      path: '',
      cubics: const [],
      lines: const [],
      shoulders: const [],
      metrics: emptyMetrics,
    );
  }

  final corners = input.corners ?? const FG2Corners();
  final allCornersEnabled = corners.allEnabled;
  final cornerKey = corners.cacheKey;
  final cacheRadius = mode == _FG2Mode.unified ? math.max(0.0, rawRadius) : 0.0;
  final cacheExponent = mode == _FG2Mode.unified ? exponent : 3.0;
  final cacheKey =
      '${mode.name}:${input.width.toStringAsPrecision(12)}:${input.height.toStringAsPrecision(12)}:${cacheRadius.toStringAsPrecision(12)}:${cacheExponent.toStringAsPrecision(12)}:$cornerKey';
  final cached = _shapeCache.remove(cacheKey);
  if (cached != null) {
    _shapeCache[cacheKey] = cached;
    return FG2UnifiedGeometry(
      input: input,
      segments: cached.segments,
      path: cached.path,
      cubics: cached.cubics,
      lines: cached.lines,
      shoulders: cached.shoulders,
      metrics: cached.metrics,
    );
  }

  final vertical = input.height > input.width;
  final w = vertical ? input.height : input.width;
  final h = vertical ? input.width : input.height;
  final halfW = w / 2.0;
  final halfH = h / 2.0;
  final radius = mode == _FG2Mode.pill || mode == _FG2Mode.circle ? math.max(w, h) : math.max(0.0, rawRadius);

  final sigmaShort = mode == _FG2Mode.pill || mode == _FG2Mode.circle
      ? 1.0
      : radius <= halfH || halfH <= 0.0
          ? 0.0
          : _smoothstep((radius - halfH) / (halfH * 0.4));

  final pillCapWidth = halfH * pillCapAspectRatio;
  final baseExtent = math.min(radius, halfH);
  final desiredLongExtent = mode == _FG2Mode.circle ? halfW : _mix(baseExtent, pillCapWidth, sigmaShort);

  final rawSigmaLong = mode == _FG2Mode.circle
      ? 1.0
      : pillCapWidth > halfH
          ? ((desiredLongExtent - halfW) / (pillCapWidth - halfH)) * sigmaShort
          : sigmaShort;
  final sigmaLong = mode == _FG2Mode.circle ? 1.0 : _smoothstep(rawSigmaLong);

  final a = mode == _FG2Mode.circle ? halfW : math.min(halfW, desiredLongExtent);
  final b = mode == _FG2Mode.circle ? halfH : baseExtent;

  final quarter = a > 0.0 && b > 0.0
      ? _buildQuarterCubics(a, b, sigmaShort, sigmaLong, cacheExponent)
      : const <FG2Cubic>[];

  FG2Point rotate(FG2Point p) => vertical ? (h - p.$2, p.$1) : p;
  FG2Cubic reverseCubic(FG2Cubic c) => (c.$4, c.$3, c.$2, c.$1);
  FG2Point mapCorner(int i, FG2Point p) => switch (i) {
    0 => (w - a + p.$1, p.$2),
    1 => (w - a + p.$1, h - p.$2),
    2 => (a - p.$1, h - p.$2),
    _ => (a - p.$1, p.$2),
  };
  final vertices = <FG2Point>[
    (w, 0.0),
    (w, h),
    (0.0, h),
    (0.0, 0.0),
  ];
  final enabledFlags = <bool>[
    corners.topRight,
    corners.bottomRight,
    corners.bottomLeft,
    corners.topLeft,
  ];

  final segments = <FG2Segment>[];
  final cornerCubicGroups = <List<FG2Cubic>>[[], [], [], []];
  FG2Point? last;
  FG2Point? first;

  for (var i = 0; i < 4; i++) {
    final enabled = enabledFlags[i];
    final List<FG2Cubic> parts;
    if (enabled && quarter.isNotEmpty) {
      final source = i.isOdd ? quarter.reversed.map(reverseCubic).toList(growable: false) : quarter;
      parts = List<FG2Cubic>.generate(
        source.length,
        (j) {
          final c = source[j];
          return (
            rotate(mapCorner(i, c.$1)),
            rotate(mapCorner(i, c.$2)),
            rotate(mapCorner(i, c.$3)),
            rotate(mapCorner(i, c.$4)),
          );
        },
        growable: false,
      );
    } else {
      parts = const [];
    }
    cornerCubicGroups[i] = parts;
    final start = parts.isNotEmpty ? parts.first.$1 : rotate(vertices[i]);
    first ??= start;
    if (last != null && _length(_sub(start, last)) > 1e-8) {
      segments.add(FG2LineSegment(last, start));
    }
    for (final cubic in parts) {
      segments.add(FG2CubicSegment(cubic));
    }
    last = parts.isNotEmpty ? parts.last.$4 : start;
  }
  if (first != null && last != null && _length(_sub(first, last)) > 1e-8) {
    segments.add(FG2LineSegment(last, first));
  }

  final cubics = <FG2Cubic>[
    for (final group in cornerCubicGroups) ...group,
  ];
  const lastIdx = _segmentsPerCorner - 1;
  const midIdx = (_segmentsPerCorner ~/ 2) - 1;

  final hasFixedFourCorners = allCornersEnabled && quarter.length == _segmentsPerCorner;
  final path = hasFixedFourCorners ? _serializeFixedTopology(cornerCubicGroups) : serializeG2Segments(segments);

  final lines = hasFixedFourCorners
      ? <(FG2Point, FG2Point)>[
          (cornerCubicGroups[3][lastIdx].$4, cornerCubicGroups[0][0].$1),
          (cornerCubicGroups[0][lastIdx].$4, cornerCubicGroups[1][0].$1),
          (cornerCubicGroups[1][lastIdx].$4, cornerCubicGroups[2][0].$1),
          (cornerCubicGroups[2][lastIdx].$4, cornerCubicGroups[3][0].$1),
        ]
      : const <(FG2Point, FG2Point)>[];

  final shoulders = hasFixedFourCorners
      ? <FG2Point>[
          cornerCubicGroups[0][midIdx].$4,
          cornerCubicGroups[1][midIdx].$4,
          cornerCubicGroups[2][midIdx].$4,
          cornerCubicGroups[3][midIdx].$4,
        ]
      : const <FG2Point>[];

  final startCurvature = quarter.isNotEmpty
      ? sampleBezierPoints([quarter[0].$1, quarter[0].$2, quarter[0].$3, quarter[0].$4], 0.0).curvature.abs()
      : 0.0;
  final shoulderCurvature1 = quarter.length > midIdx
      ? sampleBezierPoints(
          [quarter[midIdx].$1, quarter[midIdx].$2, quarter[midIdx].$3, quarter[midIdx].$4],
          1.0,
        ).curvature.abs()
      : 0.0;
  final shoulderCurvature2 = quarter.length > midIdx + 1
      ? sampleBezierPoints(
          [quarter[midIdx + 1].$1, quarter[midIdx + 1].$2, quarter[midIdx + 1].$3, quarter[midIdx + 1].$4],
          0.0,
        ).curvature.abs()
      : 0.0;
  final endCurvature = quarter.length > lastIdx
      ? sampleBezierPoints(
          [quarter[lastIdx].$1, quarter[lastIdx].$2, quarter[lastIdx].$3, quarter[lastIdx].$4],
          1.0,
        ).curvature.abs()
      : 0.0;

  final sigmaX = vertical ? sigmaShort : sigmaLong;
  final sigmaY = vertical ? sigmaLong : sigmaShort;

  final regime = sigmaShort >= 0.98 && sigmaLong >= 0.98
      ? 'G2 Circle'
      : sigmaShort >= 0.98
          ? 'G2 Pill'
          : sigmaShort <= 0.02
              ? 'G2 Squircle'
              : 'G2 Morphing';

  final result = FG2UnifiedGeometry(
    input: input,
    segments: List<FG2Segment>.unmodifiable(segments),
    path: path,
    cubics: List<FG2Cubic>.unmodifiable(cubics),
    lines: lines,
    shoulders: shoulders,
    metrics: FG2UnifiedMetrics(
      sigmaX: sigmaX,
      sigmaY: sigmaY,
      extentX: vertical ? b : a,
      extentY: vertical ? a : b,
      startCurvature: startCurvature,
      shoulderCurvature1: shoulderCurvature1,
      shoulderCurvature2: shoulderCurvature2,
      shoulderCurvatureDiff: (shoulderCurvature1 - shoulderCurvature2).abs(),
      endCurvature: endCurvature,
      regime: regime,
    ),
  );

  _shapeCache[cacheKey] = result;
  if (_shapeCache.length > 512) {
    _shapeCache.remove(_shapeCache.keys.first);
  }
  return result;
}

/// Unified Conformal Intrinsic Cesàro (Arc-Length) G2 shape generator.
/// Naturally morphs from a G2 Squircle corner into a Conformal G2 Pill (or G2 Circle when W = H)
/// as `radius` increases past half the short side.
FG2UnifiedGeometry createUnifiedG2Shape(FG2ShapeInput input) =>
    _createUnifiedShapeInternal(input, _FG2Mode.unified);

/// Unified G2 corner shape that transitions naturally to a G2 Pill as radius saturates.
FG2ShapeGeometry createSquircleShape(FG2ShapeInput input) =>
    _createUnifiedShapeInternal(input, _FG2Mode.unified);

/// Conformal G2 Pill profile from the unified intrinsic Cesàro family, independent of radius.
FG2ShapeGeometry createPillShape(FG2ShapeInput input) =>
    _createUnifiedShapeInternal(input, _FG2Mode.pill);

/// Constant-curvature G2 Circle/Ellipse from the unified intrinsic Cesàro family.
FG2ShapeGeometry createCircleShape(FG2ShapeInput input) =>
    _createUnifiedShapeInternal(input, _FG2Mode.circle);

FG2Cubic? _tangentFallback(_FG2Curve curve, double t0, double t1) {
  final start = curve(t0);
  final end = curve(t1);
  final size = _length(_sub(end.point, start.point));
  if (size <= 0.0 || !size.isFinite || start.speed <= 0.0 || end.speed <= 0.0) {
    return null;
  }
  return (
    start.point,
    _add(start.point, _scale(start.tangent, (start.speed * (t1 - t0)) / 3.0)),
    _sub(end.point, _scale(end.tangent, (end.speed * (t1 - t0)) / 3.0)),
    end.point,
  );
}

List<FG2Cubic> _approximate(_FG2Curve curve, double tolerance, [double t0 = 0.0, double t1 = 1.0, int depth = 0]) {
  final result = _fit(curve, t0, t1);
  var valid = result != null;
  if (result != null) {
    const validationSamples = 16;
    final pts = [result.$1, result.$2, result.$3, result.$4];
    for (var i = 1; i <= validationSamples && valid; i++) {
      final t = i / validationSamples;
      final fitted = sampleBezierPoints(pts, t);
      valid = _length(_sub(fitted.point, curve(_mix(t0, t1, t)).point)) <= tolerance && fitted.curvature >= -1e-9;
    }
  }
  if (valid && result != null) {
    return [result];
  }
  if (depth >= 8) {
    final fallback = _tangentFallback(curve, t0, t1);
    if (fallback != null) {
      return [fallback];
    }
    final start = curve(t0).point;
    final end = curve(t1).point;
    return [
      (
        start,
        _add(start, _scale(_sub(end, start), 1.0 / 3.0)),
        _add(start, _scale(_sub(end, start), 2.0 / 3.0)),
        end,
      ),
    ];
  }
  final mid = (t0 + t1) / 2.0;
  return [
    ..._approximate(curve, tolerance, t0, mid, depth + 1),
    ..._approximate(curve, tolerance, mid, t1, depth + 1),
  ];
}

class _CurvatureSingularityException implements Exception {
  const _CurvatureSingularityException();
}

final Map<(String, double, double), FG2ShapeOffsetResult> _offsetCache = {};

/// Makes an inward Euclidean parallel of a closed, clockwise G2 shape.
/// The offset is rejected where `1 - d * kappa` reaches zero (curvature singularity).
FG2ShapeOffsetResult offsetShape(
  FG2ShapeGeometry geometry,
  double inset, [
  double tolerance = 0.025,
]) {
  if (!inset.isFinite || inset < 0.0) {
    return const FG2ShapeOffsetResult(valid: false, geometry: null, reason: 'negative-inset');
  }
  if (inset == 0.0) {
    return FG2ShapeOffsetResult(valid: true, geometry: geometry);
  }

  final cacheKey = (geometry.path, inset, tolerance);
  final cached = _offsetCache[cacheKey];
  if (cached != null) {
    return cached;
  }

  final segments = <FG2Segment>[];
  try {
    for (final segment in geometry.segments) {
      switch (segment) {
        case FG2LineSegment(:final p0, :final p1):
          final delta = _sub(p1, p0);
          final tangent = _scale(delta, 1.0 / _length(delta));
          final normal = (-tangent.$2, tangent.$1);
          segments.add(
            FG2LineSegment(
              _add(p0, _scale(normal, inset)),
              _add(p1, _scale(normal, inset)),
            ),
          );
        case FG2CubicSegment(:final cubic):
          final pts = [cubic.$1, cubic.$2, cubic.$3, cubic.$4];
          FG2Sample curve(double t) {
            final sample = sampleBezierPoints(pts, t);
            final normal = (-sample.tangent.$2, sample.tangent.$1);
            final scaleAlong = 1.0 - inset * sample.curvature;
            if (scaleAlong <= 1e-6) {
              throw const _CurvatureSingularityException();
            }
            return FG2Sample(
              point: _add(sample.point, _scale(normal, inset)),
              tangent: sample.tangent,
              speed: sample.speed * scaleAlong,
              curvature: sample.curvature / scaleAlong,
            );
          }

          for (var i = 0; i <= 64; i++) {
            curve(i / 64.0);
          }
          for (final fitted in _approximate(curve, tolerance)) {
            segments.add(FG2CubicSegment(fitted));
          }
      }
    }
  } on _CurvatureSingularityException {
    const res = FG2ShapeOffsetResult(valid: false, geometry: null, reason: 'curvature-singularity');
    _offsetCache[cacheKey] = res;
    return res;
  } on Object {
    const res = FG2ShapeOffsetResult(valid: false, geometry: null, reason: 'fit-failed');
    _offsetCache[cacheKey] = res;
    return res;
  }

  if (segments.isEmpty) {
    return const FG2ShapeOffsetResult(valid: false, geometry: null, reason: 'fit-failed');
  }
  final offsetGeometry = FG2ShapeGeometry(
    input: geometry.input,
    segments: List<FG2Segment>.unmodifiable(segments),
    path: serializeG2Segments(segments),
  );
  final result = FG2ShapeOffsetResult(valid: true, geometry: offsetGeometry);
  _offsetCache[cacheKey] = result;
  if (_offsetCache.length > 512) {
    _offsetCache.remove(_offsetCache.keys.first);
  }
  return result;
}

/// Converts an offset path from its parent box into a child-local box.
FG2ShapeGeometry translateShape(FG2ShapeGeometry geometry, double x, double y) {
  FG2Point move(FG2Point p) => (p.$1 - x, p.$2 - y);
  final segments = geometry.segments
      .map(
        (segment) => switch (segment) {
          FG2LineSegment(:final p0, :final p1) => FG2LineSegment(move(p0), move(p1)),
          FG2CubicSegment(:final cubic) => FG2CubicSegment((
            move(cubic.$1),
            move(cubic.$2),
            move(cubic.$3),
            move(cubic.$4),
          )),
        },
      )
      .toList(growable: false);
  return FG2ShapeGeometry(
    input: geometry.input,
    segments: segments,
    path: serializeG2Segments(segments),
  );
}

/// Fast, direct Flutter [ui.Path] builder for [Rect] using the G2 geometry engine.
///
/// * [pillMix] in `[0, 1]` interpolates smoothly between Unified G2 Squircle (`0.0`) and
///   explicit Conformal G2 Pill (`1.0`).
/// * Supports per-corner radii in [borderRadius] (including smooth `BorderRadius.lerp` animations).
ui.Path buildG2UiPath(
  Rect rect, {
  BorderRadius borderRadius = BorderRadius.zero,
  double exponent = 3.0,
  double pillMix = 0.0,
}) {
  final width = rect.width;
  final height = rect.height;
  if (width <= 0.0 || height <= 0.0 || !width.isFinite || !height.isFinite) {
    return ui.Path();
  }

  final dx = rect.left;
  final dy = rect.top;
  final pMix = _clamp01(pillMix);
  final exp = exponent > 2.0 ? exponent : 3.0;

  final rTR = math.max(0.0, borderRadius.topRight.x);
  final rBR = math.max(0.0, borderRadius.bottomRight.x);
  final rBL = math.max(0.0, borderRadius.bottomLeft.x);
  final rTL = math.max(0.0, borderRadius.topLeft.x);

  // Fast path for sharp rectangle.
  if (pMix == 0.0 && rTR == 0.0 && rBR == 0.0 && rBL == 0.0 && rTL == 0.0) {
    return ui.Path()..addRect(rect);
  }

  final vertical = height > width;
  final w = vertical ? height : width;
  final h = vertical ? width : height;
  final halfW = w / 2.0;
  final halfH = h / 2.0;
  final pillCapWidth = halfH * pillCapAspectRatio;

  (double a, double b, List<FG2Cubic> quarter) cornerDataForRadius(double rawR) {
    if (rawR <= 0.0 && pMix <= 0.0) {
      return (0.0, 0.0, const []);
    }
    final sigmaShort0 = rawR <= halfH || halfH <= 0.0 ? 0.0 : _smoothstep((rawR - halfH) / (halfH * 0.4));
    final sigmaShort = _mix(sigmaShort0, 1.0, pMix);
    final baseExtent0 = math.min(rawR, halfH);
    final baseExtent = _mix(baseExtent0, halfH, pMix);
    final desiredLongExtent = _mix(baseExtent, pillCapWidth, sigmaShort);
    final rawSigmaLong = pillCapWidth > halfH
        ? ((desiredLongExtent - halfW) / (pillCapWidth - halfH)) * sigmaShort
        : sigmaShort;
    final sigmaLong = _smoothstep(rawSigmaLong);
    final a = math.min(halfW, desiredLongExtent);
    final b = baseExtent;
    if (a <= 0.0 || b <= 0.0) {
      return (0.0, 0.0, const []);
    }
    return (a, b, _buildQuarterCubics(a, b, sigmaShort, sigmaLong, exp));
  }

  // Check if all active corners share the same radius so we compute `quarter` only once.
  final maxR = math.max(math.max(rTR, rBR), math.max(rBL, rTL));
  final uniformActive =
      (rTR == 0.0 || (rTR - maxR).abs() < 1e-9) &&
      (rBR == 0.0 || (rBR - maxR).abs() < 1e-9) &&
      (rBL == 0.0 || (rBL - maxR).abs() < 1e-9) &&
      (rTL == 0.0 || (rTL - maxR).abs() < 1e-9);

  (double a, double b, List<FG2Cubic> quarter)? sharedData;
  if (uniformActive || pMix == 1.0) {
    sharedData = cornerDataForRadius(maxR);
  }

  final cornerRadii = vertical ? <double>[rBR, rBL, rTL, rTR] : <double>[rTR, rBR, rBL, rTL];
  FG2Point rotate(FG2Point p) => vertical ? (h - p.$2, p.$1) : p;
  FG2Cubic reverseCubic(FG2Cubic c) => (c.$4, c.$3, c.$2, c.$1);
  FG2Point mapCorner(int i, double a, double b, FG2Point p) => switch (i) {
    0 => (w - a + p.$1, p.$2),
    1 => (w - a + p.$1, h - p.$2),
    2 => (a - p.$1, h - p.$2),
    _ => (a - p.$1, p.$2),
  };
  final vertices = <FG2Point>[
    (w, 0.0),
    (w, h),
    (0.0, h),
    (0.0, 0.0),
  ];

  final uiPath = ui.Path();
  FG2Point? last;
  FG2Point? first;

  for (var i = 0; i < 4; i++) {
    final r = cornerRadii[i];
    final (a, b, quarter) = (r <= 0.0 && pMix <= 0.0)
        ? (0.0, 0.0, const <FG2Cubic>[])
        : (sharedData ?? cornerDataForRadius(r));

    if (quarter.isNotEmpty) {
      final n = quarter.length;
      for (var k = 0; k < n; k++) {
        final raw = i.isOdd ? reverseCubic(quarter[n - 1 - k]) : quarter[k];
        final p0 = rotate(mapCorner(i, a, b, raw.$1));
        final p1 = rotate(mapCorner(i, a, b, raw.$2));
        final p2 = rotate(mapCorner(i, a, b, raw.$3));
        final p3 = rotate(mapCorner(i, a, b, raw.$4));
        if (k == 0) {
          if (first == null) {
            first = p0;
            uiPath.moveTo(p0.$1 + dx, p0.$2 + dy);
          } else if (last != null && _length(_sub(p0, last)) > 1e-8) {
            uiPath.lineTo(p0.$1 + dx, p0.$2 + dy);
          }
        }
        uiPath.cubicTo(
          p1.$1 + dx,
          p1.$2 + dy,
          p2.$1 + dx,
          p2.$2 + dy,
          p3.$1 + dx,
          p3.$2 + dy,
        );
        last = p3;
      }
    } else {
      final v = rotate(vertices[i]);
      if (first == null) {
        first = v;
        uiPath.moveTo(v.$1 + dx, v.$2 + dy);
      } else if (last != null && _length(_sub(v, last)) > 1e-8) {
        uiPath.lineTo(v.$1 + dx, v.$2 + dy);
      }
      last = v;
    }
  }
  uiPath.close();
  return uiPath;
}
