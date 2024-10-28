import 'package:flutter/material.dart';
import 'Gifts.dart'; // Import the Gifts class

class GiftsPage extends StatefulWidget {
  @override
  _GiftsPageState createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPage> {
  List<Gifts> GiftList = []; // List of Gifts

  // Sorting criteria
  String? sortBy;

  void _addGift(String name, String status, String category, bool pledged) {
    setState(() {
      GiftList.add(Gifts(name, status, category, pledged));
    });
  }

  void _editGift(int index, String name, String status, String category, bool pledged) {
    setState(() {
      GiftList[index] = Gifts(name, status, category, pledged);
    });
  }

  void _deleteGift(int index) {
    if (GiftList[index].Pledged) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text("Can't delete pledged gifts"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text("OK"),
              )
            ],
          );
        },
      );
      return;
    }
    setState(() {
      GiftList.removeAt(index);
    });
  }

  void _showDialog({int? index}) {
    String name = index != null ? GiftList[index].Name : '';
    String status = index != null ? GiftList[index].status : '';
    String category = index != null ? GiftList[index].Category : '';
    bool pledged = index != null ? GiftList[index].Pledged : false;

    bool? _isPledged = pledged;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(index == null ? 'Add Gift' : 'Edit Gift'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => name = value,
                decoration: InputDecoration(labelText: 'Gift Name', hintText: 'Enter Gift name'),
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
              // Radio buttons for pledge status
              ListTile(
                title: Text('Pledged'),
                leading: Radio<bool>(
                  value: true,
                  groupValue: _isPledged,
                  onChanged: (value) {
                    setState(() {
                      _isPledged = true; // Update pledge status to pledged
                    });
                  },
                ),
              ),
              ListTile(
                title: Text('Not Pledged'),
                leading: Radio<bool>(
                  value: false,
                  groupValue: _isPledged,
                  onChanged: (value) {
                    setState(() {
                      _isPledged = false; // Update pledge status to not pledged
                    });
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Use the latest selected pledge status when adding or editing
                if (index == null) {
                  _addGift(name, status, category, _isPledged!);
                } else {
                  _editGift(index, name, status, category, _isPledged!);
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
        title: Text('Gifts List'),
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
      body: Column(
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
                          icon: Icon(Icons.edit),
                          onPressed: () {
                            if (GiftList[index].Pledged) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text("Can't edit pledged gifts"),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // Close the dialog
                                        },
                                        child: Text("OK"),
                                      )
                                    ],
                                  );
                                },
                              );
                              return;
                            }
                            _showDialog(index: index);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () => _deleteGift(index),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(),
        child: Icon(Icons.add),
      ),
    );
  }
}
