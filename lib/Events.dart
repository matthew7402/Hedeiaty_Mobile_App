import 'DatabaseClass.dart';
class Events{
  int id;
  String Name;
  DateTime date;
  String location;
  String description;
  int userID;
  Events(this.id, this.Name,this.date,this.location,this.description,this.userID);

  /// Builds an [Events] from a row of the local SQLite `Events` table.
  ///
  /// Dates are stored as `DateTime.toString()` text, which [DateTime.parse]
  /// reads back.
  factory Events.fromMap(Map<String, dynamic> row) {
    return Events(
      row['id'],
      row['name'],
      DateTime.parse(row['date']),
      row['location'],
      row['description'],
      row['userID'],
    );
  }

  /// "Past" once [date] is before [now] (the current time by default),
  /// otherwise "Upcoming".
  String statusLabel([DateTime? now]) {
    return (now ?? DateTime.now()).isAfter(date) ? 'Past' : 'Upcoming';
  }

  static Future<void> AddEvent(String Name, String Date, String location,String Description,int userID) async {
    final DatabaseClass database = DatabaseClass();

    String sql1 = '''
      INSERT INTO Events (name, date,location,description,userID) 
      VALUES ('$Name', '$Date','$location','$Description',$userID);
    ''';

    try {
      // Execute the first query and get the result
      int response1 = await database.insertData(sql1);

      if (response1 > 0) {
        print('EVENT successfully added ');
      } else {
        print('Failed to add event');
      }
    } catch (e) {
      print('Error adding friendship: $e');
    }
    FirebaseSync firebaseSync= FirebaseSync();
    List<Map<String, dynamic>> events = await database.getAllData('Events');
    await firebaseSync.uploadTable('Events', events);
  }
  static Future<List<Events>> getEvents(int userID) async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
      SELECT * FROM Events WHERE userID = $userID;
    ''';

    try {
      // Execute the query and get the results
      List<Map<String, dynamic>> results = await database.readData(sql);

      // Convert each result to an Events object
      return results.map((row) => Events.fromMap(row)).toList();
    } catch (e) {
      print('Error fetching eventssss: $e');
      return []; // Return an empty list in case of an error
    }
  }
  Future<void> updateEvent() async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
      UPDATE Events 
      SET name = '$Name', date = '${date.toString()}', location = '$location', description = '$description', userID = $userID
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
    List<Map<String, dynamic>> events = await database.getAllData('Events');
    await firebaseSync.uploadTable('Events', events);
  }

  // Method to delete the current event from the database
  Future<void> deleteEvent() async {
    final DatabaseClass database = DatabaseClass();
    String sql = '''
      DELETE FROM Events WHERE id = $id;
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
    FirebaseSync firebaseSync= FirebaseSync();
    List<Map<String, dynamic>> events = await database.getAllData('Events');
    await firebaseSync.deleteandupload('Events', events);
    List<Map<String, dynamic>> gifts = await database.getAllData('Gifts');
    await firebaseSync.deleteandupload('Gifts', gifts);
  }
}