import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'constants.dart';
import 'extracted_data_page.dart';

class FileUploadScreen extends StatefulWidget {
  const FileUploadScreen({super.key});

  @override
  State<FileUploadScreen> createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  String? filePath;
  String? fileName;
  bool isLoading = false;

  Future<void> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg'],
      );

      if (result?.files.single.path != null) {
        setState(() {
          filePath = result!.files.single.path!;
          fileName = result.files.single.name;
        });
      } else {
        debugPrint("No file selected.");
      }
    } catch (e) {
      debugPrint("Error picking file: $e");
    }
  }

  Future<String?> getCurrentUserId() async {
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

  Future<void> uploadSelectedFile() async {
    if (filePath == null) {
      _showSnackBar("No file selected");
      return;
    }

    final userId = await getCurrentUserId();
    if (userId == null) return;

    setState(() => isLoading = true);

    final alertsUrl = "$baseUrl/alerts/";
    String now = DateTime.now().toIso8601String();

    try {
      final responseData = await _uploadFile(filePath!);

      debugPrint("Response data: $responseData");

      if (responseData != null) {
        final extracted = responseData['extracted_data'];

        final uploadedImageId = responseData['uploaded_image_id'] ?? '';
        final extractedText =
            Map<String, dynamic>.from(extracted['extracted_text'] ?? {});
        final tableData =
            List<Map<String, dynamic>>.from(extracted['table_data'] ?? []);

        // Pass userId and fileName to ExtractedDataPage now
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExtractedDataPage(
              uploadedImageId: uploadedImageId,
              extractedText: extractedText,
              tableData: tableData,
              userId: userId,
              fileName: fileName ?? 'unknown',
            ),
          ),
        );
      } else {
        _showSnackBar("Upload failed", success: false);

        // Send upload fail alert
        await _sendAlert(
          alertsUrl,
          userId,
          fileName ?? 'unknown',
          now,
          'fail',
          'File upload failed',
        );
      }
    } catch (e) {
      debugPrint("Upload error: $e");
      _showSnackBar("Error uploading file: $e", success: false);

      // Send fail alert with error message
      await _sendAlert(
        alertsUrl,
        userId,
        fileName ?? 'unknown',
        now,
        'fail',
        'File upload failed due to error: $e',
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _sendAlert(String url, String userId, String fileName,
      String dateTime, String status, String message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token') ?? '';
      final String alertId = '';

      await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': userId,
          'alertId': alertId,
          'fileName': fileName,
          'dateTime': dateTime,
          'status': status,
          'message': message,
        }),
      );
    } catch (e) {
      debugPrint('Failed to send alert: $e');
    }
  }

  Future<Map<String, dynamic>?> _uploadFile(String path) async {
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
        title: const Text('Choose your File',
            style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: isLoading ? null : pickFile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF738678),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  minimumSize: const Size(200, 50),
                ),
                icon: const Icon(Icons.attach_file,
                    color: Colors.white, size: 26),
                label: const Text('Choose a File',
                    style: TextStyle(color: Colors.white, fontSize: 20)),
              ),
              const SizedBox(height: 20),
              if (fileName != null) ...[
                Text("Selected File: $fileName"),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: isLoading ? null : uploadSelectedFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF738678),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    minimumSize: const Size(200, 50),
                  ),
                  icon: const Icon(Icons.upload, color: Colors.white, size: 26),
                  label: const Text('Upload',
                      style: TextStyle(color: Colors.white, fontSize: 20)),
                ),
              ],
              if (isLoading) ...[
                const SizedBox(height: 30),
                const CircularProgressIndicator(),
                const SizedBox(height: 10),
                const Text('Uploading file...',
                    style: TextStyle(color: Colors.grey)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
