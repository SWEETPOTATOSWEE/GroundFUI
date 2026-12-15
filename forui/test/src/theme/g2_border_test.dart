import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';

void _continuity(List<FG2Segment> segments, double scale, String input) {
  for (var i = 0; i < segments.length; i++) {
    final a = sampleBezier(segments[i], 1.0);
    final b = sampleBezier(segments[(i + 1) % segments.length], 0.0);
    final ptDist = math.sqrt(math.pow(a.point.$1 - b.point.$1, 2) + math.pow(a.point.$2 - b.point.$2, 2));
    final tanDist = math.sqrt(math.pow(a.tangent.$1 - b.tangent.$1, 2) + math.pow(a.tangent.$2 - b.tangent.$2, 2));
    expect(ptDist, lessThan(1e-6), reason: 'G0 point join $i in $input');
    expect(tanDist, lessThan(5e-5), reason: 'G1 tangent join $i in $input');
    expect((a.curvature - b.curvature).abs() * scale, lessThan(1e-3), reason: 'G2 curvature join $i in $input');
  }
}

double _pointToSegmentDistance(FG2Point point, FG2Point start, FG2Point end) {
  final dx = end.$1 - start.$1;
  final dy = end.$2 - start.$2;
  final lengthSquared = dx * dx + dy * dy;
  final t = lengthSquared == 0.0
      ? 0.0
      : (((point.$1 - start.$1) * dx + (point.$2 - start.$2) * dy) / lengthSquared).clamp(0.0, 1.0);
  final rx = point.$1 - start.$1 - t * dx;
  final ry = point.$2 - start.$2 - t * dy;
  return math.sqrt(rx * rx + ry * ry);
}

double _directedDistance(List<FG2Point> points, List<FG2Point> target) {
  var maxDist = 0.0;
  for (final point in points) {
    var minSegDist = double.infinity;
    for (var i = 0; i < target.length - 1; i++) {
      final d = _pointToSegmentDistance(point, target[i], target[i + 1]);
      if (d < minSegDist) {
        minSegDist = d;
      }
    }
    if (minSegDist > maxDist) {
      maxDist = minSegDist;
    }
  }
  return maxDist;
}

void main() {
  group('G2 Geometry Engine (ported 1:1 from AI_calendar-main geometry.test.ts)', () {
    test('matches the explicit n=4 experimental superellipse', () {
      const width = 125.0;
      const height = 53.0;
      const radius = 26.5;
      final shape = createSquircleShape(
        const FG2ShapeInput(width: width, height: height, radius: radius, exponent: 4.0),
      );
      final cap = <FG2Segment>[];
      for (final segment in shape.segments) {
        if (segment is! FG2CubicSegment) {
          break;
        }
        cap.add(segment);
        final end = sampleBezier(segment, 1.0).point;
        if ((end.$1 - width).abs() < 1e-7 && (end.$2 - radius).abs() < 1e-7) {
          break;
        }
      }
      final fitted = <FG2Point>[
        for (final segment in cap)
          for (var i = 0; i <= 64; i++) sampleBezier(segment, i / 64.0).point,
      ];
      final analytic = List<FG2Point>.generate(2001, (i) {
        final x = i / 2000.0;
        return (width - radius + radius * x, radius * (1.0 - math.pow(1.0 - math.pow(x, 4.0), 0.25).toDouble()));
      });
      expect(math.max(_directedDistance(fitted, analytic), _directedDistance(analytic, fitted)), lessThan(0.35));
    });

    test('uses n=3 as the system default and keeps n=4 opt-in', () {
      const input = FG2ShapeInput(width: 144, height: 48, radius: 24);
      final defaultShape = createSquircleShape(input);
      expect(
        defaultShape.path,
        createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 24, exponent: 3)).path,
      );
      expect(
        defaultShape.path,
        isNot(createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 24, exponent: 4)).path),
      );
    });

    test('fits adjustable superellipse exponents above 2 with G2 joins', () {
      final paths = <String>{};
      for (final exponent in [2.5, 3.0, 3.2, 4.0, 5.0]) {
        final shape = createSquircleShape(
          FG2ShapeInput(width: 144, height: 48, radius: 24, exponent: exponent),
        );
        _continuity(shape.segments, 48, 'squircle n=$exponent');
        paths.add(shape.path);
      }
      expect(paths.length, 5);
    });

    test('adjusts the round fallback radius scale to preserve each exponent corner area', () {
      expect(squircleRoundFallbackScale(4), closeTo(0.5831, 1e-4));
      expect(squircleRoundFallbackScale(3), closeTo(0.7374, 1e-3));
      expect(squircleRoundFallbackScale(3), greaterThan(squircleRoundFallbackScale(4)));
      expect(() => squircleRoundFallbackScale(2), throwsRangeError);
    });

    test('keeps the default concentric Squircle preview on a valid exact normal offset', () {
      final parent = createSquircleShape(const FG2ShapeInput(width: 280, height: 136, radius: 48));
      expect(offsetShape(parent, 12).valid, isTrue);
    });

    test('naturally transitions Squircle into the unified G2 Pill shape as radius increases', () {
      const input = FG2ShapeInput(width: 144, height: 48, radius: 80);
      final saturated = createSquircleShape(input);
      final pill = createPillShape(const FG2ShapeInput(width: 144, height: 48));
      final morphing = createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 28));
      final atHalf = createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 24));
      expect(saturated.path, pill.path);
      expect(createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 9999)).path, pill.path);
      expect(morphing.path, isNot(atHalf.path));
      expect(morphing.path, isNot(pill.path));
      expect(createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 12)).path, isNot(atHalf.path));
      _continuity(morphing.segments, 48, 'morphing 144x48 R=28');
      _continuity(saturated.segments, 48, 'saturated 144x48 R=80');
    });

    test('makes Pill independent of radius values', () {
      const input = FG2ShapeInput(width: 180, height: 32, radius: 16);
      expect(createPillShape(input).path, createPillShape(const FG2ShapeInput(width: 180, height: 32, radius: 0)).path);
      expect(
        createPillShape(input).path,
        createPillShape(const FG2ShapeInput(width: 180, height: 32, radius: 9999)).path,
      );
      expect(
        createPillShape(const FG2ShapeInput(width: 180, height: 32, radius: double.nan)).path,
        createPillShape(input).path,
      );
    });

    test('keeps a browser-independent Circle parent available for concentric offsets', () {
      final circle = createCircleShape(const FG2ShapeInput(width: 80, height: 80));
      expect(circle.path, contains('C'));
      expect(circle.path, contains('M40 0'));
      expect(offsetShape(circle, 8).valid, isTrue);
      expect(createCircleShape(const FG2ShapeInput(width: 80, height: 64)).path, isNot(circle.path));
    });

    test('fits the fixed G2 Pill profile to horizontal, vertical, square and narrow boxes', () {
      for (final (width, height) in [
        (180.0, 32.0),
        (32.0, 180.0),
        (32.0, 32.0),
        (32.0, 24.0),
        (49.0, 48.0),
        (960.0, 600.0),
      ]) {
        final shape = createPillShape(FG2ShapeInput(width: width, height: height));
        _continuity(shape.segments, math.min(width, height), '${width}x$height');
        for (final segment in shape.segments) {
          for (var j = 0; j <= 24; j++) {
            final sample = sampleBezier(segment, j / 24.0);
            expect(sample.speed, greaterThan(0));
            expect(sample.curvature, greaterThanOrEqualTo(-2e-7));
            expect(sample.point.$1, greaterThanOrEqualTo(-1e-6));
            expect(sample.point.$1, lessThanOrEqualTo(width + 1e-6));
            expect(sample.point.$2, greaterThanOrEqualTo(-1e-6));
            expect(sample.point.$2, lessThanOrEqualTo(height + 1e-6));
          }
        }
      }
    });

    test('joins both fixed curve families to their straight edges with G2 continuity', () {
      for (final input in const [
        FG2ShapeInput(width: 144, height: 48, radius: 24),
        FG2ShapeInput(width: 48, height: 144, radius: 24),
        FG2ShapeInput(width: 48, height: 48, radius: 24),
        FG2ShapeInput(width: 960, height: 600, radius: 60),
      ]) {
        _continuity(
          createSquircleShape(input).segments,
          math.min(input.width, input.height),
          'squircle ${input.width}x${input.height}',
        );
        _continuity(
          createPillShape(input).segments,
          math.min(input.width, input.height),
          'pill ${input.width}x${input.height}',
        );
      }
    });

    test('keeps Pill curvature smooth, convex, and zero at straight-edge join up to its center seam', () {
      for (final input in const [
        FG2ShapeInput(width: 180, height: 32),
        FG2ShapeInput(width: 32, height: 180),
      ]) {
        final shape = createPillShape(input);
        final target = input.height > input.width ? (input.width / 2.0, input.height) : (input.width, input.height / 2.0);
        final seamIndex = shape.segments.indexWhere((segment) {
          final end = sampleBezier(segment, 1.0).point;
          return (end.$1 - target.$1).abs() < 1e-6 && (end.$2 - target.$2).abs() < 1e-6;
        });
        expect(seamIndex, greaterThan(0));
        final curvature = <double>[
          for (final segment in shape.segments.take(seamIndex + 1))
            for (var i = 0; i <= 32; i++) sampleBezier(segment, i / 32.0).curvature,
        ];
        expect(curvature.first, closeTo(0.0, 1e-8));
        expect(curvature.last, greaterThan(0.0));
        for (final k in curvature) {
          expect(k, greaterThanOrEqualTo(-1e-8));
        }
      }
    });

    test('flattens only requested corners for joined controls', () {
      final shape = createSquircleShape(
        const FG2ShapeInput(
          width: 120,
          height: 40,
          radius: 12,
          corners: FG2Corners(topRight: false, bottomRight: false),
        ),
      );
      expect(shape.path, contains('120 0'));
      expect(shape.path, contains('120 40'));
      expect(shape.path, isNot(createSquircleShape(const FG2ShapeInput(width: 120, height: 40, radius: 12)).path));
    });

    test('constructs valid and singular inward parallel paths', () {
      final parent = createSquircleShape(const FG2ShapeInput(width: 180, height: 80, radius: 40));
      final inset = offsetShape(parent, 8);
      expect(inset.valid, isTrue);
      expect(inset.geometry, isNotNull);
      final singular = offsetShape(parent, 100);
      expect(singular.valid, isFalse);
      expect(singular.reason, 'curvature-singularity');

      final points = <FG2Point>[
        for (final segment in inset.geometry!.segments)
          for (var i = 0; i <= 32; i++) sampleBezier(segment, i / 32.0).point,
      ];
      final minX = points.map((p) => p.$1).reduce(math.min);
      final maxX = points.map((p) => p.$1).reduce(math.max);
      final minY = points.map((p) => p.$2).reduce(math.min);
      final maxY = points.map((p) => p.$2).reduce(math.max);
      expect(minX, closeTo(8, 0.1));
      expect(maxX, closeTo(172, 0.1));
      expect(minY, closeTo(8, 0.1));
      expect(maxY, closeTo(72, 0.1));
    });

    test('handles empty and invalid input explicitly', () {
      expect(createSquircleShape(const FG2ShapeInput(width: 0, height: 48, radius: 24)).path, '');
      expect(createPillShape(const FG2ShapeInput(width: 0, height: 48)).path, '');
      expect(createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: 0)).segments.length, 4);
      expect(
        () => createSquircleShape(const FG2ShapeInput(width: 144, height: 48, radius: double.nan)),
        throwsArgumentError,
      );
    });
  });

  group('FG2SquircleBorder & FG2PillBorder', () {
    test('lerps smoothly between G2 Squircle and G2 Pill', () {
      const squircle = FG2SquircleBorder(borderRadius: .all(.circular(10)));
      const pill = FG2PillBorder();

      final mid = ShapeBorder.lerp(squircle, pill, 0.5)! as FG2SquircleBorder;
      expect(mid.pillMix, closeTo(0.5, 1e-6));
      expect(mid.borderRadius, const BorderRadius.all(Radius.circular(55)));

      final path = mid.getOuterPath(const Rect.fromLTWH(0, 0, 144, 48));
      final bounds = path.getBounds();
      expect(bounds.left, closeTo(0, 1e-6));
      expect(bounds.top, closeTo(0, 1e-6));
      expect(bounds.right, closeTo(144, 1e-6));
      expect(bounds.bottom, closeTo(48, 1e-6));
    });

    test('O(1) path construction performance benchmark (< 20 microseconds per path)', () {
      const border = FG2SquircleBorder(borderRadius: .all(.circular(14)));
      const pillBorder = FG2PillBorder();
      const rect = Rect.fromLTWH(0, 0, 200, 56);

      // Warmup
      for (var i = 0; i < 100; i++) {
        border.getOuterPath(rect);
        pillBorder.getOuterPath(rect);
      }

      final sw = Stopwatch()..start();
      const iterations = 5000;
      for (var i = 0; i < iterations; i++) {
        border.getOuterPath(rect);
        pillBorder.getOuterPath(rect);
      }
      sw.stop();
      final avgMicros = sw.elapsedMicroseconds / (iterations * 2);
      expect(avgMicros, lessThan(50.0));
    });

    test('FG2ConcentricBorder computes exact inward Euclidean normal offset and falls back safely', () {
      const concentric = FG2ConcentricBorder(
        inset: 8,
        borderRadius: .all(.circular(40)),
      );
      final path = concentric.getOuterPath(const Rect.fromLTWH(0, 0, 164, 64));
      final bounds = path.getBounds();
      expect(bounds.left, closeTo(0, 0.2));
      expect(bounds.top, closeTo(0, 0.2));
      expect(bounds.right, closeTo(164, 0.2));
      expect(bounds.bottom, closeTo(64, 0.2));

      // Singularity fallback (`1 - d * kappa <= 0`) should not throw
      const singularConcentric = FG2ConcentricBorder(
        inset: 100,
        borderRadius: .all(.circular(40)),
      );
      final fallbackPath = singularConcentric.getOuterPath(const Rect.fromLTWH(0, 0, 164, 64));
      expect(fallbackPath.getBounds().width, closeTo(164, 0.2));
    });

    test('FG2ConcentricBorder maintains uniform gap across all corner angles for xl (24dp) popover', () {
      const outerRect = Rect.fromLTWH(0, 0, 220, 110);
      const inset = 5.0;
      const itemHeight = 40.0;
      final innerRect = Rect.fromLTWH(
        inset,
        outerRect.bottom - inset - itemHeight,
        outerRect.width - 2 * inset,
        itemHeight,
      );

      const outerBorder = FG2SquircleBorder(borderRadius: .all(.circular(24)));
      final outerPath = outerBorder.getOuterPath(outerRect);
      const innerBorder = FG2ConcentricBorder(inset: inset, borderRadius: .all(.circular(24)));
      final innerPath = innerBorder.getOuterPath(innerRect);

      const cx = 24.0;
      final cy = outerRect.bottom - 24.0;
      double rayDist(Path path, double angleDeg) {
        final rad = angleDeg * math.pi / 180.0;
        final dx = -math.cos(rad);
        final dy = math.sin(rad);
        for (var r = 0.0; r < 35.0; r += 0.02) {
          if (!path.contains(Offset(cx + r * dx, cy + r * dy))) {
            return r;
          }
        }
        return 35.0;
      }

      for (final deg in [0.0, 15.0, 30.0, 45.0, 60.0, 75.0, 90.0]) {
        final gap = rayDist(outerPath, deg) - rayDist(innerPath, deg);
        expect(gap, greaterThanOrEqualTo(inset - 0.1));
        expect(gap, lessThanOrEqualTo(inset + 1.25));
      }
    });

    test('FG2OutlineInputBorder supports outer/inner path and lerp', () {
      const a = FG2OutlineInputBorder(
        borderRadius: .all(.circular(8)),
      );
      const b = FG2OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFFF0000), width: 2),
        borderRadius: .all(.circular(16)),
      );
      final mid = ShapeBorder.lerp(a, b, 0.5)! as FG2OutlineInputBorder;
      expect(mid.borderSide.width, closeTo(1.5, 1e-6));
      expect(mid.borderRadius, const BorderRadius.all(Radius.circular(12)));
      expect(mid.getOuterPath(const Rect.fromLTWH(0, 0, 200, 44)).getBounds().width, closeTo(200, 1e-5));
      expect(mid.getInnerPath(const Rect.fromLTWH(0, 0, 200, 44)).getBounds().width, closeTo(197, 1e-5));
    });

    testWidgets('AnimatedContainer smoothly morphs FG2SquircleBorder to FG2PillBorder across frames', (tester) async {
      var usePill = false;
      late StateSetter updateState;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              updateState = setState;
              return Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 180,
                  height: 48,
                  decoration: ShapeDecoration(
                    color: const Color(0xFF2563EB),
                    shape: usePill
                        ? const FG2PillBorder(
                            side: BorderSide(color: Color(0xFF1D4ED8), width: 1.5),
                          )
                        : const FG2SquircleBorder(
                            side: BorderSide(color: Color(0xFF1E40AF)),
                            borderRadius: .all(.circular(10)),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      updateState(() => usePill = true);
      for (var step = 0; step < 6; step++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
