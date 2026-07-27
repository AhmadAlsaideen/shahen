import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shahen/main.dart';

class ShipperSignupPage extends StatefulWidget {
  const ShipperSignupPage({super.key});

  @override
  State<ShipperSignupPage> createState() => _ShipperSignupPageState();
}

class _ShipperSignupPageState extends State<ShipperSignupPage> {
  final _areaController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();
  final _idNumberController = TextEditingController();
  
  String? fullName, email, password, phone;
  String? _selectedGovernate = 'Amman';
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      setState(() {
        fullName = args['fullName'];
        email = args['email'];
        password = args['password'];
        phone = args['phone'];
      });
    }
  }

  // Complete Shipper Signup and store additional data in Firestore
  void completeShipperSignup() async {
    final idNumber = _idNumberController.text.trim();
    final area = _areaController.text.trim();
    final street = _streetController.text.trim();
    final building = _buildingController.text.trim();

    // Validate inputs
    if (idNumber.isEmpty || idNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'رقم الهوية يجب أن يكون 10 أرقام'
                : 'ID Number must be exactly 10 digits',
          ),
        ),
      );
      return;
    }
    if (area.isEmpty || street.isEmpty || building.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'يرجى ملء جميع الحقول (المنطقة، الشارع، رقم المبنى)'
                : 'Please fill all fields (Area, Street, Building Number)',
          ),
        ),
      );
      return;
    }

    // Get current user's UID
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'لم يتم العثور على مستخدم مسجل'
                : 'No user is logged in',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Store additional information to Firestore
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      DocumentReference shipperRef = firestore.collection('user_shipper').doc(currentUser.uid);
      await shipperRef.set({
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'area': area,
        'street': street,
        'building': building,
        'governate': _selectedGovernate,
        'idNumber': idNumber,
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'تم إكمال التسجيل بنجاح!'
                : 'Shipper Signup completed!',
          ),
        ),
      );

      // Navigate to login page
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'حدث خطأ أثناء التسجيل: $e'
                : 'An error occurred during sign-up: $e',
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _areaController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    _idNumberController.dispose();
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
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/signup');
                },
              ),
              title: Text(
                isArabic ? 'تسجيل الشاحن' : 'Shipper Signup',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              actions: [
                IconButton(
                  icon: const Icon(Icons.language, color: Color.fromARGB(255, 212, 175, 55)),
                  onPressed: () {
                    isArabicNotifier.value = !isArabicNotifier.value;
                  },
                  tooltip: isArabic ? 'English' : 'العربية',
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Display full name and email
                    Text(
                      '${isArabic ? 'الاسم الكامل' : 'Full Name'}: ${fullName ?? 'N/A'}',
                      style: const TextStyle(fontSize: 16),
                      textAlign: isArabic ? TextAlign.right : TextAlign.left,
                    ),
                    Text(
                      '${isArabic ? 'البريد الإلكتروني' : 'Email'}: ${email ?? 'N/A'}',
                      style: const TextStyle(fontSize: 16),
                      textAlign: isArabic ? TextAlign.right : TextAlign.left,
                    ),
                    const SizedBox(height: 20.0),

                    // ID Number Input
                    TextField(
                      controller: _idNumberController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'رقم الهوية' : 'ID Number',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 212, 175, 55)),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 10, // Added to match DriverSignupPage
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),

                    // Dropdown for selecting the governate
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedGovernate,
                        isExpanded: true,
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedGovernate = newValue!;
                          });
                        },
                        items: ['Amman', 'Irbid', 'Zarqa', 'Aqaba'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Area Input
                    TextField(
                      controller: _areaController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'المنطقة' : 'Area of Residence',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 212, 175, 55)),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),

                    // Street Input
                    TextField(
                      controller: _streetController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'اسم الشارع' : 'Street',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 212, 175, 55)),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),

                    // Building Input
                    TextField(
                      controller: _buildingController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'رقم المبنى' : 'Building Number',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Color.fromARGB(255, 212, 175, 55)),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      keyboardType: TextInputType.number,
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),

                    // Complete Signup Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : completeShipperSignup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 212, 175, 55),
                        foregroundColor: const Color.fromARGB(255, 48, 25, 52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(isArabic ? 'إكمال التسجيل' : 'Complete Signup'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}