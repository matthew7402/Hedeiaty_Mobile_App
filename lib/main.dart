import 'dart:convert';

import 'package:flutter/material.dart';
import 'Gift_page.dart';
import 'event_page.dart';
import 'event_page_f.dart';
import 'Profile_page.dart';
import 'SignUp.dart';
import 'Sign in.dart';
import 'DatabaseClass.dart';
import 'Friend.dart';

void main() {
  runApp(MaterialApp(
    home: SignInPage(),
    //home: UserFormPage(),
  ));
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key,  required this.friend});

  Friend friend;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final DatabaseClass databaseee = DatabaseClass();
  @override
  void initState() {
    super.initState();
    _getFriends(); // Fetch the friends when the page loads
  }

  List<Friend> items =[];
  Future<void> _getFriends() async {
    List<int> friendsIDs = await widget.friend.getFriendIds(databaseee) as List<int>;
    for (int friendId in friendsIDs) {
      // Create the Friend object for each friendId
      Friend? friend = await Friend.CreateByID(friendId, databaseee);

      // If the Friend object is not null, add it to the list
      if (friend != null) {
        setState(() {
          items.add(friend); // Update the UI after adding the friend
        });
      }
    }
  }
  void _addFriendDialog() {
    String name = '';
    String image = '';
    String eventCount = '';
    String number = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Friend'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(labelText: 'Name'),
                onChanged: (value) {
                  name = value;
                },
              ),
              TextField(
                decoration: InputDecoration(labelText: 'Image URL'),
                onChanged: (value) {
                  image = value;
                },
              ),
              TextField(
                decoration: InputDecoration(labelText: 'Expected Events'),
                onChanged: (value) {
                  eventCount = value;
                },
              ),TextField(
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
                /*if (name.isNotEmpty && image.isNotEmpty && eventCount.isNotEmpty) {
                  int events = int.tryParse(eventCount) ?? 0; // Convert event count to integer
                  setState(() {
                    items.add(Friend(name, image, events));
                  });
                  Navigator.of(context).pop();
                }*/
                if (number.isNotEmpty ){

                  setState(() async {
                    int id1= widget.friend.id;
                    int? id2= await Friend.GetByPhone(number, databaseee) ;
                    Friend.AddFriend(id1,id2, databaseee);
                  });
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    //_getFriends();
    print("Friend ARE::::");
    print(items);
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome, ${widget.friend.name}"),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.black,
        //title: Text("Hedeiatyy home page", style: TextStyle(color: Colors.red)),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              print("Search Icon Pressed");
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventsPage(f: widget.friend,)),
                );              },
              child: Text('Create Your Own Event List'),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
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
                          base64Decode(items[index].encodedImage),
                        ),
                      ),
                      SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => EventsPageF(f: items[index], User: widget.friend,)),
                                );
                               },

                            child: Text(
                              items[index].name,
                              style: TextStyle(fontSize: 25),
                            ),
                          ),
                          SizedBox(height: 5),
                          /*Text(
                            " No. of events ${items[index].expectedEvents.toString()}",
                            style: TextStyle(fontSize: 17, color: Colors.red),
                          ),*/
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFriendDialog,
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfilePage(friend: widget.friend!),
                      ),
                    );
                  },
                  child: Text('Go to Profile Page'),
                ),
              ),
            ],
          ),
        ),
      ),


    );
  }
}
