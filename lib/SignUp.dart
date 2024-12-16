import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'DatabaseClass.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

class UserFormPage extends StatefulWidget {
  @override
  _UserFormPageState createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance; // Firebase Auth Instance
  final DatabaseClass databaseee = DatabaseClass();
  String? encodedImage;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController preferencesController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  File? selectedImage;

  Future<String> encodeImageToBase64(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return base64Encode(bytes);
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final File imageFile = File(image.path);
      String base64Image = await encodeImageToBase64(imageFile);

      setState(() {
        selectedImage = imageFile;
        encodedImage = base64Image;
      });
    }
  }

  void signUp() async {
    String name = nameController.text.trim();
    String preferences = preferencesController.text.trim();
    String email = emailController.text.trim();
    String phone = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (name.isNotEmpty &&
        preferences.isNotEmpty &&
        phone.isNotEmpty &&
        password.isNotEmpty &&
        email.isNotEmpty &&
        encodedImage != null) {
      try {
        // Create user in Firebase Auth
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        String firebaseUID = userCredential.user!.uid; // Firebase UID
        int hashedID = firebaseUID.hashCode; // Convert UID to integer hash code

        // Insert the user data into the local database
        int id = await databaseee.insertDataa(
          firebaseUID: hashedID,
          name: name,
          preferences: preferences,
          phone: phone,
          encodedImage: encodedImage!,
        );

        if (id > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("User added successfully with Firebase ID Hash $hashedID")),
          );
          clearFields();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to add user")));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sign-Up Error: $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields, including a photo, are required")));
    }
  }

  void clearFields() {
    nameController.clear();
    preferencesController.clear();
    phoneController.clear();
    passwordController.clear();
    emailController.clear();
    setState(() {
      selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sign-Up"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: preferencesController,
                decoration: InputDecoration(labelText: "Preferences"),
              ),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Phone Number"),
                keyboardType: TextInputType.phone,
              ),TextField(
                controller: emailController,
                decoration: InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: passwordController,
                decoration: InputDecoration(labelText: "Password"),
                obscureText: true,
              ),
              SizedBox(height: 20),
              selectedImage != null
                  ? Image.file(selectedImage!, height: 100, width: 100, fit: BoxFit.cover)
                  : Container(
                height: 100,
                width: 100,
                color: Colors.grey,
                child: Icon(Icons.photo, size: 50),
              ),
              TextButton.icon(
                onPressed: pickImage,
                icon: Icon(Icons.image),
                label: Text("Choose Photo"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: signUp,
                child: Text("Sign Up"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
