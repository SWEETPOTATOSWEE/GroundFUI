import 'package:flutter/widgets.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:forui/forui.dart';
import '../../test_scaffold.dart';

void main() {
  testWidgets('onChange called with tapped item index', (tester) async {
    int? selectedIndex;
    await tester.pumpWidget(
      TestScaffold(
        child: FFloatingBottomNavigationBar(
          index: 0,
          onChange: (i) => selectedIndex = i,
          children: const [
            FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.house), label: Text('Home')),
            FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.clock), label: Text('Activity')),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();

    expect(selectedIndex, 1);
  });

  testWidgets('onVariantChange & onHoverChange callback called', (tester) async {
    Set<FTappableVariant>? previous;
    Set<FTappableVariant>? current;
    bool? hovered;
    await tester.pumpWidget(
      TestScaffold(
        child: FFloatingBottomNavigationBar(
          children: [
            FFloatingBottomNavigationBarItem(
              icon: const Icon(FLucideIcons.house),
              label: const Text('Home'),
              onVariantChange: (p, c) {
                previous = p;
                current = c;
              },
              onHoverChange: (v) => hovered = v,
            ),
          ],
        ),
      ),
    );

    final gesture = await tester.createPointerGesture();
    await tester.pump();

    await gesture.moveTo(tester.getCenter(find.text('Home')));
    await tester.pumpAndSettle();

    expect(previous, isNot(contains(FTappableVariant.hovered)));
    expect(current, contains(FTappableVariant.hovered));
    expect(hovered, true);

    await gesture.moveTo(.zero);
    await tester.pumpAndSettle();

    expect(previous, contains(FTappableVariant.hovered));
    expect(current, isNot(contains(FTappableVariant.hovered)));
    expect(hovered, false);
  });

  testWidgets('FScaffold floats pill centered over full-height content', (tester) async {
    const bodyKey = Key('body');
    const navKey = Key('nav');

    await tester.pumpWidget(
      TestScaffold.app(
        child: const FScaffold(
          childPad: false,
          footer: FFloatingBottomNavigationBar(
            key: navKey,
            index: 0,
            children: [
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.house), label: Text('Feed')),
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.clock), label: Text('Activity')),
            ],
          ),
          child: SizedBox.expand(key: bodyKey),
        ),
      ),
    );

    final scaffoldRect = tester.getRect(find.byType(FScaffold));
    final bodySize = tester.getSize(find.byKey(bodyKey));
    final navRect = tester.getRect(find.byKey(navKey));

    expect(bodySize, scaffoldRect.size);
    expect(navRect.width, lessThan(scaffoldRect.width));
    expect(navRect.center.dx, closeTo(scaffoldRect.center.dx, 0.5));
    expect(navRect.bottom, closeTo(scaffoldRect.bottom, 0.5));
  });

  testWidgets('inherit style uses subtle secondary surface contrast when selected', (tester) async {
    final theme = FTheme.neutral.light.touch;
    final itemStyle = theme.floatingBottomNavigationBarStyle.itemStyle;

    final selectedDecoration = itemStyle.decoration.resolve({FTappableVariant.selected}) as ShapeDecoration;
    final selectedIcon = itemStyle.iconStyle.resolve({FTappableVariant.selected});

    expect(selectedDecoration.color, theme.colors.secondary);
    expect(selectedIcon.color, theme.colors.secondaryForeground);
  });

  group('accessibility', () {
    testWidgets('labelled item announces its label, position and selected state', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: const FFloatingBottomNavigationBar(
            index: 1,
            children: [
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.house), label: Text('Home')),
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.clock), label: Text('Activity')),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Home')),
        isSemantics(label: 'Home\nTab 1 of 2', isButton: true, isSelected: false),
      );
      expect(
        tester.getSemantics(find.text('Activity')),
        isSemantics(label: 'Activity\nTab 2 of 2', isButton: true, isSelected: true),
      );
    });

    testWidgets('icon-only item is announced via its semanticsLabel', (tester) async {
      await tester.pumpWidget(
        TestScaffold.app(
          child: const FFloatingBottomNavigationBar(
            children: [
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.house), semanticsLabel: 'Home'),
              FFloatingBottomNavigationBarItem(icon: Icon(FLucideIcons.clock), semanticsLabel: 'Activity'),
            ],
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('Home'))),
        isSemantics(label: 'Home\nTab 1 of 2', isButton: true),
      );
    });
  });
}
