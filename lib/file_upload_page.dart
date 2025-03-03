import 'package:flutter/material.dart';
import 'pages/file_upload.dart';
import 'pages/alerts.dart';
import 'pages/user_profile.dart';
import 'pages/logout.dart';
import 'pages/settings.dart';
import 'package:iconsax/iconsax.dart';

class FileUploadPage extends StatefulWidget {
  const FileUploadPage({super.key});

  @override
  State<FileUploadPage> createState() => _FileUploadPageState();
}

class _FileUploadPageState extends State<FileUploadPage> {
  int _selectedIndex = 2; // Default to "Upload" tab

  final List<Widget> _pages = [
    const UserProfilePage(),
    const AlertsPage(),
    const UploadPage(),
    const SettingsPage(),
    const LogoutPage(),  // Treat LogoutPage like a normal page
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;  // No navigation - just switch page
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 66, 69, 56),
        unselectedItemColor: const Color.fromARGB(255, 162, 161, 161),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Iconsax.user),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.notification),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.document_upload),
            label: 'Upload',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.setting_2),
            label: 'Settings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Iconsax.logout),
            label: 'Logout',
          ),
        ],
      ),
    );
  }
}
