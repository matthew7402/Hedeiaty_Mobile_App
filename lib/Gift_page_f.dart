import 'package:flutter/material.dart';
import 'Gifts.dart'; // Import the Gifts class

class GiftsPageF extends StatefulWidget {
  @override
  _GiftsPageState createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPageF> {
  List<Gifts> GiftList = [
    Gifts("Playstaion", "upcoming", "electronics", true),
    Gifts("Playstaion", "upcoming", "electronics", true),
    Gifts("Playstaion", "upcoming", "electronics", false),
    Gifts("Playstaion", "upcoming", "electronics", false),
  ];

  // Sorting criteria
  String? sortBy;

  @override
  Widget build(BuildContext context) {
    if (sortBy != null) {
      GiftList.sort((a, b) {
        switch (sortBy) {
          case 'name':
            return a.Name.compareTo(b.Name);
          case 'category':
            return a.Category.compareTo(b.Category);
          case 'status':
            return a.status.compareTo(b.status);
          default:
            return 0;
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Friends Event Gift List'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                sortBy = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'name', child: Text('Sort by Name')),
              PopupMenuItem(value: 'category', child: Text('Sort by Category')),
              PopupMenuItem(value: 'status', child: Text('Sort by Status')),
            ],
          ),
        ],
      ),
      body: Column( // Use a Column to stack the container and ListView
        children: [
          Container(
            padding: EdgeInsets.all(16.0),
            width: 300,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
              color: Colors.blueAccent,),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Event Details',
                  style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8.0),
                Row(
                  children: [
                    Text(
                      'Name: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Surprise Party',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),Row(
                  children: [
                    Text(
                      'Category: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Birthday',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),Row(
                  children: [
                    Text(
                      'Status: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Upcoming',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),

              ],
            ),
          ),
          Divider(), // Divider below the event details
          Expanded( // Expanded to make the ListView take up the remaining space
            child: ListView.builder(
              itemCount: GiftList.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(GiftList[index].Name),
                    subtitle: Text(
                      'Status: ${GiftList[index].status} - Category: ${GiftList[index].Category}\nPledged: ${GiftList[index].Pledged ? "Pledged" : "Not Pledged"}',
                      style: TextStyle(
                        color: GiftList[index].Pledged ? Colors.red : Colors.black, // Change color based on pledged status
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.check_circle),
                          onPressed: () {
                          },
                        ),
                      ],
                    ),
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
