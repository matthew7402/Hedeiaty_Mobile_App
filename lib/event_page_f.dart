import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'GiftdetailsF.dart';
import 'Events.dart';
import 'Gift_page_f.dart'; // Import your EventDetailPage
import 'Friend.dart';
import 'Gift_page_f.dart';
class EventsPageF extends StatefulWidget {
  EventsPageF({required this.f,required this.User});

  Friend f;
  Friend User;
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
              title: TextButton(onPressed: () {Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => GiftsPageF(e: eventList[index], User: widget.User,)),
              );; },
                   child: Text(eventList[index].Name),),
              subtitle: Text('${DateTime.now().isAfter(eventList[index].date) ? "Past" : "Upcoming"} - ''${eventList[index].location} - ${DateFormat('yyyy-MM-dd HH:mm').format(eventList[index].date)} - ${eventList[index].description}'),

            );
          },
        )
    );
  }
}
