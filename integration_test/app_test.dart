import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('App starts and loads login screen', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify we are at login (checking for "LUMO CORE" text)
      expect(find.text('LUMO CORE'), findsOneWidget);
      expect(find.text('INITIALIZE_LINK'), findsOneWidget);

      // We can add more interactions here later once we have real auth or stable mocks
    });
  });
}
