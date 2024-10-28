import 'package:flutter/material.dart';
import 'events.dart'; // Import the Events class
import 'Gift_page.dart'; // Import your EventDetailPage

class EventsPage extends StatefulWidget {
  @override
  _EventsPageState createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  List<Events> eventList = [Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),
    Events("Surprise Party", "Upcoming", "Birthday"),]; // List of events

  // Sorting criteria
  String? sortBy;

  void _addEvent(String name, String status, String category) {
    setState(() {
      eventList.add(Events(name, status, category));
    });
  }

  void _editEvent(int index, String name, String status, String category) {
    setState(() {
      eventList[index] = Events(name, status, category);
    });
  }

  void _deleteEvent(int index) {
    setState(() {
      eventList.removeAt(index);
    });
  }

  void _showDialog({int? index}) {
    String name = index != null ? eventList[index].Name : '';
    String status = index != null ? eventList[index].status : '';
    String category = index != null ? eventList[index].Category : '';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Event' : 'Edit Event'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => name = value,
                decoration: InputDecoration(labelText: 'Event Name', hintText: 'Enter event name'),
                controller: TextEditingController(text: name),
              ),
              TextField(
                onChanged: (value) => status = value,
                decoration: InputDecoration(labelText: 'Status', hintText: 'Enter status (Upcoming/Current/Past)'),
                controller: TextEditingController(text: status),
              ),
              TextField(
                onChanged: (value) => category = value,
                decoration: InputDecoration(labelText: 'Category', hintText: 'Enter category'),
                controller: TextEditingController(text: category),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (index == null) {
                  _addEvent(name, status, category);
                } else {
                  _editEvent(index, name, status, category);
                }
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
        title: Text('Events List'),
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
              onTap: () {
                // Navigate to EventDetailPage on tap
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GiftsPage()
                    ),
                  )
                ;
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}
