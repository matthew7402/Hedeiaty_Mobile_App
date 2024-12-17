import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'DatabaseClass.dart';
import 'Friend.dart';
import 'PledgedGifts.dart';

class ProfilePage extends StatefulWidget {
  ProfilePage({super.key, required this.friend});
  Friend friend;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ImagePicker _picker = ImagePicker();

  // Function to show the dialog to update user information
  void _showEditDialog() {
    TextEditingController nameController = TextEditingController(text: widget.friend.name);
    TextEditingController phoneController = TextEditingController(text: widget.friend.phone);
    //TextEditingController emailController = TextEditingController(text: widget.friend.email);
    TextEditingController preferencesController = TextEditingController(text: widget.friend.preferences);
    //TextEditingController passwordController = TextEditingController(text: widget.friend.password);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Profile Information'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name field
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                  ),
                ),
                SizedBox(height: 10),
                // Phone field
                TextField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                  ),
                ),
                SizedBox(height: 10),
                // Email field
                /*TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                  ),
                ),*/
                SizedBox(height: 10),
                // Preferences field
                TextField(
                  controller: preferencesController,
                  decoration: InputDecoration(
                    labelText: 'Preferences',
                  ),
                ),
                SizedBox(height: 10),
                // Password field
                /*TextField(
                  controller: passwordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                  ),
                  obscureText: true, // Mask the password
                ),*/
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // Update the friend object with new values
                setState(() {
                  widget.friend.name = nameController.text;
                  widget.friend.phone = phoneController.text;
                  //widget.friend.email = emailController.text;
                  widget.friend.preferences = preferencesController.text;
                  //widget.friend.password = passwordController.text;
                });

                // Call the updateUser function to update the database
                await widget.friend.updateUser();

                // Close the dialog
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Function to pick an image from the gallery
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      // Convert the picked image to base64 encoding and update the friend object
      final imageBytes = await pickedFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      setState(() {
        widget.friend.encodedImage = base64Image; // Update the image in the friend object
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Profile Page",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.lightBlue,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 150.0,
                  backgroundImage: MemoryImage(base64Decode(widget.friend.encodedImage)),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: Icon(Icons.camera, size: 40),
                  onPressed: () {
                    // Pick image from gallery when the camera icon is pressed
                    _pickImage();
                  },
                ),
                IconButton(
                  icon: Icon(Icons.edit, size: 40),
                  onPressed: () {
                    // Show dialog for editing user information
                    _showEditDialog();
                  },
                ),
              ],
            ),
            Divider(),
            Container(
              padding: EdgeInsets.all(16.0),
              width: 350,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.blueAccent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Personal Information',
                        style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        onPressed: () {
                          // Show dialog for editing user information
                          _showEditDialog();
                        },
                        icon: Icon(Icons.edit, size: 40),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.0),
                  Row(
                    children: [
                      Text(
                        'Name: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.friend.name,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Phone Number: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.friend.phone,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    /*children: [
                      Text(
                        'Email: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.friend.email,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],*/
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        'Preferences: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.friend.preferences,
                        style: TextStyle(color: Colors.black),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      /*Text(
                        'Password: ',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        widget.friend.password,
                        style: TextStyle(color: Colors.black),
                      ),*/
                    ],
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to Events Page
                    },
                    child: Text('Events'),
                  ),
                ),
                SizedBox(width: 10),
                Flexible(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Pledgedgifts(friend: widget.friend),
                        ),
                      );
                      // Handle Pledged Gifts
                    },
                    child: Text('Pledged Gifts'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
