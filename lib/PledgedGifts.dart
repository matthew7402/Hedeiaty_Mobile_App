import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'DatabaseClass.dart';
import 'Friend.dart';
import 'Gifts.dart';
import 'GiftDetailsF.dart';
import 'GiftsController.dart';
class Pledgedgifts extends StatefulWidget {
  Pledgedgifts({super.key, required this.friend});
  Friend friend;
  GiftsController gg=GiftsController();

  @override
  State<Pledgedgifts> createState() => _PledgedgiftsState();
}

class _PledgedgiftsState extends State<Pledgedgifts> {
  @override
  List<Gifts> giftList = [];

  @override
  void initState() {
    super.initState();
    _loadGifts();
  }

  // Fetch gifts associated with the event
  void _loadGifts() async {
    try {
       giftList = await widget.gg.loadpledgedGifts(widget.friend.id);//.getPledgedGifts(widget.friend.id);
      //giftList = allGifts.where((gift) => gift.published == true).toList();
      //giftList = await widget.G.loadGifts(widget.e.id) as List<Gifts>;
      setState(() {});
      setState(() {});
    } catch (e) {
      print('Error loading gifts: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gifts'),
      ),
      body: ListView.builder(
        itemCount: giftList.length,
        itemBuilder: (context, index) {
          return Card(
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
                  builder: (context) => GiftdetailsF(gift: giftList[index], User: widget.friend,),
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
