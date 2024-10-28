import 'package:flutter/material.dart';
import 'Gifts.dart';

class Pledged extends StatefulWidget {
  const Pledged({super.key});

  @override
  State<Pledged> createState() => _PledgedState();
}

class _PledgedState extends State<Pledged> {
  List<Gifts> giftss = [
    Gifts("present", "upcoming", "birthday", true),
    Gifts("present", "upcoming", "birthday", true),
    Gifts("present", "upcoming", "birthday", true),
    Gifts("present", "upcoming", "birthday", true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pledged Gifts"),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: giftss.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.all(8.0),
                  padding: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        blurRadius: 5.0,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Name"),
                          Text(
                            giftss[index].Name,
                            style: TextStyle(fontSize: 25),
                          ),
                          SizedBox(height: 5),
                          Text(
                           "Due Date: Next november"
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Friend: Messi", // Hardcoded friend name
                            style: TextStyle(fontSize: 17, color: Colors.blue),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
