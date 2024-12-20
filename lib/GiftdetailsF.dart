import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'DatabaseClass.dart';
import 'Gifts.dart';
import 'Friend.dart';

class GiftdetailsF extends StatefulWidget {
  GiftdetailsF({super.key, required this.gift, required this.User});
  Gifts gift;
  Friend User;

  @override
  State<GiftdetailsF> createState() => _GiftDetailsState();
}

class _GiftDetailsState extends State<GiftdetailsF> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          " ${widget.gift.Name} details",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.lightBlue,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 150.0,
                  backgroundImage: MemoryImage(base64Decode(widget.gift.img)),
                ),
              ],
            ),
            Divider(),
            Container(
              padding: EdgeInsets.all(16.0),
              width: 350,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.blueAccent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Gift Information',
                        style: TextStyle(
                            color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0),
                  Row(
                    children: [
                      Text(
                        'Name: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.gift.Name,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Category: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.gift.Category,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Description: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.gift.description,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Price: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.gift.price.toString(),
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Pledged?: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.gift.status.toString(),
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  // Only show ElevatedButton if status is false
                  if (!widget.gift.status)
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          // Set the gift status to true and update pledger ID
                          setState(() {
                            widget.gift.status = true;
                            widget.gift.pledgerID = widget.User.id;
                          });

                          // Perform the database update
                          await widget.gift.updateGift();

                          // Show the SnackBar if the update is successful
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gift pledged successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          print("Gift not pledged! Button pressed.");
                        } catch (e) {
                          // Handle any errors that occur during the update
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to pledge gift. Please try again.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          print("Error pledging gift: $e");
                        }
                      },
                      child: Text('Pledge Gift'),
                    ),
                  if (widget.gift.pledgerID==widget.User.id)
                    ElevatedButton(
                      onPressed: () async {
                        try {
                          // Set the gift status to true and update pledger ID
                          setState(() {
                            widget.gift.status = false;
                            widget.gift.pledgerID = 0;
                          });

                          // Perform the database update
                          await widget.gift.updateGift();

                          // Show the SnackBar if the update is successful
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gift Unpledged successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );

                          print("Gift not unpledged! Button pressed.");
                        } catch (e) {
                          // Handle any errors that occur during the update
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to unpledge gift. Please try again.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          print("Error unpledging gift: $e");
                        }
                      },
                      child: Text('Unpledge Gift'),
                    ),


                ],
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
