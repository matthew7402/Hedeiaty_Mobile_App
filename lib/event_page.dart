import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the intl package
import 'package:project/Gift_page.dart';
import 'package:project/Gifts.dart';
import 'dart:convert';
import 'Events.dart';
import 'Friend.dart';
import 'DatabaseClass.dart';
class EventsPage extends StatefulWidget {
  EventsPage({required this.f});
  @override
  Friend f;

  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<Events> eventList = [];
  @override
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
  /*@override
  void initState() {
    super.initState();
    eventList = [
      Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id),
      Events(2, "Conference", DateTime(2024, 12, 10), "Los Angeles", "Tech conference with keynote speakers", widget.f.id),
      Events(3, "Wedding", DateTime(2024, 12, 20), "Chicago", "A beautiful wedding ceremony", widget.f.id),
      Events(4, "Concert", DateTime(2024, 11, 30), "Las Vegas", "Live concert featuring top artists", widget.f.id),
    ]
  }*/

  void _addEvent(String name, DateTime date, String location, String description, int userID) {
    setState(() {
      Events.AddEvent(name, date.toString(), location, description, userID);
    });
    _loadEvents();
  }

  void _editEvent(int index, String name, DateTime date, String location, String description, int userID) {
      eventList[index].Name=name;
      eventList[index].date=date;
      eventList[index].location=location;
      eventList[index].description=description;
      eventList[index].updateEvent();
      _loadEvents();

  }

  void _deleteEvent(int index) {

      eventList[index].deleteEvent();
      _loadEvents();
  }

  void _showDialog({int? index}) {
    String name = index != null ? eventList[index].Name : '';
    DateTime date = index != null ? eventList[index].date : DateTime.now();
    String location = index != null ? eventList[index].location : '';
    String description = index != null ? eventList[index].description : '';
    int userID = index != null ? eventList[index].userID : widget.f.id;

    TextEditingController nameController = TextEditingController(text: name);
    TextEditingController locationController = TextEditingController(text: location);
    TextEditingController descriptionController = TextEditingController(text: description);
    TextEditingController userIDController = TextEditingController(text: userID.toString());
    TextEditingController dateController = TextEditingController(text: DateFormat('yyyy-MM-dd HH:mm').format(date));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Event' : 'Edit Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'Event Name', hintText: 'Enter event name'),
                ),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(labelText: 'Location', hintText: 'Enter event location'),
                ),
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(labelText: 'Description', hintText: 'Enter event description'),
                ),
                TextField(
                  controller: userIDController,
                  decoration: InputDecoration(labelText: 'User ID', hintText: 'Enter user ID'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: dateController,
                  decoration: InputDecoration(labelText: 'Date & Time'),
                  readOnly: true,
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2101),
                    );
                    
                    if (pickedDate != null) {
                      TimeOfDay? pickedTime = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(date),
                      );
                      if (pickedTime != null) {
                        setState(() {
                          date = DateTime(
                            pickedDate.year,
                            pickedDate.month,
                            pickedDate.day,
                            pickedTime.hour,
                            pickedTime.minute,
                          );
                          dateController.text = DateFormat('yyyy-MM-dd HH:mm').format(date);
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  String newName = nameController.text;
                  String newLocation = locationController.text;
                  String newDescription = descriptionController.text;
                  int newUserID = int.tryParse(userIDController.text) ?? 0;
                  DateTime newDate = DateTime.parse(dateController.text);

                  if (index == null) {
                    _addEvent(newName, newDate, newLocation, newDescription, newUserID);
                  } else {
                    _editEvent(index, newName, newDate, newLocation, newDescription, newUserID);
                  }
                });
                Navigator.of(context).pop();
              },
              child: Text(index == null ? 'Add' : 'Update'),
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
        title: Text('Events'),
      ),
      body: ListView.builder(
        itemCount: eventList.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: TextButton(onPressed: () {

            }, child: TextButton(onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => GiftsPage(e: eventList[index],)),
              );
            }, child: Text(eventList[index].Name ),),),
            subtitle: Text( '${DateTime.now().isAfter(eventList[index].date) ? "Past" : "Upcoming"} - ''${eventList[index].location} - ${DateFormat('yyyy-MM-dd HH:mm').format(eventList[index].date)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _showDialog(index: index),
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => _deleteEvent(index),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showDialog(); // Add a new event
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
