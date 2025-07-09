import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dotted_border/dotted_border.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_frontend/constants.dart';
import './../file_upload_screen_page.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  File? _imageFile;
  String? _base64Image;
  String? _fileName;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _isLoading = true;
      });

      final imageFile = File(pickedFile.path);
      final imageBytes = await imageFile.readAsBytes();
      final base64String = base64Encode(imageBytes);

      setState(() {
        _imageFile = imageFile;
        _base64Image = base64String;
        _fileName = pickedFile.name;
      });

      await uploadImage();

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<String?> fetchCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You are not logged in")),
      );
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        return userData['id'].toString();
      } else {
        print("Failed to fetch user info: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching user info: $e");
    }

    return null;
  }

  Future<void> uploadImage() async {
    if (_base64Image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No image selected!')),
      );
      return;
    }

    final userId = await fetchCurrentUserId();

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not get user ID')),
      );
      return;
    }

    final uploadUrl = "$baseUrl/uploadImage/";
    final alertsUrl = "$baseUrl/alerts/";

    String now = DateTime.now().toIso8601String();
    String status = 'fail';

    try {
      final response = await http.post(
        Uri.parse(uploadUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'imgFile': _base64Image
        }),
      );

      if (response.statusCode == 200) {
        status = 'success';
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Image uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        print("Server responded with ${response.statusCode}: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }

      await http.post(
        Uri.parse(alertsUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'fileName': _fileName,
          'dateTime': now,
          'status': status,
          'message': status == 'success'
              ? 'File uploaded successfully'
              : 'File upload failed',
        }),
      );

    } catch (e) {
      print("Upload error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading image: $e'),
          backgroundColor: Colors.red,
        ),
      );

      final userId = await fetchCurrentUserId();
      if (userId != null) {
        await http.post(
          Uri.parse("$baseUrl/alerts/"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'userId': userId,
            'fileName': _fileName,
            'dateTime': DateTime.now().toIso8601String(),
            'status': 'fail',
            'message': 'File upload failed due to an error: $e',
          }),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text('File Upload', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Upload your file',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const Text(
                'You can upload an existing file or a new Image',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              IgnorePointer(
                ignoring: _isLoading,
                child: Opacity(
                  opacity: _isLoading ? 0.5 : 1.0,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => FileUploadScreen()),
                      );
                    },
                    child: DottedBorder(
                      color: Colors.grey,
                      dashPattern: [8, 4],
                      strokeWidth: 1,
                      borderType: BorderType.RRect,
                      radius: const Radius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Image.asset('assets/images/file_upload_icon.png',
                                width: 40, height: 40, color: Colors.grey),
                            const SizedBox(height: 12),
                            const Text('Upload new File',
                                style: TextStyle(fontSize: 18, fontFamily: 'nunito', color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Or',
                  style: TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed:
                    _isLoading ? null : () => _pickImage(ImageSource.camera),
                icon:
                    const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                label: const Text(
                  'Camera',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLoading ? Colors.grey : Colors.grey.shade700,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 25),
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 10),
                      Text(
                        'Image is uploading...',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
