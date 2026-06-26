import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fake_step_detector/app.dart';
import 'package:fake_step_detector/core/providers/providers.dart';

void main() {
  testWidgets('App widget renders', (WidgetTester tester) async {
    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});
    final sharedPreferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        ],
        child: const FakeStepDetectorApp(),
      ),
    );
    expect(find.byType(FakeStepDetectorApp), findsOneWidget);
  });
}
