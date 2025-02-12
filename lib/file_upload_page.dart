import 'package:flutter/material.dart';
import 'login_page.dart';
import 'package:dotted_border/dotted_border.dart'; // Import the dotted_border package

class FileUploadPage extends StatelessWidget {
  const FileUploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: Text(
          'File Upload',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 100),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Text(
                    'Upload your file',
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'You can upload an existing file or new Image',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 75),
                  // Replace the Container with DottedBorder
                  DottedBorder(
                    color: Colors.grey, // Dotted border color
                    dashPattern: [8, 4], // Dash pattern (8 pixels dash, 4 pixels gap)
                    strokeWidth: 1, // Border width
                    borderType: BorderType.RRect, // Rounded rectangle border
                    radius: Radius.circular(10), // Border radius
                    child: Container(
                      padding: EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 244, 244, 244),
                        borderRadius: BorderRadius.circular(10), // Match the border radius
                      ),
                      child: Column(
                        children: [
                          Container(
                            child: Image(
                              image: AssetImage('assets/images/file_upload_icon.png'),
                              width: 50,
                              height: 50,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Upload new File',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Or',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: 200,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade700, // Button color
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10), // Rounded corners
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => LoginPage()),
                        );
                      },
                      icon: Icon(Icons.camera_alt, size: 20, color: Colors.white), // Camera icon
                      label: Text('Camera', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}