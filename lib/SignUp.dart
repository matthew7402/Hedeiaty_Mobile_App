import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'DatabaseClass.dart';
import 'dart:convert';

class UserFormPage extends StatefulWidget {
  @override
  _UserFormPageState createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final DatabaseClass databaseee = DatabaseClass();
  String? encodedImage;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController preferencesController = TextEditingController();
  final TextEditingController phoneController = TextEditingController(); // New
  final TextEditingController passwordController = TextEditingController(); // New

  File? selectedImage; // Store the selected image file

  // Pick an image from the gallery
  Future<String> encodeImageToBase64(File imageFile) async {
    final bytes = await imageFile.readAsBytes(); // Convert image to bytes
    return base64Encode(bytes); // Encode bytes to Base64 string
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final File imageFile = File(image.path);
      String base64Image = await encodeImageToBase64(imageFile);

      setState(() {
        selectedImage = imageFile;
        encodedImage = base64Image; // Store the encoded image
      });
    }
  }

  void insertUser() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String preferences = preferencesController.text.trim();
    String phone = phoneController.text.trim();
    String password = passwordController.text.trim();

    if (name.isNotEmpty && email.isNotEmpty && preferences.isNotEmpty && phone.isNotEmpty && password.isNotEmpty && encodedImage != null) {
      // Call the insertData method from the DatabaseClass to insert the user
      int id = await databaseee.insertDataa(
        name: name,
        email: email,
        preferences: preferences,
        phone: phone,
        password: password,
        encodedImage: encodedImage!,
      );
      print("Encoded Image: $encodedImage");

      if (id > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User added successfully with ID $id")));
        clearFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to add user")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields, including a photo, are required")));
    }
  }

  void clearFields() {
    nameController.clear();
    emailController.clear();
    preferencesController.clear();
    phoneController.clear(); // New
    passwordController.clear(); // New
    setState(() {
      selectedImage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add User"),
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
                controller: emailController,
                decoration: InputDecoration(labelText: "Email"),
              ),
              TextField(
                controller: preferencesController,
                decoration: InputDecoration(labelText: "Preferences"),
              ),
              TextField(
                controller: phoneController, // New
                decoration: InputDecoration(labelText: "Phone Number"), // New
                keyboardType: TextInputType.phone, // Specific for phone numbers
              ),
              TextField(
                controller: passwordController, // New
                decoration: InputDecoration(labelText: "Password"), // New
                obscureText: true, // Hide the password input
              ),
              SizedBox(height: 20),
              selectedImage != null
                  ? Image.file(selectedImage!, height: 100, width: 100, fit: BoxFit.cover)
                  : Container(height: 100, width: 100, color: Colors.grey, child: Icon(Icons.photo, size: 50)),
              TextButton.icon(
                onPressed: pickImage,
                icon: Icon(Icons.image),
                label: Text("Choose Photo"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: insertUser,
                child: Text("Create"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
