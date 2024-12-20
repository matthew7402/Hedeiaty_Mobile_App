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
      ('ID' Integer NOT NULL PRIMARY KEY,
      'NAME' TEXT NOT NULL,
      'PREFERENCES' TEXT NOT NULL,
      'PHONENUMBER' TEXT NOT NULL,
      'IMAGE' TEXT
      )''');

      //print("DATABASE CREATEDDDD");
      db.execute('''CREATE TABLE IF NOT EXISTS 'Friend' (
      'id' TEXT NOT NULL PRIMARY KEY,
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
      published BOOLEAN NOT NULL,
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
    //final FirebaseSync firebaseSync = FirebaseSync();
    //await firebaseSync.syncFirebaseToLocal();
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
    //final FirebaseSync firebaseSync = FirebaseSync();
    //await firebaseSync.syncLocalToFirebase();
    print(response);
    return response;
  }
  Future<int> insertDataa({
    required int firebaseUID,
    required String name,
    required String preferences,
    required String phone,
    required String encodedImage,
  }) async {
    Database? mydata = await Mydatabase;
    print ("ENCODEDDDD $encodedImage ");
    // Using parameterized query to insert data safely
    int id = await mydata!.insert(
      'User',
      {
        'ID' : firebaseUID,
        'NAME': name,
        'PREFERENCES': preferences,
        'PHONENUMBER': phone,
        'IMAGE': encodedImage,
      },
    );
    final FirebaseSync firebaseSync = FirebaseSync();
    await firebaseSync.syncLocalToFirebase();
    return id; // Return the ID of the inserted record
  }
  updateData(String SQL) async {
    Database? mydata = await Mydatabase;
    int response = await mydata!.rawUpdate(SQL);
    //final FirebaseSync firebaseSync = FirebaseSync();
    //await firebaseSync.syncLocalToFirebase();
    return response;
  }
  deleteData(String SQL) async {
    Database? mydata = await Mydatabase;
    int response = await mydata!.rawDelete(SQL);
    //final FirebaseSync firebaseSync = FirebaseSync();
    //await firebaseSync.syncLocalToFirebase();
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
        String idKey;

        // Handle unique key logic per table
        if (record.containsKey('ID')) {
          // For tables with a direct ID column
          idKey = record['ID'].toString();
        } else if (record.containsKey('id')) {
          // For tables with a lowercase 'id' column
          idKey = record['id'].toString();
        } else {
          throw Exception('No unique identifier found for table $tableName');
        }

        // Push data to Firebase under the unique ID key
        await _database.child(tableName).child(idKey).set(record);
      }

      print("$tableName data uploaded successfully!");
    } catch (e) {
      print("Error uploading data to $tableName: $e");
    }
  }
  // Function to sync local SQLite table with Firebase (deletes and updates)
  Future<void> deleteandupload(String tableName, List<Map<String, dynamic>> localData) async {
    try {
      // Step 1: Delete all entries in Firebase for the given table name
      await _database.child(tableName).remove();
      print("All entries in Firebase table '$tableName' have been deleted.");

      // Step 2: Push current local data to Firebase
      for (var record in localData) {
        String idKey;

        // Handle unique key logic per table
        if (record.containsKey('ID')) {
          // For tables with a direct ID column
          idKey = record['ID'].toString();
        } else if (record.containsKey('id')) {
          // For tables with a lowercase 'id' column
          idKey = record['id'].toString();
        } else {
          throw Exception('No unique identifier found for table $tableName');
        }

        // Push data to Firebase under the unique ID key
        await _database.child(tableName).child(idKey).set(record);
      }
      print("Firebase table '$tableName' has been updated with local entries.");
    } catch (e) {
      print("Error during full sync for table '$tableName': $e");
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
        final value = userSnapshot.value;
        if (value is List) {
          for (var user in value) {
            if (user != null && user is Map<dynamic, dynamic>) {
              var userData = Map<String, dynamic>.from(user); // Ensure proper typing
              String sql ='''
      INSERT OR REPLACE INTO User (ID, NAME, PREFERENCES, PHONENUMBER, IMAGE)
      VALUES (${user['ID']}, '${user['NAME']}', '${user['PREFERENCES']}', 
              '${user['PHONENUMBER']}',  '${user['IMAGE']}')
      ''';
              await localDb.insertData(sql);
            }
          }
        } else if (value is Map) {
          // Original code for map structure
          for (var key in value.keys) {
            var user = Map<String, dynamic>.from(value[key]);
            String sql = '''
      INSERT OR REPLACE INTO User (ID, NAME, PREFERENCES, PHONENUMBER, IMAGE)
      VALUES (${user['ID']}, '${user['NAME']}', '${user['PREFERENCES']}', 
              '${user['PHONENUMBER']}',  '${user['IMAGE']}')
      ''';
            await localDb.insertData(sql);
          }
        } else {
          throw Exception("Unexpected data type for 'User' table: ${value.runtimeType}");
        }
        print("'User' table synchronized!");
      }

      // Sync 'Friend' table
      DataSnapshot friendSnapshot = await _database.child('Friend').get();
      if (friendSnapshot.exists) {
        final value = friendSnapshot.value;

        if (value is List) {
          // Handle the case where 'Friend' table is stored as a List
          for (var friend in value) {
            if (friend != null && friend is Map<dynamic, dynamic>) {
              var friendData = Map<String, dynamic>.from(friend); // Ensure proper typing

              // Concatenate USERID and FRIENDID to create the 'id' field
              String idKey = '${friendData['USERID']}-${friendData['FRIENDID']}';

              String sql = '''
          INSERT OR REPLACE INTO Friend (id, USERID, FRIENDID)
          VALUES ('$idKey', ${friendData['USERID']}, ${friendData['FRIENDID']})
        ''';
              await localDb.insertData(sql);
            }
          }
        } else if (value is Map) {
          // Original logic for Map structure
          for (var key in value.keys) {
            var friend = Map<String, dynamic>.from(value[key]);

            // Concatenate USERID and FRIENDID to create the 'id' field
            String idKey = '${friend['USERID']}-${friend['FRIENDID']}';

            String sql = '''
        INSERT OR REPLACE INTO Friend (id, USERID, FRIENDID)
        VALUES ('$idKey', ${friend['USERID']}, ${friend['FRIENDID']})
      ''';
            await localDb.insertData(sql);
          }
        } else {
          // Unexpected data type error
          throw Exception("Unexpected data type for 'Friend' table: ${value.runtimeType}");
        }

        print("'Friend' table synchronized!");
      }


      // Sync 'Events' table
      DataSnapshot eventsSnapshot = await _database.child('Events').get();
      if (eventsSnapshot.exists) {
        final value = eventsSnapshot.value;

        if (value is List) {
          // Handle the case where 'Events' table is stored as a List
          for (var event in value) {
            if (event != null && event is Map<dynamic, dynamic>) {
              var eventData = Map<String, dynamic>.from(event); // Ensure proper typing
              String sql = '''
        INSERT OR REPLACE INTO Events (id, name, date, location, description, userID)
        VALUES (${eventData['id']}, '${eventData['name']}', '${eventData['date']}', '${eventData['location']}',
                '${eventData['description']}', ${eventData['userID']})
        ''';
              await localDb.insertData(sql);
            }
          }
        } else if (value is Map) {
          // Original logic for Map structure
          for (var key in value.keys) {
            var event = Map<String, dynamic>.from(value[key]);
            String sql = '''
      INSERT OR REPLACE INTO Events (id, name, date, location, description, userID)
      VALUES (${event['id']}, '${event['name']}', '${event['date']}', '${event['location']}',
              '${event['description']}', ${event['userID']})
      ''';
            await localDb.insertData(sql);
          }
        } else {
          // Unexpected data type error
          throw Exception("Unexpected data type for 'Events' table: ${value.runtimeType}");
        }

        print("'Events' table synchronized!");
      }

      // Sync 'Gifts' table
      DataSnapshot giftsSnapshot = await _database.child('Gifts').get();
      if (giftsSnapshot.exists) {
        final value = giftsSnapshot.value;

        if (value is List) {
          // Handle the case where 'Gifts' table is stored as a List
          for (var gift in value) {
            if (gift != null && gift is Map<dynamic, dynamic>) {
              var giftData = Map<String, dynamic>.from(gift); // Ensure proper typing

              // Safely convert status to boolean
              bool status = giftData['status'] is bool ? giftData['status'] : giftData['status'] == 1;
              bool published = giftData['published'] is bool ? giftData['published'] : giftData['published'] == 1;

              String sql = '''
        INSERT OR REPLACE INTO Gifts (id, name, description, category, price, status,published ,eventID, pledgedID, img)
        VALUES (${giftData['id']}, '${giftData['name']}', '${giftData['description']}', '${giftData['category']}',
                ${giftData['price']}, ${status ? 1 : 0},${published ? 1 : 0}, ${giftData['eventID']}, ${giftData['pledgedID']}, '${giftData['img']}')
        ''';
              await localDb.insertData(sql);
            }
          }
        } else if (value is Map) {
          // Original logic for Map structure
          for (var key in value.keys) {
            var gift = Map<String, dynamic>.from(value[key]);

            // Safely convert status to boolean
            bool status = gift['status'] is bool ? gift['status'] : gift['status'] == 1;
            bool published = gift['published'] is bool ? gift['published'] : gift['published'] == 1;

            String sql = '''
      INSERT OR REPLACE INTO Gifts (id, name, description, category, price, status,published ,eventID, pledgedID, img)
      VALUES (${gift['id']}, '${gift['name']}', '${gift['description']}', '${gift['category']}',
              ${gift['price']}, ${status ? 1 : 0}, ${published?1:0},${gift['eventID']}, ${gift['pledgedID']}, '${gift['img']}')
      ''';
            await localDb.insertData(sql);
          }
        } else {
          // Unexpected data type error
          throw Exception("Unexpected data type for 'Gifts' table: ${value.runtimeType}");
        }

        print("'Gifts' table synchronized!");
      }

      print("Data synchronization from Firebase to local database complete!");
    } catch (e) {
      print("Error during Firebase to local synchronization: $e");
    }
  }
  void addListenersForTable(String tableName) {
    DatabaseReference tableRef = _database.child(tableName);

    // Listen for new records
    tableRef.onChildAdded.listen((event) async {
      if (event.snapshot.value != null) {
        Map<String, dynamic> newData =
        Map<String, dynamic>.from(event.snapshot.value as Map);
        await syncAddedRecordToLocal(tableName, newData);
      }
    });

    // Listen for updated records
    tableRef.onChildChanged.listen((event) async {
      if (event.snapshot.value != null) {
        Map<String, dynamic> updatedData =
        Map<String, dynamic>.from(event.snapshot.value as Map);
        await syncUpdatedRecordToLocal(tableName, updatedData);
      }
    });

    // Listen for deleted records
    tableRef.onChildRemoved.listen((event) async {
      if (event.snapshot.key != null) {
        String deletedId = event.snapshot.key!;
        await syncDeletedRecordToLocal(tableName, deletedId);
      }
    });

    print("Listeners added for table: $tableName");
  }
  Future<void> syncAddedRecordToLocal(String tableName, Map<String, dynamic> newData) async {
    try {
      String columns = newData.keys.join(", ");
      String values = newData.values.map((value) => "'$value'").join(", ");

      String sql = "INSERT OR REPLACE INTO $tableName ($columns) VALUES ($values)";
      await localDb.insertData(sql);
      print("Record added to $tableName in SQLite.");
    } catch (e) {
      print("Error syncing added record to SQLite: $e");
    }
  }

  Future<void> syncUpdatedRecordToLocal(String tableName, Map<String, dynamic> updatedData) async {
    try {
      String idKey = updatedData.containsKey('ID') ? 'ID' : 'id';
      String idValue = updatedData[idKey].toString();

      String setClause = updatedData.entries
          .where((entry) => entry.key != idKey)
          .map((entry) => "${entry.key} = '${entry.value}'")
          .join(", ");

      String sql = "UPDATE $tableName SET $setClause WHERE $idKey = '$idValue'";
      await localDb.updateData(sql);
      print("Record updated in $tableName in SQLite.");
    } catch (e) {
      print("Error syncing updated record to SQLite: $e");
    }
  }

  Future<void> syncDeletedRecordToLocal(String tableName, String deletedId) async {
    try {
      String idKey = tableName == 'Gifts' || tableName == 'Events' ? 'id' : 'ID';

      String sql = "DELETE FROM $tableName WHERE $idKey = '$deletedId'";
      await localDb.deleteData(sql);
      print("Record deleted from $tableName in SQLite.");
    } catch (e) {
      print("Error syncing deleted record to SQLite: $e");
    }
  }
  Future<void> initializeFirebaseListeners() async {
    addListenersForTable('User');
    addListenersForTable('Friend');
    addListenersForTable('Events');
    addListenersForTable('Gifts');
    print("Firebase listeners initialized for all tables.");
  }




}

