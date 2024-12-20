import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
//import 'package:project/notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:project/Sign in.dart';
import 'package:project/main.dart';
import 'package:project/DatabaseClass.dart';
import 'package:project/event_page_f.dart';
import 'package:project/Gift_page_f.dart';
import 'package:project/GiftdetailsF.dart';
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Test app launch', (tester) async {
    // Initialize NotificationService and Firebase
    //await NotificationService.initialize();
    await Firebase.initializeApp();
    DatabaseClass db =DatabaseClass();
    FirebaseSync fb=FirebaseSync();
    await fb.syncFirebaseToLocal();
    // Run the app
    runApp(MaterialApp(
      home: SignInPage(),
    ));

    // Wait for the app to settle
    await tester.pumpAndSettle();

    // Add a delay for visibility during testing
    await Future.delayed(Duration(seconds: 10));
    final emailField = find.byType(TextField).at(0); // First TextField is for email
    final passwordField = find.byType(TextField).at(1); // Second TextField is for password
    final signInButton = find.byType(ElevatedButton).at(0); // Find the Sign In button by text

    // Enter email and password
    await tester.enterText(emailField, 'besaaa@gmail.com');
    await tester.enterText(passwordField, 'besa1234');

    // Tap the Sign In button
    await tester.tap(signInButton);
    await tester.pumpAndSettle(Duration(seconds: 20));
    // Check if the SignInPage is displayed
    expect(find.byType(MyHomePage), findsOneWidget);
    final matwaButton = find.text("matwa");

    // Ensure the TextButton exists
    expect(matwaButton, findsOneWidget);

    // Tap the TextButton
    await tester.tap(matwaButton);
    await tester.pumpAndSettle();

    // Verify the next screen or expected outcome
    expect(find.byType(EventsPageF), findsOneWidget); // Adjust this if needed
    await tester.pumpAndSettle(Duration(seconds: 5));
    final eventButton = find.text("gagas");
    expect(eventButton, findsOneWidget);

    // Tap the TextButton
    await tester.tap(eventButton);
    await tester.pumpAndSettle();
    expect(find.byType(GiftsPageF), findsOneWidget); // Adjust this if needed
    await tester.pumpAndSettle(Duration(seconds: 5));

    final giftButton = find.text("gagaga");
    expect(giftButton, findsOneWidget);

    // Tap the TextButton
    await tester.tap(giftButton);
    await tester.pumpAndSettle();
    expect(find.byType(GiftdetailsF), findsOneWidget); // Adjust this if needed

    await tester.pumpAndSettle(Duration(seconds: 5));
    final pledgeButton = find.text("Pledge Gift");
    expect(pledgeButton, findsOneWidget);

    // Tap the TextButton
    await tester.tap(pledgeButton);
    await tester.pumpAndSettle();
    await tester.pumpAndSettle(Duration(seconds: 20));



  });
}
