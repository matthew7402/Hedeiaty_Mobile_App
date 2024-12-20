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
  String _sortBy = 'Status';
  void initState() {
    super.initState();
    _loadEvents();
    //eventList= widget.Ev.loadEvents(widget.f.id) as List<Events>; // Load events from the database
  }
  void _sortEvents() {
    if (_sortBy == 'Status') {
      eventList.sort((a, b) => a.date.compareTo(b.date)); // Sort by date (status: upcoming/past)
    } else if (_sortBy == 'Name') {
      eventList.sort((a, b) => a.Name.compareTo(b.Name)); // Sort by event name
    } else if (_sortBy == 'Category') {
      eventList.sort((a, b) => a.location.compareTo(b.location)); // Sort by location or category
    }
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
          title: Text('Events'),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                setState(() {
                  _sortBy = value; // Update the sort criteria
                  _sortEvents(); // Sort events based on the selected criteria
                });
              },
              itemBuilder: (BuildContext context) {
                return {'Status', 'Name', 'Category'}
                    .map((sortOption) => PopupMenuItem<String>(
                  value: sortOption,
                  child: Text(sortOption),
                ))
                    .toList();
              },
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
