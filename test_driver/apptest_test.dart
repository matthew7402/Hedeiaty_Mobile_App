import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:project/main.dart' as app; // Import the main.dart file

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Test app launch', (tester) async {
    // Launch the app by pumping MyApp widget
  app.main();
  await tester.pumpAndSettle();
    // Example test: Check if the SignInPage is displayed
    //expect(find.byType(SignInPage), findsOneWidget);
  });
}
