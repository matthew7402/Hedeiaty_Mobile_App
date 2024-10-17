import 'package:flutter/material.dart';

class Friend {
  String Name;
  String image;
  int Expected_events;

  Friend(this.Name, this.image, this.Expected_events);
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
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 3),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 3),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 5),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 5),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 5),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 5),
    Friend("7amada", "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*", 5)
  ];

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
      body: Column( // Use Column to stack widgets vertically
        children: [
          // Text Button positioned at the top
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Action when the button is pressed
                print('Create Your Own Event List');
              },
              child: Text('Create Your Own Event List'),
            ),
          ),
          // Expanded to fill remaining space with ListView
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
                        radius: 50.0, // Adjust the radius as needed
                        backgroundImage: NetworkImage(
                          items[index].image, // Replace with your image URL
                        ),
                      ),
                      SizedBox(width: 20), // Adjust the width as needed for spacing
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start, // Align text to the start
                        mainAxisAlignment: MainAxisAlignment.center, // Center vertically in the row
                        children: [
                          TextButton(
                            onPressed: () { print("el esm etdas 3aleh"); },
                            child: Text(items[index].Name,
                              style: TextStyle(fontSize: 25),)

                          ),
                          SizedBox(height: 5), // Add some space between name and event number
                          Text(
                            " No. of events ${items[index].Expected_events.toString()}",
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
    );
  }
}
