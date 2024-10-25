import 'package:flutter/material.dart';
import 'Gift_page.dart'; // Import the Events class
import 'event_page.dart'; // Import the EventsPage

class Friend {
  String name;
  String image;
  int expectedEvents;

  Friend(this.name, this.image, this.expectedEvents);
}

void main() {
  runApp(MaterialApp(
    home: MyHomePage(title: 'Hedeiaty'),
  ));
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Friend> items = [
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 3),
    // Add more friends as needed
  ];

  void _addFriendDialog() {
    String name = '';
    String image = '';
    String eventCount = '';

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
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (name.isNotEmpty && image.isNotEmpty && eventCount.isNotEmpty) {
                  int events = int.tryParse(eventCount) ?? 0; // Convert event count to integer
                  setState(() {
                    items.add(Friend(name, image, events));
                  });
                  Navigator.of(context).pop();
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Hedeiatyy home page", style: TextStyle(color: Colors.red)),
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
                print('Create Your Own Event List');
              },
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
                        backgroundImage: NetworkImage(
                          items[index].image,
                        ),
                      ),
                      SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              print("el esm etdas 3aleh");
                            },
                            child: Text(
                              items[index].name,
                              style: TextStyle(fontSize: 25),
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            " No. of events ${items[index].expectedEvents.toString()}",
                            style: TextStyle(fontSize: 17, color: Colors.red),
                          ),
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
        onPressed: _addFriendDialog, // Call the dialog function
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EventsPage()),
                );
              },
              child: Text('Go to Events Page'),
            ),ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GiftsPage()),
                );
              },
              child: Text('Go to Gifts Page'),
            ),
          ],
        ),
      ),
    );
  }
}
