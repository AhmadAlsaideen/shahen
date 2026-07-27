import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';  // Import Firebase Authentication
import 'package:shahen/main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Login function with Firebase
  void login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'يرجى ملء جميع الحقول' : 'Please fill all fields')),
      );
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'البريد الإلكتروني غير صالح' : 'Invalid email format')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : 'Password must be at least 6 characters')),
      );
      return;
    }

    try {
      // Attempt to log in with Firebase Authentication
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // If login is successful, navigate to the correct home page (Driver or Shipper)
      if (userCredential.user != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isArabicNotifier.value ? 'تم تسجيل الدخول بنجاح!' : 'Login successful!')),
        );

        // After authentication, check account type (Driver or Shipper)
        String userType = await _getUserType(userCredential.user!.uid);

        if (userType == 'driver') {
          Navigator.pushReplacementNamed(context, '/driverHome');
        } else if (userType == 'shipper') {
          Navigator.pushReplacementNamed(context, '/shipperHome');
        } else {
          // Handle case when the account type is not recognized
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(isArabicNotifier.value ? 'نوع الحساب غير معروف' : 'Account type not found')),
          );
        }
      }
    } catch (e) {
      // Display error message if login fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'فشل في تسجيل الدخول' : 'Login failed')),
      );
    }
  }

  // Fetch user type from Firestore (check if the user is in the 'drivers' or 'user_shipper' collection)
  Future<String> _getUserType(String uid) async {
    try {
      // First check if the user is a driver in the 'drivers' collection
      DocumentSnapshot driverDoc = await FirebaseFirestore.instance.collection('drivers').doc(uid).get();
      if (driverDoc.exists) {
        return 'driver';
      }

      // If not found in 'drivers', check the 'user_shipper' collection
      DocumentSnapshot shipperDoc = await FirebaseFirestore.instance.collection('user_shipper').doc(uid).get();
      if (shipperDoc.exists) {
        return 'shipper';
      }

      // Default return if the account type is not found
      return 'unknown';
    } catch (e) {
      print("Error fetching user type: $e");
      return 'unknown'; // Default to 'unknown' in case of error
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                isArabic ? 'تسجيل الدخول' : 'Log In',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w300,
                ),
              ),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 2, 36, 68), // Dark blue
              actions: [
                IconButton(
                  icon: const Icon(Icons.language, color: Color.fromARGB(255, 212, 175, 55)),
                  onPressed: () => isArabicNotifier.value = !isArabicNotifier.value,
                  tooltip: isArabic ? 'English' : 'العربية',
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Centered image/logo at the top
                      Container(
                        margin: const EdgeInsets.only(top: 20.0, bottom: 20.0),
                        child: Image.asset(
                          'assets/pictures/banner.PNG',
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Welcome text with dynamic alignment
                      Container(
                        alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
                        child: Text(
                          isArabic
                              ? 'مرحبًا! يرجى تسجيل الدخول'
                              : 'Welcome! Please log in',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 2, 36, 68), // Dark blue
                          ),
                        ),
                      ),
                      const SizedBox(height: 40.0),
                      // Email field
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color.fromARGB(255, 212, 175, 55)), // Gold
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          labelStyle: TextStyle(color: Color.fromARGB(255, 2, 36, 68)), // Dark blue
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      const SizedBox(height: 20.0),
                      // Password field
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'كلمة المرور' : 'Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Color.fromARGB(255, 212, 175, 55)), // Gold
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          labelStyle: TextStyle(color: Color.fromARGB(255, 2, 36, 68)), // Dark blue
                        ),
                        obscureText: true,
                        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      const SizedBox(height: 40.0),
                      // Centered login button
                      ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 50),
                          backgroundColor: Color.fromARGB(255, 212, 175, 55), // Gold
                          foregroundColor: Color.fromARGB(255, 2, 36, 68), // Dark blue
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: Text(
                          isArabic ? 'تسجيل الدخول' : 'Log In',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      // Functional text to navigate to signup
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/signup');
                        },
                        child: Text(
                          isArabic
                              ? 'ليس لديك حساب؟ أنشئ حساب'
                              : "Don't have an account? Sign up",
                          style: TextStyle(
                            color: Color.fromARGB(255, 212, 175, 55), // Gold
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                          ),
                          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
