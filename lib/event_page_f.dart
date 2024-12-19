import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'GiftdetailsF.dart';
import 'Events.dart';
import 'Gift_page_f.dart'; // Import your EventDetailPage
import 'Friend.dart';
import 'EventsController.dart';
import 'Gift_page_f.dart';
class EventsPageF extends StatefulWidget {
  EventsPageF({required this.f,required this.User});
  EventsController Ev=EventsController();
  Friend f;
  Friend User;
  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPageF> {
  List<Events> eventList = [];

  void initState() {
    super.initState();
    _loadEvents();
    //eventList= widget.Ev.loadEvents(widget.f.id) as List<Events>; // Load events from the database
  }

  void _loadEvents() async {
    try {
      // Fetch events from the database using the static function in Events class
      eventList=await widget.Ev.loadEvents(widget.f.id) as List<Events>;
      setState(() {
        eventList = eventList; // Populate the list with fetched events
      });
      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading events: $e');
    }
  }
  String? sortBy;




  @override
  Widget build(BuildContext context) {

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
