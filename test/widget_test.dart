import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:busdriver/app.dart';

void main() {
  testWidgets('shows onboarding screen on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(
      find.text(
        '\u0625\u062f\u0627\u0631\u0629 \u0627\u0644\u0648\u0631\u062f\u064a\u0627\u062a',
      ),
      findsOneWidget,
    );
    expect(find.text('\u0627\u0644\u062a\u0627\u0644\u064a'), findsOneWidget);
  });
}
