import 'package:flutter/material.dart';
import 'DatabaseClass.dart';
class Gifts{
  int id;
  String Name;
  String description;
  String Category;
  int price;
  bool status;
  bool published;
  int eventID;
  int pledgerID;
  String img;
  Gifts(this.id,this.Name,this.description,this.Category,this.price,this.status,this.published,this.eventID,this.pledgerID,this.img);
  static Future<void> AddGift(String Name, String Description, String category,int price,bool status,bool published,int eventID,int pledgerID, String img) async {
    final DatabaseClass database = DatabaseClass();
    final FirebaseSync firebaseSync =FirebaseSync();

    String sql1 = '''
      INSERT INTO Gifts (name, description,category,price,status,published,eventID,pledgedID,img) 
      VALUES ('$Name', '$Description','$category',$price,$status,$published,$eventID,$pledgerID,'$img');
    ''';

    try {
      // Execute the first query and get the result
      int response1 = await database.insertData(sql1);

      if (response1 > 0) {
        print('Gift successfully added ');
      } else {
        print('Failed to add Gift');
      }
    } catch (e) {
      print('Error adding Gift: $e');
    }
    List<Map<String, dynamic>> gifts = await database.getAllData('Gifts');
    await firebaseSync.uploadTable('Gifts', gifts);
  }
  static Future<List<Gifts>> getGifts(int eventID) async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
    SELECT * FROM Gifts WHERE eventID = $eventID;
  ''';

    try {
      // Execute the query and get the results
      List<Map<String, dynamic>> results = await database.readData(sql);

      // Convert each result to a Gifts object
      return results.map((row) {
        return Gifts(
            row['id'],
            row['name'],
            row['description'],
            row['category'],
            row['price'],
            row['status'] == 1,
            row['published'] ==1,
            row['eventID'],
            row['pledgedID'],
            row['img']
        );
      }).toList();
    } catch (e) {
      print('Error fetching Giftsss: $e');
      return []; // Return an empty list in case of an error
    }
  }static Future<List<Gifts>> getPledgedGifts(int userid) async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
    SELECT * FROM Gifts WHERE pledgedID = $userid;
  ''';

    try {
      // Execute the query and get the results
      List<Map<String, dynamic>> results = await database.readData(sql);

      // Convert each result to a Gifts object
      return results.map((row) {
        return Gifts(
            row['id'],
            row['name'],
            row['description'],
            row['category'],
            row['price'],
            row['status'] == 1,
            row['published'] ==1,
            row['eventID'],
            row['pledgedID'],
            row['img']
        );
      }).toList();
    } catch (e) {
      print('Error fetching Giftsss: $e');
      return []; // Return an empty list in case of an error
    }
  }

  Future<void> updateGift() async {
    final DatabaseClass database = DatabaseClass();

    // Example: Updating fields from the Gifts table
    String sql = '''
    UPDATE Gifts 
    SET 
      name = '$Name', 
      description = '$description', 
      category = '$Category', 
      price = $price, 
      status = $status, 
      published = $published,
      eventID = $eventID, 
      pledgedID = ${pledgerID ?? 'NULL'}, 
      img = '${img ?? ''}'
    WHERE id = $id;
  ''';

    try {
      int response = await database.updateData(sql);
      if (response > 0) {
        print('Gift with id $id successfully updated');
      } else {
        print('Failed to update gift with id $id');
      }
    } catch (e) {
      print('Error updating gift: $e');
    }
    FirebaseSync firebaseSync=FirebaseSync();
    List<Map<String, dynamic>> gifts = await database.getAllData('Gifts');
    await firebaseSync.uploadTable('Gifts', gifts);
  }

  // Method to delete the current event from the database
  Future<void> deleteGift() async {
    final FirebaseSync firebaseSync = FirebaseSync();
    final DatabaseClass database = DatabaseClass();
    String sql = '''
      DELETE FROM Gifts WHERE id = $id;
    ''';

    try {
      int response = await database.deleteData(sql);
      if (response > 0) {
        print('Event with id $id successfully deleted');
      } else {
        print('Failed to delete event with id $id');
      }
    } catch (e) {
      print('Error deleting event: $e');
    }
    List<Map<String, dynamic>> gifts = await database.getAllData('Gifts');
    await firebaseSync.deleteandupload('Gifts', gifts);
  }


}