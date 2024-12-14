import 'package:firebase_core/firebase_core.dart';
import'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:firebase_database/firebase_database.dart';

class DatabaseClass{
  static Database? _Mydatabase;
  int versionn=2;
  Future<Database> get Mydatabase async {
    if (_Mydatabase == null) {
      _Mydatabase = await initialize();
    }
    return _Mydatabase!;
  }


  initialize() async{
    //await mydeletedatabase();
    String mypath = await getDatabasesPath();
    String path =join(mypath,"MyDataBases.db");

    Database mydb =
    await openDatabase(path,version: versionn,

    onCreate:(db,versionn) async{
      await db.execute('PRAGMA foreign_keys = ON');
      db.execute('''CREATE TABLE IF NOT EXISTS 'User' 
      ('ID' Integer NOT NULL PRIMARY KEY AUTOINCREMENT,
      'NAME' TEXT NOT NULL,
      'EMAIL' TEXT NOT NULL,
      'PREFERENCES' TEXT NOT NULL,
      'PHONENUMBER' TEXT NOT NULL,
      'PASSWORD' TEXT NOT NULL,
      'IMAGE' TEXT)''');
      //print("DATABASE CREATEDDDD");
      db.execute('''CREATE TABLE IF NOT EXISTS 'Friend' (
        'USERID' Integer NOT NULL,
        'FRIENDID' Integer NOT NULL
      )''');
      db.execute('''
      CREATE TABLE Events (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      date TEXT NOT NULL,
      location TEXT NOT NULL,
      description TEXT NOT NULL,
      userID INTEGER NOT NULL
    )
  ''');db.execute('''
      CREATE TABLE Gifts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      category TEXT NOT NULL,
      price INTEGER NOT NULL,
      status BOOLEAN NOT NULL,
      eventID INTEGER NOT NULL,
      pledgedID INTEGER,
      img TEXT,
      FOREIGN KEY (eventID) REFERENCES Events(id) ON DELETE CASCADE
    )
  ''');

      // - Gifts (ID, name, description, category, price, status, event ID)
    },
      onOpen: (db) async {
      // Ensure foreign keys are enabled when the database is opened
      await db.execute('PRAGMA foreign_keys = ON');
      print("Database opened with foreign keys enabled.");
    },);
    return mydb;
  }
  Future<List<Map<String, dynamic>>> readData(String SQL) async {
    Database? mydata = await Mydatabase;
    var response = await mydata!.rawQuery(SQL);
    print ("ANA HENAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA WEL RAD");
    print (response);
    if (response.isNotEmpty) {
      var image = response[0]['IMAGE'];
      print("Retrieved Image: $image"); // Check if the image is null or has data
    }
    return response;
  }
  insertData(String SQL) async {
    Database? mydata = await Mydatabase;
    int response = await mydata!.rawInsert(SQL);
    print(response);
    return response;
  }
  Future<int> insertDataa({
    required String name,
    required String email,
    required String preferences,
    required String phone,
    required String password,
    required String encodedImage,
  }) async {
    Database? mydata = await Mydatabase;
    print ("ENCODEDDDD $encodedImage ");
    // Using parameterized query to insert data safely
    int id = await mydata!.insert(
      'User',
      {
        'NAME': name,
        'EMAIL': email,
        'PREFERENCES': preferences,
        'PHONENUMBER': phone,
        'PASSWORD': password,
        'IMAGE': encodedImage,
      },
    );

    return id; // Return the ID of the inserted record
  }
  updateData(String SQL) async {
    Database? mydata = await Mydatabase;
    int response = await mydata!.rawUpdate(SQL);
    return response;
  }
  deleteData(String SQL) async {
    Database? mydata = await Mydatabase;
    int response = await mydata!.rawDelete(SQL);
    return response;
  }
  Future<void> mydeletedatabase() async {
    try {
      // Get the database path
      String dbPath = await getDatabasesPath();
      String path = join(dbPath, 'MyDataBases.db');

      // Delete the database file
      await deleteDatabase(path);
      print('Database deleted successfully.');
    } catch (e) {
      print('Error deleting database: $e');
    }
  }
  Future<List<Map<String, dynamic>>> getAllData(String tableName) async {
    Database? db = await Mydatabase;

    // Query all records from the specified table
    List<Map<String, dynamic>> result = await db!.query(tableName);
    print("Data fetched from table: $tableName");
    //print(result[1]);
//print("el data 5elset");
    return result;
  }

// Other methods like readData, updateData, deleteData remain unchanged...
}



class FirebaseSync {
  final DatabaseReference _database;

  FirebaseSync() : _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(), // Use the default Firebase app
    databaseURL: "https://project-192ab-default-rtdb.europe-west1.firebasedatabase.app",
  ).ref();
  final DatabaseClass localDb = DatabaseClass();

  // Function to upload a table's data to Firebase
  Future<void> uploadTable(String tableName, List<Map<String, dynamic>> data) async {
    try {
      for (var record in data) {
        print("ay 7aga");
        // Push the data to the Firebase Realtime Database under the given table name
        await _database.child(tableName).push().set(record);
        print("ay 7agten");
      }
      print("$tableName data uploaded successfully!");
    } catch (e) {
      print("Error uploading data to $tableName: $e");
    }
  }

  // Function to fetch all tables from local database and upload to Firebase
  Future<void> syncLocalToFirebase() async {
    try {
      print("Starting data synchronization...");

      // Sync 'User' table
      List<Map<String, dynamic>> users = await localDb.getAllData('User');
      await uploadTable('User', users);

      // Sync 'Friend' table
      List<Map<String, dynamic>> friends = await localDb.getAllData('Friend');
      await uploadTable('Friend', friends);

      // Sync 'Events' table
      List<Map<String, dynamic>> events = await localDb.getAllData('Events');
      await uploadTable('Events', events);

      // Sync 'Gifts' table
      List<Map<String, dynamic>> gifts = await localDb.getAllData('Gifts');
      await uploadTable('Gifts', gifts);

      print("Data synchronization complete!");
    } catch (e) {
      print("Error during synchronization: $e");
    }
  }
  Future<void> syncFirebaseToLocal() async {
    try {
      print("Starting data synchronization from Firebase...");

      // Sync 'User' table
      DataSnapshot userSnapshot = await _database.child('User').get();
      if (userSnapshot.exists) {
        Map<dynamic, dynamic> users = userSnapshot.value as Map<dynamic, dynamic>;
        for (var key in users.keys) {
          var user = users[key];
          String sql = '''
          INSERT OR REPLACE INTO User (ID, NAME, EMAIL, PREFERENCES, PHONENUMBER, PASSWORD, IMAGE)
          VALUES (${user['ID']}, '${user['NAME']}', '${user['EMAIL']}', '${user['PREFERENCES']}', 
                  '${user['PHONENUMBER']}', '${user['PASSWORD']}', '${user['IMAGE']}')
        ''';
          await localDb.insertData(sql);
        }
        print("'User' table synchronized!");
      }

      // Sync 'Friend' table
      DataSnapshot friendSnapshot = await _database.child('Friend').get();
      if (friendSnapshot.exists) {
        Map<dynamic, dynamic> friends = friendSnapshot.value as Map<dynamic, dynamic>;
        for (var key in friends.keys) {
          var friend = friends[key];
          String sql = '''
          INSERT OR REPLACE INTO Friend (USERID, FRIENDID)
          VALUES (${friend['USERID']}, ${friend['FRIENDID']})
        ''';
          await localDb.insertData(sql);
        }
        print("'Friend' table synchronized!");
      }

      // Sync 'Events' table
      DataSnapshot eventsSnapshot = await _database.child('Events').get();
      if (eventsSnapshot.exists) {
        Map<dynamic, dynamic> events = eventsSnapshot.value as Map<dynamic, dynamic>;
        for (var key in events.keys) {
          var event = events[key];
          String sql = '''
          INSERT OR REPLACE INTO Events (id, name, date, location, description, userID)
          VALUES (${event['id']}, '${event['name']}', '${event['date']}', '${event['location']}',
                  '${event['description']}', ${event['userID']})
        ''';
          await localDb.insertData(sql);
        }
        print("'Events' table synchronized!");
      }
// Sync 'Gifts' table
      DataSnapshot giftsSnapshot = await _database.child('Gifts').get();
      if (giftsSnapshot.exists) {
        Map<dynamic, dynamic> gifts = giftsSnapshot.value as Map<dynamic, dynamic>;
        for (var key in gifts.keys) {
          var gift = gifts[key];

          // Safely convert status to boolean
          bool status = gift['status'] is bool ? gift['status'] : gift['status'] == 1;

          String sql = '''
      INSERT OR REPLACE INTO Gifts (id, name, description, category, price, status, eventID, pledgedID, img)
      VALUES (${gift['id']}, '${gift['name']}', '${gift['description']}', '${gift['category']}',
              ${gift['price']}, ${status ? 1 : 0}, ${gift['eventID']}, ${gift['pledgedID']}, '${gift['img']}')
    ''';
          await localDb.insertData(sql);
        }
        print("'Gifts' table synchronized!");
      }

      print("Data synchronization from Firebase to local database complete!");
    } catch (e) {
      print("Error during Firebase to local synchronization: $e");
    }
  }


}

