import 'package:flutter_test/flutter_test.dart';
import 'package:ui_showcase/main.dart';

void main() {
  testWidgets('Forui Showcase smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ForuiShowcaseApp());
    expect(find.text('Forui Showcase'), findsOneWidget);
  });
}
