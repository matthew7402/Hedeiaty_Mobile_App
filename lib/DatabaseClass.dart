import'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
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
       FOREIGN KEY (eventID) REFERENCES Events(id) ON DELETE CASCADE,
      pledgedID INTEGER,
      img TEXT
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

// Other methods like readData, updateData, deleteData remain unchanged...
}


