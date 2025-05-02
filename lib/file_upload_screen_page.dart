import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert'; // For Base64 encoding
import 'dart:io'; // For File operations
import 'package:http/http.dart' as http; // For HTTP requests
import 'package:mobile_frontend/constants.dart';

class FileUploadScreen extends StatefulWidget {
  @override
  _FileUploadScreenState createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  String? _filePath;

  Future<String> fileToBase64(String path) async {
    File file = File(path);
    List<int> fileBytes = await file.readAsBytes();
    return base64Encode(fileBytes);
  }

  Future<void> _pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();

      if (result != null && result.files.single.path != null) {
        setState(() {
          _filePath = result.files.single.path;
        });
      } else {
        print("No file selected.");
      }
    } catch (e) {
      print("Error picking file: $e");
    }
  }

  Future<void> uploadFile(BuildContext context) async {
    try {
      if (_filePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No file selected.')),
        );
        return;
      }

      String base64File = await fileToBase64(_filePath!);
      final uploadUrl = "$baseUrl/uploadFile/"; // Replace with your server URL

      print("Base64 File: $base64File"); // Print the Base64 string

      var response = await http.post(
        Uri.parse(uploadUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'fileString': base64File,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File uploaded successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload file!')),
        );
      }
      print("Testing: " + _filePath!);
    } catch (e) {
      print("Upload error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading file: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text(
          'Choose your File',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => {_pickFile()},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.attach_file,
                    size: 25, color: Colors.white), // Add your preferred icon
                label: const Text(
                  'Choose a File',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 20),
            if (_filePath != null) ...[
              Text("Selected File: $_filePath"),
              SizedBox(height: 20),
              SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => {uploadFile(context)},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.upload,
                      size: 25, color: Colors.white), // Use any icon you want
                  label: const Text(
                    'Upload',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
