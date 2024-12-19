/*import 'package:flutter/material.dart';
import 'DatabaseClass.dart';
import 'Friend.dart';
import 'main.dart';
import 'SignUp.dart';

class SignInPage extends StatefulWidget {
  @override
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final DatabaseClass databaseee = DatabaseClass();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void signIn() async {
    String mail = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (mail.isNotEmpty && password.isNotEmpty) {
      // Construct SQL to check user credentials
      print (mail);
      String sql = '''
        SELECT * FROM User WHERE PASSWORD = '$password' AND EMAIL ='$mail' ''';
     // ''';

      List<Map<String, dynamic>> result = await databaseee.readData(sql);
      print("Retrieved Image: ${result[0]['IMAGE']}");
      if (result.isNotEmpty) {
        int userId = result[0]['ID'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User found with ID $userId")),

        );
        Friend? f = await Friend.CreateByID(userId, databaseee);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MyHomePage(friend: f!),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User not found")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Both fields are required")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sign In"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: "Email"),
              //keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              try {
                List<Map<String, dynamic>> result = await Friend.signIn(
                  phoneController.text.trim(),
                  passwordController.text.trim(),
                );

                if (result.isNotEmpty) {
                  int userId = result[0]['ID'];
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("User found with ID $userId")),

                  );
                  Friend? f = await Friend.CreateByID(userId, databaseee);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyHomePage(friend: f!),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("User not found")),
                  );
                }
              } catch (e) {
                print("Error during sign-in: $e");
                // Handle exceptions
              }
            },
            child: Text("Sign In"),
          )
          ,ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserFormPage(),
                  ),
                );
              },
              child: Text("Sign up"),
            ),


          ],
        ),
      ),
    );
  }
}*/
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'DatabaseClass.dart';
import 'main.dart';
import 'Friend.dart';
import 'SignUp.dart';
import 'GiftsListenerService.dart'; // Import your service


class SignInPage extends StatefulWidget {
  @override
  _SignInPageState createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseClass databaseee = DatabaseClass();
  final FirebaseSync firebaseSync =FirebaseSync();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void signIn() async {
    String email = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (email.isNotEmpty && password.isNotEmpty) {
      try {

        print("3AMALNA SYNCHRONIZATIONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNN");

        // Sign in using Firebase Authentication
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        String firebaseUID = userCredential.user!.uid;
        int hashedID = firebaseUID.hashCode;
        GiftsListenerService g=GiftsListenerService();
        g.startListeningForGifts();

        // Now, fetch user details from the local database using the Firebase UID
        String sql = '''
          SELECT * FROM User WHERE ID = '$hashedID'
        ''';

        List<Map<String, dynamic>> result = await databaseee.readData(sql);

        if (result.isNotEmpty) {
          // Handle successful sign-in
          int userId = result[0]['ID'];
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("User found with ID $userId")),

          );
          Friend? f = await Friend.CreateByID(userId, databaseee);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MyHomePage(friend: f!),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User not found")));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sign-in failed: $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Both fields are required")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sign In"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: passwordController,
                decoration: InputDecoration(labelText: "Password"),
                obscureText: true,
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: signIn,
                child: Text("Sign In"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UserFormPage(),
                    ),
                  );
                },
                child: Text("Sign Up"),
              ),
              Image.asset(
                'assets/logo.png',
                width: 200,  // Width of the image
                height: 200, // Height of the image
              ),
            ],
          ),
        ),
      ),
    );
  }
}
