import 'dart:convert'; // For Base64 encoding/decoding
import 'dart:io'; // For File operations
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // For picking images
import 'package:project/GiftDetails.dart';
import 'Gifts.dart'; // Import the Gifts class
import 'Events.dart';
import 'GiftDetails.dart';
import 'GiftsController.dart';
class GiftsPage extends StatefulWidget {
  GiftsPage({required this.e});
  final Events e;
  GiftsController G=GiftsController();

  @override
  _GiftsPageState createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPage> {
  List<Gifts> giftList = [];
  String _sortBy ='Status';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadGifts();
  }
  void _sortGifts() {
    if (_sortBy == 'Price') {
      giftList.sort((a, b) => a.price.compareTo(b.price)); // Sort by event name
    } else if (_sortBy == 'Name') {
      giftList.sort((a, b) => a.Name.compareTo(b.Name)); // Sort by event name
    } else if (_sortBy == 'Category') {
      giftList.sort((a, b) => a.Category.compareTo(b.Category)); // Sort by location or category
    }
  }
  // Fetch gifts associated with the event
  void _loadGifts() async {
    try {
      giftList = await widget.G.loadGifts(widget.e.id) as List<Gifts>;
      setState(() {});
    } catch (e) {
      print('Error loading gifts: $e');
    }
  }

  // Add a new gift with image
  void _addGift(String name, String description, String category, int price, bool isPledged, bool ispublished,String? imageBase64) async {
    try {
      widget.G.addGift(name, description, category, price, isPledged, ispublished, imageBase64, widget.e.id);
      //await Gifts.AddGift(name, description, category, price, false, false,widget.e.id, 0,imageBase64!);
      _loadGifts();
    } catch (e) {
      print('Error adding gift: $e');
    }
  }

  // Edit an existing gift
  void _editGift(int index, String name, String description, String category, int price, bool isPledged,bool ispublished ,String? imageBase64) async {
    try {
      /*giftList[index]
        ..Name = name
        ..description = description
        ..Category = category
        ..price = price
        ..status = isPledged
        ..published= ispublished
        ..img = imageBase64!;
*/
      widget.G.editEvent(giftList, index, name, description, category, price, isPledged, ispublished, imageBase64);
      //await giftList[index].updateGift();
      _loadGifts();
    } catch (e) {
      print('Error editing gift: $e');
    }
  }

  // Delete a gift
  void _deleteGift(int index) async {
    try {
      if (giftList[index].status) {
        _showErrorDialog("Can't delete pledged gifts");
        return;
      }
      widget.G.deleteGift(giftList, index);
      _loadGifts();
    } catch (e) {
      print('Error deleting gift: $e');
    }
  }

  void _showDialog({int? index}) {
    String name = index != null ? giftList[index].Name : '';
    String description = index != null ? giftList[index].description : '';
    String category = index != null ? giftList[index].Category : '';
    int price = index != null ? giftList[index].price : 0;
    bool isPledged = index != null ? giftList[index].status : false;
    String? imageBase64 = index != null ? giftList[index].img : null;

    TextEditingController nameController = TextEditingController(text: name);
    TextEditingController descriptionController = TextEditingController(text: description);
    TextEditingController categoryController = TextEditingController(text: category);
    TextEditingController priceController = TextEditingController(text: price.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return SingleChildScrollView(
              child: AlertDialog(
                title: Text(index == null ? 'Add Gift' : 'Edit Gift'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: 'Gift Name'),
                      ),

                      TextField(
                        controller: descriptionController,
                        decoration: InputDecoration(labelText: 'Description'),
                      ),
                      TextField(
                        controller: categoryController,
                        decoration: InputDecoration(labelText: 'Category'),
                      ),
                      TextField(
                        controller: priceController,
                        decoration: InputDecoration(labelText: 'Price'),
                        keyboardType: TextInputType.number,
                      ),
                      if (imageBase64 != null)
                        Image.memory(
                          base64Decode(imageBase64!),
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                        ),
                      ElevatedButton(
                        onPressed: () async {
                          final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
                          if (image != null) {
                            final bytes = await image.readAsBytes();
                            setState(() {
                              imageBase64 = base64Encode(bytes);
                            });
                          }
                        },
                        child: Text('Select Image'),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      if (nameController.text.isEmpty || descriptionController.text.isEmpty ||
                          categoryController.text.isEmpty || imageBase64 == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("All fields, including a photo, are required")),
                        );
                        return;
                      }
                      if (index == null) {
                        _addGift(
                          nameController.text,
                          descriptionController.text,
                          categoryController.text,
                          int.tryParse(priceController.text) ?? 0,
                          isPledged,
                          false,
                          imageBase64,
                        );
                      } else {
                        _editGift(
                          index,
                          nameController.text,
                          descriptionController.text,
                          categoryController.text,
                          int.tryParse(priceController.text) ?? 0,
                          isPledged,
                          false,
                          imageBase64,
                        );
                      }
                      Navigator.of(context).pop();
                    },
                    child: Text(index == null ? 'Add' : 'Update'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Cancel'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  // Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('OK'),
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
        title: Text('Gifts'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _sortBy = value; // Update the sort criteria
                _sortGifts(); // Sort events based on the selected criteria
              });
            },
            itemBuilder: (BuildContext context) {
              return {'Price', 'Name', 'Category'}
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
        itemCount: giftList.length,
        itemBuilder: (context, index) {
          return Card(
            color: giftList[index].status ? Colors.green[100] : null, // Set card color to green if status is true
            child: ListTile(
              leading: giftList[index].img != null
                  ? Image.memory(
                base64Decode(giftList[index].img!),
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              )
                  : Icon(Icons.image_not_supported),
              title: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Giftdetails(gift: giftList[index]),
                    ),
                  );
                },
                child: Text(giftList[index].Name),
              ),
              subtitle: Text(
                  '${giftList[index].description} - ${giftList[index].Category} - \$${giftList[index].price}'),
              trailing: giftList[index].status
                  ? null // Remove icon buttons if status is true
                  : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () => giftList[index].status
                        ? _showErrorDialog("Can't edit pledged gifts")
                        : _showDialog(index: index),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () => giftList[index].status
                        ? _showErrorDialog("Can't delete pledged gifts")
                        : _deleteGift(index),
                  ),
                  // Only show the share button if not published
                  if (!giftList[index].published)
                    IconButton(
                      icon: Icon(Icons.share),
                      onPressed: () {
                        if (!giftList[index].published) {
                          giftList[index].published = true;
                          giftList[index].updateGift();
                          setState(() {

                          });
                        } else {
                          _showErrorDialog("Already Published");
                        }
                      },
                    ),
                ],
              ),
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
