import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:dotted_border/dotted_border.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_frontend/constants.dart';
import './../file_upload_screen_page.dart';
import 'package:mobile_frontend/extracted_data_page.dart';

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  File? _imageFile;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      //maxWidth: 800,
      //maxHeight: 800,
      //imageQuality: 60,
    );

    if (pickedFile == null) {
      debugPrint("No image captured.");
      return;
    }

    setState(() {
      _isLoading = true;
      _imageFile = File(pickedFile.path);
    });

    final userId = await _getCurrentUserId();
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final responseData = await _uploadFile(_imageFile!.path, userId);

    if (responseData != null) {
      final extracted = responseData['extracted_data'];

      if (extracted == null) {
        _showSnackBar("Extraction failed", success: false);
      } else {
        _showSnackBar("Data extracted successfully", success: true);

        final uploadedImageId = responseData['uploaded_image_id'] ?? '';
        final extractedText = Map<String, dynamic>.from(
            extracted['extracted_text'] ?? {});
        final tableData = List<Map<String, dynamic>>.from(
            extracted['table_data'] ?? []);

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExtractedDataPage(
              uploadedImageId: uploadedImageId,
              extractedText: extractedText,
              tableData: tableData,
              userId: userId,
              fileName: pickedFile.name,
            ),
          ),
        );
      }
    } else {
      _showSnackBar("Upload failed", success: false);
    }

    setState(() => _isLoading = false);
  }

  Future<String?> _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      _showSnackBar("You are not logged in");
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/me'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['id'].toString();
      } else {
        debugPrint("Failed to fetch user info: ${response.statusCode}");
        _showSnackBar("Failed to fetch user info");
      }
    } catch (e) {
      debugPrint("Error fetching user info: $e");
      _showSnackBar("Error fetching user info");
    }

    return null;
  }

  Future<Map<String, dynamic>?> _uploadFile(String path, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      _showSnackBar("You are not logged in", success: false);
      return null;
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/uploadFile/'),
    )..files.add(await http.MultipartFile.fromPath('file', path));

    request.headers['Authorization'] = 'Bearer $token';

    final response = await request.send();

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      return jsonDecode(responseBody);
    } else {
      debugPrint("Upload failed: ${response.statusCode}");
      return null;
    }
  }

  void _showSnackBar(String message, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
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
                        MaterialPageRoute(builder: (_) => const FileUploadScreen()),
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
                  backgroundColor: _isLoading ? Colors.grey : Color(0xFF738678),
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
