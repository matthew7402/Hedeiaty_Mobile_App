import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'NotificationService.dart';
import 'DatabaseClass.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:firebase_database/firebase_database.dart';

class GiftsListenerService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(), // Use the default Firebase app
    databaseURL: "https://project-192ab-default-rtdb.europe-west1.firebasedatabase.app",
  ).ref();
  Map<String, int> previousGiftStatuses = {};

  Future<void> startListeningForGifts() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception("User is not signed in.");
    }
    print("User ID: ${currentUser.uid.hashCode}");

    // Fetch the events for the current user
    final userId = currentUser.uid.hashCode;

    // Path to your user's events in the Realtime Database
    final eventsRef = await _database.child('Events');
    DatabaseEvent eventsEvent = await eventsRef
        .orderByChild('userID')
        .equalTo(userId)
        .once();

    final eventsSnapshot = eventsEvent.snapshot;

    if (eventsSnapshot.value == null) {
      print("No events found for this user.");
      return;
    }

    // Cast the events data properly
    final eventIds = (eventsSnapshot.value as Map<dynamic, dynamic>).keys.toList();
    print("User events found: $eventIds");

    // Listen for gifts related to the user's events
    final giftsRef = _database.child('Gifts');

// Listen for changes to existing gifts
    for (String eventIDD in eventIds) {
      int eventID = int.tryParse(eventIDD) ?? 0;
      print("habda2 a3'aiar le ");
      print(eventID);
      giftsRef
          .orderByChild('eventID')  // Filter gifts by eventID
          .equalTo(eventID)         // Check if gift's eventID matches one from the list
          .onChildChanged
          .listen((event) {
            print("feeh ta3'ieeeeeer");
        final giftData = event.snapshot.value as Map<dynamic, dynamic>;

        // Check if the 'status' field has changed to 1 (gift pledged)
            if (giftData.containsKey('status')) {
              print("feeh ta3'ieer kois");
              final giftID = event.snapshot.key;

              final newStatus = giftData['status'] as int;

              // Get previous status from memory
              final previousStatus = previousGiftStatuses[giftID] ?? 0;  // Default to -1 if not available

              // Compare the current and previous statuses
              if (newStatus != previousStatus) {
                print("feeh ta3'ieer kois awyyy");
                final giftName = giftData['name'] ?? 'A gift';
                if(newStatus==1)
                // Trigger notification when the status of a gift is updated
                NotificationService.showNotification(
                  id: event.snapshot.key.hashCode,
                  title: "Gift Status Updated",
                  body: "$giftName has been pledged for your event!",
                );
                else
                  NotificationService.showNotification(
                  id: event.snapshot.key.hashCode,
                  title: "Gift Status Updated",
                  body: "$giftName has been unpledged for your event!",
                );

                // Update the stored previous status
                previousGiftStatuses[giftID!] = newStatus;
        }
      }
    });

  }
}
}
