import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:dotted_border/dotted_border.dart';
import 'take_picture_screen.dart';
import 'image_upload_page.dart';
import 'file_upload_screen_page.dart';
import 'login_page.dart';

class FileUploadPage extends StatelessWidget {
  const FileUploadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text(
          'File Upload',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Upload your file',
              style: TextStyle(
                fontSize: 24,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'You can upload an existing file or a new Image',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 50),

            // Dotted Border with Gesture Detector
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FileUploadScreen()),
                );
              }, // Calls the upload function on tap
              child: DottedBorder(
                color: Colors.grey,
                dashPattern: [8, 4],
                strokeWidth: 1,
                borderType: BorderType.RRect,
                radius: const Radius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 244, 244, 244),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/file_upload_icon.png',
                        width: 50,
                        height: 50,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Upload new File',
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
            const Text(
              'Or',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 10),

            // Camera Button
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  // Get the available cameras
                  final cameras = await availableCameras();

                  // Ensure at least one camera is available
                  if (cameras.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TakePictureScreen(camera: cameras.first),
                      ),
                    );
                  } else {
                    print("No cameras available");
                  }
                },
                icon: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                label: const Text('Camera', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
