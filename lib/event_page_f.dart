/*import 'package:flutter/material.dart';
import 'events.dart'; // Import the Events class
import 'Gift_page_f.dart'; // Import your EventDetailPage

class EventsPageF extends StatefulWidget {
  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPageF> {
  List<Events> eventList = [Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),];
  String? sortBy;




  @override
  Widget build(BuildContext context) {
    // Sorting the list based on selected criteria
    if (sortBy != null) {
      eventList.sort((a, b) {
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
        title: Text('Friends Event List'),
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
      body: ListView.builder(
        itemCount: eventList.length,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.all(8.0),
            child: ListTile(
              title: Text(eventList[index].Name),
              subtitle: Text('Status: ${eventList[index].status} - Category: ${eventList[index].Category}'),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => GiftsPageF()
                  ),
                )
                ;
              },
            ),
          );
        },
      ),
    );
  }
}*/
