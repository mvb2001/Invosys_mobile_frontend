import 'package:flutter/material.dart';
import 'package:mobile_frontend/file_upload_screen_page.dart';
import 'pages/file_upload.dart';
import 'pages/alerts.dart';
import 'pages/user_profile.dart';
import 'pages/logout.dart';
import 'pages/settings.dart';
import 'package:iconsax/iconsax.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 2;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    // Initialize pages here with the key for AlertsPage
    _pages = [
      const UserProfilePage(),
      const AlertsPage(),
      const UploadPage(),
      const SettingsPage(),
      const LogoutPage(),
      const FileUploadScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaleFactor: 1.1),
        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 48, 50, 41),
        unselectedItemColor: const Color.fromARGB(255, 162, 161, 161),
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedFontSize: 15,
        unselectedFontSize: 13,
        iconSize: 28,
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
