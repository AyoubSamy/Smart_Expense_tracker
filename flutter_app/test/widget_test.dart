import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_expense_tracker/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: SmartExpenseApp(),
      ),
    );

    // Verify that the app is created and pumped without crashing
    expect(find.byType(SmartExpenseApp), findsOneWidget);
  });
}
