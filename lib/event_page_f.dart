import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'events.dart'; // Import the Events class
import 'Gift_page_f.dart'; // Import your EventDetailPage
import 'Friend.dart';
class EventsPageF extends StatefulWidget {
  EventsPageF({required this.f});

  Friend f;
  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPageF> {
  List<Events> eventList = [];

  void initState() {
    super.initState();
    _loadEvents(); // Load events from the database
  }

  void _loadEvents() async {
    try {
      // Fetch events from the database using the static function in Events class
      eventList = await Events.getEvents(widget.f.id);
      setState(() {
        eventList = eventList; // Populate the list with fetched events
      });
      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading events: $e');
    }
  }
  /*List<Events> eventList = [Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),];*/
  String? sortBy;




  @override
  Widget build(BuildContext context) {
    // Sorting the list based on selected criteria
   /* if (sortBy != null) {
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
    }*/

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
            return ListTile(
              title: TextButton(onPressed: () {

              }, child: Text(eventList[index].Name),),
              subtitle: Text('${eventList[index].location} - ${DateFormat('yyyy-MM-dd HH:mm').format(eventList[index].date)} - ${eventList[index].description}'),

            );
          },
        )
    );
  }
}
