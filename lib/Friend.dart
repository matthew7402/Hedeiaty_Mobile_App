import 'DatabaseClass.dart';

//import 'firebase_sync.dart';

class Friend {
  int id;
  String name;
  String preferences;
  String phone;
  String encodedImage;

  //String
  //int expectedEvents;

  Friend(this.id,this.name, this.preferences,this.phone,this.encodedImage);

  /// Builds a [Friend] from a row of the local SQLite `User` table, whose
  /// columns are upper-case.
  factory Friend.fromMap(Map<String, dynamic> row) {
    return Friend(
      row['ID'],
      row['NAME'],
      row['PREFERENCES'],
      row['PHONENUMBER'],
      row['IMAGE'],
    );
  }

  static Future<Friend?> CreateByID(int id, DatabaseClass database) async {
    String sql = '''SELECT * FROM User WHERE ID = $id ''';

    List<Map<String, dynamic>> result = await database.readData(sql);

    if (result.isNotEmpty) {
      // Create a Friend object from the first row
      return Friend.fromMap(result.first);
    } else {
      // If no user is found, return null
      return null;
    }
  }
  Future<void> updateUser() async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
      UPDATE User 
      SET NAME = '$name',  PREFERENCES = '$preferences', PHONENUMBER = '$phone', IMAGE = '$encodedImage'
      WHERE id = $id;
    ''';

    try {
      int response = await database.updateData(sql);
      if (response > 0) {
        print('Event with id $id successfully updated');
      } else {
        print('Failed to update event with id $id');
      }
    } catch (e) {
      print('Error updating event: $e');
    }
    FirebaseSync firebaseSync= FirebaseSync();
    List<Map<String, dynamic>> users = await database.getAllData('User');
    await firebaseSync.deleteandupload('User', users);
  }
  static Future<int> GetByPhone(String S,DatabaseClass database) async{
    String sql = '''SELECT * FROM User WHERE PHONENUMBER = '$S' ''';

    List<Map<String, dynamic>> result = await database.readData(sql);
    if (result.isNotEmpty) {
      // Extract data for the first row
      Map<String, dynamic> row = result.first;

      // Create and return a Friend object
      return
        row['ID'];
    }

    return 99;
  }
  Future<int> GetNumberEvents(DatabaseClass database) async {
    // Get the current date and time
    String now = DateTime.now().toIso8601String();

    // SQL query to count only upcoming events for the user
    String sql = '''
    SELECT COUNT(*) as count 
    FROM Events 
    WHERE userID = '$id' AND date > '$now'
  ''';

    List<Map<String, dynamic>> result = await database.readData(sql);

    if (result.isNotEmpty) {
      // Extract the count of upcoming events
      return result.first['count'] as int;
    }

    return 0; // Default to 0 if no events are found
  }


  static Future<void> AddFriend(int id1, int id2, DatabaseClass database) async {
    String compositekey1='$id1-$id2';
    String compositekey2='$id2-$id1';
    String sql1 = '''
      INSERT INTO Friend (id,USERID, FRIENDID) 
      VALUES ('$compositekey1',$id1, $id2);
    ''';

    String sql2 = '''
      INSERT INTO Friend (id,USERID, FRIENDID) 
      VALUES ('$compositekey2',$id2, $id1);
    ''';

    try {
      // Execute the first query and get the result
      int response1 = await database.insertData(sql1);
      print('Insertion result for $id1 -> $id2: $response1');

      // Execute the second query and get the result
      int response2 = await database.insertData(sql2);
      print('Insertion result for $id2 -> $id1: $response2');

      // Log success
      if (response1 > 0 && response2 > 0) {
        print('Friendship successfully added between $id1 and $id2');
      } else {
        print('Failed to add friendship between $id1 and $id2');
      }
    } catch (e) {
      print('Error adding friendship: $e');
    }
    FirebaseSync firebaseSync= FirebaseSync();
    List<Map<String, dynamic>> friends = await database.getAllData('Friend');
    await firebaseSync.deleteandupload('Friend', friends);
  }
  static Future<bool> CheckFriend(String Phone1, String Phone2) async {
    DatabaseClass database = DatabaseClass();
    String sql = '''SELECT * FROM User WHERE PHONENUMBER = '$Phone1' ''';

    List<Map<String, dynamic>> result = await database.readData(sql);
    String sql2 = '''SELECT * FROM User WHERE PHONENUMBER = '$Phone2' ''';

    List<Map<String, dynamic>> result2 = await database.readData(sql2);
    if (result.isNotEmpty && result2.isNotEmpty) {
      // Extract data for the first row
      return true;
      // Create and return a Friend object
//      return
      //      row['ID'];
    }
    else {
      return false;
    }
  }static Future<bool> CheckPhoneunique(String phone) async {
    DatabaseClass database = DatabaseClass();
    String sql = '''SELECT * FROM User WHERE PHONENUMBER = '$phone' ''';


    List<Map<String, dynamic>> result = await database.readData(sql);
    if (result.isEmpty) {
      // Extract data for the first row
      return true;
      // Create and return a Friend object
//      return
      //      row['ID'];
    }
    else {
      return false;
    }
  }
    /*String compositekey1='$id1-$id2';
    String compositekey2='$id2-$id1';
    String sql1 = '''
      INSERT INTO Friend (id,USERID, FRIENDID)
      VALUES ('$compositekey1',$id1, $id2);
    ''';

    String sql2 = '''
      INSERT INTO Friend (id,USERID, FRIENDID)
      VALUES ('$compositekey2',$id2, $id1);
    ''';

    try {
      // Execute the first query and get the result
      int response1 = await database.insertData(sql1);
      print('Insertion result for $id1 -> $id2: $response1');

      // Execute the second query and get the result
      int response2 = await database.insertData(sql2);
      print('Insertion result for $id2 -> $id1: $response2');

      // Log success
      if (response1 > 0 && response2 > 0) {
        print('Friendship successfully added between $id1 and $id2');
      } else {
        print('Failed to add friendship between $id1 and $id2');
      }
    } catch (e) {
      print('Error adding friendship: $e');
    }
    FirebaseSync firebaseSync= FirebaseSync();
    List<Map<String, dynamic>> friends = await database.getAllData('Friend');
    await firebaseSync.deleteandupload('Friend', friends);*/

  Future<List<int>> getFriendIds(DatabaseClass database) async {
    // Access the database
    int userId=id;
    // SQL query to get all FRIENDIDs for the given USERID
    String sql = '''SELECT FRIENDID FROM Friend WHERE USERID = '$userId' ''';

    // Execute the query
    List<Map<String, dynamic>> result = await database.readData(sql);

    // Extract FRIENDID from each result row and return as a list of ints
    List<int> friendIds = [];
    for (var row in result) {
      friendIds.add(row['FRIENDID'] as int);  // Add each FRIENDID to the list
    }

    return friendIds;  // Return the list of FRIENDIDs
  }
  /*static Future<List<Map<String, dynamic>>> signIn(String mail,String password) async {
    final DatabaseClass database = DatabaseClass();
    final FirebaseSync firebaseSync = FirebaseSync();
    await firebaseSync.syncFirebaseToLocal();

      String sql = '''
        SELECT * FROM User WHERE PASSWORD = '$password' AND EMAIL ='$mail' ''';

      List<Map<String, dynamic>> result = await database.readData(sql);
    if (result.isNotEmpty) {
      // If sign-in is successful
      print("Sign-in successful!");

      // Call the sync function
      print("Data synchronized to Firebase after sign-in.");
    } else {
      // If sign-in fails
      print("Sign-in failed. Invalid credentials.");
    }

    return result;
      return result;


  }
*/

}