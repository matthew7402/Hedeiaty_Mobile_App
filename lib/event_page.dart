import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the intl package
import 'package:project/EventsController.dart';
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
  EventsController eventsController=EventsController();

  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<Events> eventList = [];
  String _sortBy = 'Status'; // Default sort by status

  @override
  void initState() {
    super.initState();
    _loadEvents(); // Load events from the database
  }

  void _loadEvents() async {
    try {
      // Fetch events from the database using the static function in Events class
      eventList =await widget.eventsController.loadEvents(widget.f.id) as List<Events>;
      setState(() {
        eventList = eventList; // Populate the list with fetched events
      });
      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading events: $e');
    }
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

  void _addEvent(String name, DateTime date, String location, String description, int userID) {
    setState(() {
      widget.eventsController.addEvent(name, date, location, description, userID);
    });
    _loadEvents();
  }

  void _editEvent(int index, String name, DateTime date, String location, String description, int userID) {
      widget.eventsController.editEvent(eventList, index, name, date, location, description, userID  );
      _loadEvents();
  }

  void _deleteEvent(int index) {
      widget.eventsController.deleteEvent(eventList,index);
      //eventList[index].deleteEvent();
      _loadEvents();
  }

  void _showDialog({int? index}) {
    String name = index != null ? eventList[index].Name : '';
    DateTime date = index != null ? eventList[index].date : DateTime.now();
    String location = index != null ? eventList[index].location : '';
    String description = index != null ? eventList[index].description : '';

    TextEditingController nameController = TextEditingController(text: name);
    TextEditingController locationController = TextEditingController(text: location);
    TextEditingController descriptionController = TextEditingController(text: description);
    TextEditingController dateController = TextEditingController(text: DateFormat('yyyy-MM-dd HH:mm').format(date));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: AlertDialog(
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
                    DateTime newDate = DateTime.parse(dateController.text);
                    if(newName.isEmpty || newLocation.isEmpty || newDescription.isEmpty){
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields, including a photo, are required")));
                      return;
                    }
                    if (index == null) {
                      _addEvent(newName, newDate, newLocation, newDescription, widget.f.id);
                    } else {
                      _editEvent(index, newName, newDate, newLocation, newDescription, widget.f.id);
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
          ),
        );
      },
    );
  }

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
