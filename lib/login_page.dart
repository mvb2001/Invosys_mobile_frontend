import 'package:flutter/material.dart';
import 'package:mobile_frontend/bottom_nav_bar.dart'; // Custom Bottom Navigation Bar
import 'package:dio/dio.dart'; // HTTP client for API calls
import 'package:mobile_frontend/constants.dart'; // Your constants file (likely contains baseUrl)
import 'package:shared_preferences/shared_preferences.dart'; // For storing user data like tokens

// LoginPage widget (Stateful because UI updates on login state)
class LoginPage extends StatefulWidget {
  final bool showLogoutMessage;

  // Constructor, allows optional display of logout message
  const LoginPage({super.key, this.showLogoutMessage = false});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers for text input fields
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Login API endpoint
  final loginUrl = "$baseUrl/login";

  // Flag to toggle password visibility
  bool _obscurePassword = true;

  // Dio instance for making HTTP requests
  final Dio dio = Dio()
    ..options = BaseOptions(
      connectTimeout: const Duration(seconds: 10), // Timeout for connection
      receiveTimeout: const Duration(seconds: 10), // Timeout for receiving data
    );

  @override
  void initState() {
    super.initState();

    // Show a message if the user has logged out (only after UI is built)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.showLogoutMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You\'ve been logged out successfully!'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      }
    });
  }

  // Method to handle login logic
  Future<bool> _login() async {
    try {
      // Sending POST request with username and password
      var response = await dio.post(
        loginUrl,
        data: {
          'username': usernameController.text,
          'password': passwordController.text,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          validateStatus: (status) => status! < 500, // Accepts all 2xx-4xx
        ),
      );

      // If successful login
      if (response.statusCode == 200) {
        final accessToken = response.data['access_token'];

        // Store token locally using SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', accessToken);
        

        print('Login successful');
        return true;
      } else {
        // Login failed
        print('Login failed with status code: ${response.statusCode}');
        print('Response data: ${response.data}');
        return false;
      }
    } on DioException catch (e) {
      // Handling Dio-specific exceptions
      if (e.type == DioExceptionType.connectionTimeout) {
        print('Connection timeout. Please check your network.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        print('Receive timeout. Server is taking too long to respond.');
      } else {
        print('Error during login: $e');
      }
      return false;
    } catch (e) {
      // Fallback for any unexpected errors
      print('Unexpected error: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset:
          false, // Prevent UI from resizing when keyboard appears
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 87, 90, 73),
        title: const Text(
          'Login',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 140), // Spacer
              const Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Login to access your account',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),

              // Login Form
              Form(
                child: Column(
                  children: [
                    // Username Field
                    SizedBox(
                      width: 300,
                      child: TextFormField(
                        controller: usernameController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          hintText: 'Enter your username',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Password Field
                    SizedBox(
                      width: 300,
                      child: TextFormField(
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: _obscurePassword, // Hides password
                        decoration: InputDecoration(
                          labelText: 'Password',
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              // Toggle password visibility
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    // "Forgot Password?" link
                    Padding(
                      padding: const EdgeInsets.only(right: 20),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Forgot Password clicked'),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20),

                    // Login Button
                    SizedBox(
                      width: 200,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          bool loginSuccess = await _login();
                          if (loginSuccess) {
                            // Navigate to BottomNavBar screen on success
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const BottomNavBar(),
                              ),
                            );
                          } else {
                            // Show error message if login fails
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Login failed. Please check your credentials.'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 58, 60, 49),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 140), // Spacer

                    // Footer
                    const Text(
                      'Powered By:',
                      style: TextStyle(color: Colors.black, fontSize: 12),
                    ),
                    const Text(
                      'Hello World',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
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
