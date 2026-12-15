import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';
import '../../test_scaffold.dart';

void main() {
  const stops = [
    FMagneticSliderStop(value: 500, label: Text('500m'), semanticsLabel: '500m'),
    FMagneticSliderStop(value: 1000, label: Text('1km'), semanticsLabel: '1km'),
    FMagneticSliderStop(value: 3000, label: Text('3km'), semanticsLabel: '3km'),
  ];

  testWidgets('renders all stops and labels', (tester) async {
    await tester.pumpWidget(
      TestScaffold(
        child: FMagneticSlider<int>(
          stops: stops,
          value: 1000,
          onChange: (_) {},
        ),
      ),
    );

    expect(find.text('500m'), findsOneWidget);
    expect(find.text('1km'), findsOneWidget);
    expect(find.text('3km'), findsOneWidget);
  });

  testWidgets('tapping a stop label updates value and invokes onChange & onChangeEnd', (tester) async {
    var current = 1000;
    int? ended;

    await tester.pumpWidget(
      TestScaffold(
        child: StatefulBuilder(
          builder: (context, setState) => FMagneticSlider<int>(
            stops: stops,
            value: current,
            onChange: (value) => setState(() => current = value),
            onChangeEnd: (value) => ended = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('3km'));
    await tester.pumpAndSettle();

    expect(current, 3000);
    expect(ended, 3000);
  });

  testWidgets('horizontal drag snaps magnetically to nearest stop', (tester) async {
    var current = 500;
    int? ended;

    await tester.pumpWidget(
      TestScaffold(
        child: SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, setState) => FMagneticSlider<int>(
              stops: stops,
              value: current,
              onChange: (value) => setState(() => current = value),
              onChangeEnd: (value) => ended = value,
            ),
          ),
        ),
      ),
    );

    final trackFinder = find.byType(GestureDetector).first;
    final left = tester.getTopLeft(trackFinder);
    final size = tester.getSize(trackFinder);

    await tester.dragFrom(
      Offset(left.dx + 12, left.dy + size.height / 2),
      const Offset(260, 0),
    );
    await tester.pumpAndSettle();

    expect(current, 3000);
    expect(ended, 3000);
  });

  testWidgets('disabled slider ignores taps and drags', (tester) async {
    int? changed;
    int? ended;

    await tester.pumpWidget(
      TestScaffold(
        child: SizedBox(
          width: 300,
          child: FMagneticSlider<int>(
            stops: stops,
            value: 1000,
            enabled: false,
            onChange: (value) => changed = value,
            onChangeEnd: (value) => ended = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('3km'));
    await tester.pumpAndSettle();

    final trackFinder = find.byType(GestureDetector).first;
    final left = tester.getTopLeft(trackFinder);
    final size = tester.getSize(trackFinder);
    await tester.dragFrom(
      Offset(left.dx + 12, left.dy + size.height / 2),
      const Offset(260, 0),
    );
    await tester.pumpAndSettle();

    expect(changed, isNull);
    expect(ended, isNull);
  });
}
