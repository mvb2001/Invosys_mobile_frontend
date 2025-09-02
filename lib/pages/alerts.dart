import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile_frontend/constants.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({Key? key}) : super(key: key);

  @override
  State<AlertsPage> createState() => AlertsPageState();
}

class AlertsPageState extends State<AlertsPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _alerts = [];
  String? _selectedAlertId;

  int _currentPage = 0;
  final int _pageSize = 10;

  List<Map<String, dynamic>> get _pagedAlerts {
    final start = _currentPage * _pageSize;
    final end = (_currentPage + 1) * _pageSize;
    return _alerts.sublist(start, end > _alerts.length ? _alerts.length : end);
  }

  @override
  void initState() {
    super.initState();
    loadAlerts();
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
        debugPrint("Failed to fetch user info: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching user info: $e");
    }

    return null;
  }

  Future<void> loadAlerts() async {
    setState(() {
      _isLoading = true;
    });

    final userId = await fetchCurrentUserId();
    if (userId == null) {
      setState(() {
        _isLoading = false;
        _alerts.clear();
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You are not logged in")),
      );
      setState(() {
        _isLoading = false;
        _alerts.clear();
      });
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/alerts/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _alerts = data.cast<Map<String, dynamic>>();
          _currentPage = 0;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _alerts.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to load alerts: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading alerts: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> deleteAlert(String alertId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You are not logged in")),
      );
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/alerts/$alertId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Alert deleted successfully")),
        );
        setState(() {
          _selectedAlertId = null;
        });
        loadAlerts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete alert: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting alert: $e")),
      );
    }
  }

  Future<void> deleteAllAlerts() async {
    final userId = await fetchCurrentUserId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You are not logged in")),
      );
      return;
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/alerts/user/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All alerts deleted successfully")),
        );
        setState(() {
          _selectedAlertId = null;
        });
        loadAlerts();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to delete all alerts: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting all alerts: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text('Alerts', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: () => loadAlerts(),
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.white),
            tooltip: 'Delete All',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Confirm Delete"),
                  content: const Text("Are you sure you want to delete all alerts?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        deleteAllAlerts();
                      },
                      child: const Text("Delete", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(
                  child: Text(
                    'No alerts yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _pagedAlerts.length,
                        itemBuilder: (context, index) {
                          final alert = _pagedAlerts[index];

                          final dateTimeStr = alert['dateTime'] ?? '';
                          DateTime? timestamp;

                          try {
                            timestamp = dateTimeStr.isNotEmpty
                                ? DateTime.parse(dateTimeStr)
                                : null;
                          } catch (_) {
                            timestamp = null;
                          }

                          final status = alert['status'] ?? 'unknown';
                          final message = alert['message'] ?? 'No details';
                          final fileName = alert['fileName'] ?? 'Unknown file';
                          final alertId = alert['alertId'] ?? '';

                          String dateAndTime = 'No timestamp available';
                          if (timestamp != null) {
                            final dateStr =
                                '${timestamp.year.toString().padLeft(4, '0')}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
                            final timeStr =
                                '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
                            dateAndTime = 'Date: $dateStr   Time: $timeStr';
                          }

                          final isSelected = _selectedAlertId == alertId;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedAlertId = isSelected ? null : alertId;
                              });
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: ListTile(
                                leading: Icon(
                                  status == 'success' ? Icons.check_circle : Icons.error,
                                  color: status == 'success' ? Colors.green : Colors.red,
                                ),
                                title: Text(message),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("File: $fileName"),
                                    Text(dateAndTime),
                                    if (isSelected)
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton.icon(
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text("Confirm Delete"),
                                                content: const Text("Are you sure you want to delete this alert?"),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.pop(context),
                                                    child: const Text("Cancel"),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                      deleteAlert(alertId);
                                                    },
                                                    child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                          label: const Text("Delete", style: TextStyle(color: Colors.red)),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.arrow_back, color: Color.fromARGB(255, 87, 90, 73)),
                            label: const Text(
                              "Previous",
                              style: TextStyle(
                                color: Color.fromARGB(255, 87, 90, 73),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(120, 48), 
                            ),
                            onPressed: _currentPage > 0
                                ? () => setState(() => _currentPage--)
                                : null,
                          ),
                          SizedBox(
                            height: 48, 
                            child: Center(
                              child: Text(
                                "Page ${_currentPage + 1}",
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.arrow_forward, color: Color.fromARGB(255, 87, 90, 73)),
                            label: const Text(
                              "Next",
                              style: TextStyle(
                                color: Color.fromARGB(255, 87, 90, 73),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(120, 48),
                            ),
                            onPressed: (_currentPage + 1) * _pageSize < _alerts.length
                                ? () => setState(() => _currentPage++)
                                : null,
                          ),
                        ],
                      ),
                    ),

                  ],
                ),
    );
  }
}
