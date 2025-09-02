import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'constants.dart';

class ExtractedDataPage extends StatefulWidget {
  final String uploadedImageId;
  final Map<String, dynamic> extractedText;
  final List<dynamic> tableData;
  final String userId;
  final String fileName;

  const ExtractedDataPage({
    super.key,
    required this.uploadedImageId,
    required this.extractedText,
    required this.tableData,
    required this.userId,
    required this.fileName,
  });

  @override
  State<ExtractedDataPage> createState() => _ExtractedDataPageState();
}

class _ExtractedDataPageState extends State<ExtractedDataPage> {
  bool isSubmitting = false;
  late Map<String, TextEditingController> extractedTextControllers;
  late List<Map<String, TextEditingController>> tableDataControllers;

  @override
  void initState() {
    super.initState();

    extractedTextControllers = {
      for (var entry in widget.extractedText.entries)
        entry.key: TextEditingController(text: entry.value?.toString() ?? "")
    };

    tableDataControllers =
        widget.tableData.map<Map<String, TextEditingController>>((row) {
      if (row is Map<String, dynamic>) {
        return {
          for (var entry in row.entries)
            entry.key:
                TextEditingController(text: entry.value?.toString() ?? "")
        };
      }
      return {};
    }).toList();
  }

  @override
  void dispose() {
    for (var controller in extractedTextControllers.values) {
      controller.dispose();
    }
    for (var rowControllers in tableDataControllers) {
      for (var controller in rowControllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> submitExtractedData() async {
    setState(() => isSubmitting = true);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You are not logged in")),
      );
      setState(() => isSubmitting = false);
      return;
    }

    final updatedExtractedText = {
      for (var entry in extractedTextControllers.entries)
        entry.key:
            entry.value.text.trim().isEmpty ? null : entry.value.text.trim()
    };

    final updatedTableData =
        tableDataControllers.map<Map<String, dynamic>>((row) {
      return {
        for (var entry in row.entries)
          entry.key:
              entry.value.text.trim().isEmpty ? null : entry.value.text.trim()
      };
    }).toList();

    final body = {
      "uploaded_image_id": widget.uploadedImageId,
      "extracted_data": {
        "extracted_text": updatedExtractedText,
        "table_data": updatedTableData,
      }
    };

    final alertsUrl = "$baseUrl/alerts/";
    String now = DateTime.now().toIso8601String();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/submitExtractedData/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      bool success = response.statusCode == 200;

      await _sendAlert(
        alertsUrl,
        widget.userId,
        widget.fileName,
        now,
        success ? 'success' : 'fail',
        success ? 'Data submitted successfully' : 'Data submission failed',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success
              ? "Data submitted successfully!"
              : "Failed to submit data"),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );

      if (success) {
        Navigator.pop(context);
      }
    } catch (e) {
      await _sendAlert(
        alertsUrl,
        widget.userId,
        widget.fileName,
        now,
        'fail',
        'Data submission failed due to error: $e',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error submitting data: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isSubmitting = false);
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

  Widget buildEditableField(String key, TextEditingController controller) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                key,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Extracted Data", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Extracted Fields:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            ...extractedTextControllers.entries.map(
              (e) => buildEditableField(e.key, e.value),
            ),
            const SizedBox(height: 24),
            const Text(
              "Table Data:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            if (tableDataControllers.isEmpty)
              const Text(
                "No table data found.",
                style: TextStyle(color: Colors.black54),
              )
            else
              ...tableDataControllers.asMap().entries.map(
                (entry) {
                  final idx = entry.key + 1;
                  final rowControllers = entry.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          "Item $idx",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      ...rowControllers.entries.map(
                        (e) => buildEditableField(e.key, e.value),
                      ),
                    ],
                  );
                },
              ).toList(),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitExtractedData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF738678),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Submit",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
