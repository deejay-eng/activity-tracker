import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_step_detector/app.dart';

void main() {
  testWidgets('App widget renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: FakeStepDetectorApp()),
    );
    expect(find.byType(FakeStepDetectorApp), findsOneWidget);
  });
}
