import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:project/FriendController.dart';
import 'Gift_page.dart';
import 'NotificationService.dart';
import 'event_page.dart';
import 'event_page_f.dart';
import 'Profile_page.dart';
import 'SignUp.dart';
import 'Sign in.dart';
import 'DatabaseClass.dart';
import 'Friend.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize(); // Initialize notifications
  await Firebase.initializeApp();
  FirebaseSync firebaseSync = FirebaseSync();
  //print("testing haibd2");
  await firebaseSync.syncFirebaseToLocal();
  await firebaseSync.initializeFirebaseListeners();
  runApp(MaterialApp(
    home: SignInPage(),
    //home: UserFormPage(),
  ));
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key, required this.friend});
  Friend friend;
  FriendsController fc = FriendsController();

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DatabaseClass databaseee = DatabaseClass();

  @override
  void initState() {
    super.initState();
    _getFriends(); // Fetch the friends when the page loads
    _searchController.addListener(_filterFriends);
  }

  void _filterFriends() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      filteredItems = items
          .where((friend) => friend.name.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterFriends);
    _searchController.dispose();
    super.dispose();
  }

  // Function to display the contacts and pick one
  List<Friend> items = [];
  List<Friend> filteredItems = [];
  TextEditingController _searchController = TextEditingController();

  Future<void> _getFriends() async {
    items = await widget.fc.getFriends(widget.friend) as List<Friend>;
    filteredItems = List.from(items);
    setState(() {
      //Update the UI
    });
  }

  void _addFriendDialog() {
    String number = '';

    showDialog(
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: AlertDialog(
            title: Text('Add New Friend'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(labelText: 'Phone Number'),
                  onChanged: (value) {
                    number = value;
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  if (number.isNotEmpty) {
                    if (!number.startsWith('01')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Number must start with 01.')),
                      );
                      return; // Stop further processing
                    }
                    bool alreadyFriend = items.any((friend) => friend.phone == number);
                    if (widget.friend.phone == number) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Cannot add yourself.')),
                      );
                    } else if (alreadyFriend) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('This person is already your friend.')),
                      );
                    } else if(await widget.fc.CheckFriends(widget.friend.phone, number)){
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Friendship Added Successfully')),
                      );
                      await widget.fc.addFriendship(widget.friend.id, number);
                      _getFriends();
                      Navigator.of(context).pop();
                    }
                    else{
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('User Does not exist')),
                      );
                    }
                  }
                },
                child: Text('Add'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${widget.friend.name}"),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blueGrey,
      ),
      body: SingleChildScrollView(  // Wrap with SingleChildScrollView
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) {
                        return EventsPage(f: widget.friend);  // The page you want to navigate to
                      },
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        // Define the slide transition (page sliding from the right)
                        const begin = Offset(1.0, 0.0); // Slide from right
                        const end = Offset.zero;
                        const curve = Curves.easeInOut;

                        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                        var offsetAnimation = animation.drive(tween);

                        return SlideTransition(position: offsetAnimation, child: child);  // Use SlideTransition
                      },
                    ),
                  );

                },
                child: Text('Create Your Own Event List'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search Friends',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Container(
              height: MediaQuery.of(context).size.height * 0.5,  // Limit the size of the ListView
              child: ListView.builder(
                itemCount: filteredItems.length,
                itemBuilder: (context, index) {
                  return FutureBuilder<int>(
                    future: widget.fc.getnumber(filteredItems[index]),
                    builder: (context, snapshot) {
                      int upcomingEventsCount = snapshot.data ?? 0;

                      return Container(
                        margin: EdgeInsets.all(8.0),
                        padding: EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(8.0),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.5),
                              blurRadius: 5.0,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 50.0,
                              backgroundImage: MemoryImage(
                                base64Decode(filteredItems[index].encodedImage),
                              ),
                            ),
                            SizedBox(width: 20),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    /*Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EventsPageF(
                                          f: filteredItems[index],
                                          User: widget.friend,
                                        ),
                                      ),
                                    );*/
                                    Navigator.push(
                                      context,
                                      PageRouteBuilder(
                                        pageBuilder: (context, animation, secondaryAnimation) {
                                          return EventsPageF(f: filteredItems[index], User: widget.friend,);  // The page you want to navigate to
                                        },
                                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                          // Define the slide transition (page sliding from the right)
                                          const begin = Offset(1.0, 0.0); // Slide from right
                                          const end = Offset.zero;
                                          const curve = Curves.easeInOut;

                                          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                                          var offsetAnimation = animation.drive(tween);

                                          return SlideTransition(position: offsetAnimation, child: child);  // Use SlideTransition
                                        },
                                      ),
                                    );
                                  },
                                  child: Text(
                                    filteredItems[index].name,
                                    style: TextStyle(fontSize: 25),
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  "Upcoming Events: ${snapshot.connectionState == ConnectionState.waiting ? 'Loading...' : upcomingEventsCount}",
                                  style: TextStyle(fontSize: 17, color: Colors.red),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:  _addFriendDialog,
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Flexible(
                child: ElevatedButton(
                  onPressed: () {
                    /*NotificationService.showNotification(
                      id: 0,
                      title: "Test Notification",
                      body: "This is a test notification",
                    );*/
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return ProfilePage(friend: widget.friend);  // The page you want to navigate to
                        },
                        transitionsBuilder: (context, animation, secondaryAnimation, child) {
                          // Define the slide transition
                          const begin = Offset(1.0, 0.0); // Slide from right
                          const end = Offset.zero;
                          const curve = Curves.easeInOut;

                          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                          var offsetAnimation = animation.drive(tween);

                          return SlideTransition(position: offsetAnimation, child: child);  // Use SlideTransition
                        },
                      ),
                    );

                  },
                  child: Text('Go to Profile Page'),
                ),
              ),
              SizedBox(width: 8), // Add some spacing
              Flexible(
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await FirebaseAuth.instance.signOut(); // Sign out from Firebase
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => SignInPage()),
                            (route) => false, // Remove all routes
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error signing out: $e')),
                      );
                    }
                  },
                  child: Text('Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
