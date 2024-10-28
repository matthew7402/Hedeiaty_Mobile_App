import 'package:flutter/material.dart';
import 'Gift_page.dart';
import 'event_page.dart';
import 'MyPledgedGifts.dart';
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile Page",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.lightBlue,
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children:[
              CircleAvatar(
                radius: 150.0,
                backgroundImage: NetworkImage(
                  "https://hips.hearstapps.com/hmg-prod/images/cristiano-ronaldo-of-portugal-reacts-as-he-looks-on-during-news-photo-1725633476.jpg?crop=0.666xw:1.00xh;0.180xw,0&resize=640:*",
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon:Icon(Icons.camera ,size: 40,),
                onPressed: (){},
              ),
              IconButton(icon:Icon(Icons.edit,size: 40,),
                onPressed: (){},),

            ],
          ),
          Divider(),
          Container(
            padding: EdgeInsets.all(16.0),
            width: 350,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
              color: Colors.blueAccent,),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height:10),
                Row(
                  children: [
                    Text(
                      'Personal Information',
                      style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),
                    ),
                    IconButton(onPressed: (){}, icon: Icon(Icons.edit, size: 40,)),

                  ],
                ),
                SizedBox(height: 8.0),
                Row(
                  children: [
                    Text(
                      'Name: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Cristiano Ronaldo',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                SizedBox(height:10),
                Row(
                  children: [
                    Text(
                      'Phone Number: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '01000000000',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                SizedBox(height:10),
                Row(
                  children: [
                    Text(
                      'Email: ',
                      style: TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'abcdefgh@gmail.com',
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),

              ],
            ),
          ),
          Row( mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EventsPage()),
                    );
                  },
                  child: Text('Events'),
                ),
              ),
              Flexible(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Pledged()),
                    );
                  },
                  child: Text('Pledged Gifts'),
                ),
              ),
            ],
          ),

        ],

      ),
    );
  }
}
