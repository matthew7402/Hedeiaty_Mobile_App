import 'dart:convert'; // For Base64 encoding/decoding
import 'dart:io'; // For File operations
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // For picking images
import 'package:project/GiftDetails.dart';
import 'GiftdetailsF.dart';
import 'Gifts.dart'; // Import the Gifts class
import 'Events.dart';
import 'GiftDetails.dart';
import 'GiftsController.dart';
import 'Friend.dart';
class GiftsPageF extends StatefulWidget {
  GiftsPageF({required this.e ,required this.User});
  Events e;
  GiftsController GG=GiftsController();
  Friend User;
  
  @override
  _GiftsPageState createState() => _GiftsPageState();
}

class _GiftsPageState extends State<GiftsPageF> {
  List<Gifts> giftList = [];
  final ImagePicker _picker = ImagePicker();
  String _sortBy ='Category';
  @override
  void initState() {
    super.initState();
    _loadGifts();
  }

  // Fetch gifts associated with the event
  void _loadGifts() async {
    try {
      List<Gifts> allGifts = await widget.GG.loadGiftsFriends(widget.e.id);//;.getGifts(widget.e.id);
      giftList = allGifts.where((gift) => gift.published == true).toList();

      setState(() {});
    } catch (e) {
      print('Error loading gifts: $e');
    }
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
              title: TextButton(onPressed: () { Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GiftdetailsF(gift: giftList[index], User: widget.User,),
                ),
              ); },
                  child: Text(giftList[index].Name)),
              subtitle: Text(
                  '${giftList[index].description} - ${giftList[index].Category} - \$${giftList[index].price}'),

            ),
          );
        },
      ),

    );
  }
}
