import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'edit_profile_page.dart';
import 'package:mobile_frontend/constants.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  File? _imageFile;
  String? _base64Image;
  bool _showChangeText = false;

  // User details
  String firstName = "Mithila";
  String lastName = "Wickramatunge";
  String age = "23";
  String city = "Colombo";
  String phoneNumber = "+94718657036";

  // Function to pick an image and upload it
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64String = base64Encode(imageBytes);

      setState(() {
        _imageFile = imageFile;
        _base64Image = base64String;
        _showChangeText = false;
      });

      // Upload the image to the backend
      updateProfilePicture(context);
    } else {
      setState(() {
        _showChangeText = false;
      });
    }
  }

  // Function to upload image
  Future<void> updateProfilePicture(BuildContext context) async {
    final uploadUrl = "$base64Url/updateProfilePicture"; // Replace with your server URL
    if (_base64Image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No image selected!')),
      );
      return;
    }

    try {
      var response = await http.post(
        Uri.parse(
            uploadUrl,
        ),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'picture': _base64Image,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile Picture Saved!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload image!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading image: $e')),
      );
    }
  }

  // Function to show bottom sheet for selecting image source
  void _showImagePicker() {
    setState(() {
      _showChangeText = true;
    });

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blue),
                title: const Text("Open Camera"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.image, color: Colors.green),
                title: const Text("Choose from Files"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      setState(() {
        _showChangeText = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "Hello! $firstName",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Profile Avatar with Name and Role
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _showImagePicker,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: _imageFile != null
                            ? FileImage(_imageFile!) as ImageProvider
                            : const AssetImage(
                                'assets/images/f207b918-a294-48ab-8ed8-5907199571c3.jpg'),
                      ),

                      // Online Indicator (Green Dot)
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 6,
                            backgroundColor: Colors.green,
                          ),
                        ),
                      ),

                      // "Change" Overlay Text - visible only when the user taps the avatar
                      if (_showChangeText)
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              "Change",
                              style:
                                  TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Text(
              "$firstName $lastName",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Senior Supervisor",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Profile Information
            _buildProfileInfoRow("Joined", "June 16th, 2022"),
            _buildProfileInfoRow("City", city),
            _buildProfileInfoRow("Country", "Sri Lanka"),
            _buildProfileInfoRow("Age", age),
            _buildProfileInfoRow("Phone", phoneNumber),
            const Spacer(),

            // Edit Button
            SizedBox(
              width: 120,
              height: 45,
              child: ElevatedButton(
                onPressed: () async {
                  // Navigate to EditProfilePage and wait for the result
                  final updatedData = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfilePage(
                        firstName: firstName,
                        lastName: lastName,
                        age: age,
                        city: city,
                        phoneNumber: phoneNumber,
                      ),
                    ),
                  );

                  // Update the user details if data is returned
                  if (updatedData != null) {
                    setState(() {
                      firstName = updatedData['firstName'];
                      lastName = updatedData['lastName'];
                      age = updatedData['age'];
                      city = updatedData['city'];
                      phoneNumber = updatedData['phoneNumber'];
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF738678),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Edit",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
