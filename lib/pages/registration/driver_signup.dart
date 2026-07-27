import 'package:flutter/material.dart';
import 'package:shahen/main.dart'; // Import Firebase Auth
import 'dart:io';

class DriverSignupPage extends StatefulWidget {
  const DriverSignupPage({super.key});

  @override
  State<DriverSignupPage> createState() => _DriverSignupPageState();
}

class _DriverSignupPageState extends State<DriverSignupPage> 
{
  final _areaController = TextEditingController();
  final _vehicleController = TextEditingController();
  final _idNumberController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();
  final _licenseNumberController = TextEditingController();

  String? fullName, email, password, phone;
  String? _experienceYears;
  String? _selectedGovernate;

  final Map<String, String> _governorates = {
    'Amman': 'عمان',
    'Irbid': 'إربد',
    'Zarqa': 'الزرقاء',
    'Aqaba': 'العقبة',
    'Balqa': 'البلقاء',
    'Karak': 'الكرك',
    'Madaba': 'مادبا',
    'Mafraq': 'المفرق',
    'Ma\'an': 'معان',
    'Ajloun': 'عجلون',
    'Jerash': 'جرش',
    'Tafilah': 'الطفيلة'
  };

  final List<String> _experienceOptions = ['0-2', '3-5', '6-10', '10+'];

  File? _profileImage;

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

  // Complete Signup and pass data to Truck Registration Page
  void completeSignup() async {
    final idNumber = _idNumberController.text.trim();
    final street = _streetController.text.trim();
    final building = _buildingController.text.trim();
    final licenseNumber = _licenseNumberController.text.trim();

    if (idNumber.isEmpty || idNumber.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'رقم الهوية يجب أن يكون 10 أرقام' : 'ID Number must be exactly 10 digits')),
      );
      return;
    }

    // Pass all driver data to Truck Registration Page
    Navigator.pushNamed(
      context,
      '/truck_registration',
      arguments: {
        'fullName': fullName,
        'email': email,
        'password': password,
        'phone': phone,
        'area': _areaController.text.trim(),
        'idNumber': idNumber,
        'experienceYears': _experienceYears,
        'governate': _selectedGovernate,
        'street': street,
        'building': building,
        'licenseNumber': licenseNumber,
        'profilePhoto': _profileImage?.path, // Pass photo path if uploaded
      },
    );
  }


  @override
  void dispose() {
    _vehicleController.dispose();
    _areaController.dispose();
    _idNumberController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    _licenseNumberController.dispose();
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
                icon: const Icon(Icons.arrow_back, color: Color.fromARGB(255, 212, 175, 55)),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(isArabic ? 'إكمال تسجيل السائق' : 'Complete Driver Signup'),
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              actions: [
                IconButton(
                  icon: const Icon(Icons.language, color: Color.fromARGB(255, 212, 175, 55)),
                  onPressed: () => isArabicNotifier.value = !isArabicNotifier.value,
                  tooltip: isArabic ? 'English' : 'العربية',
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      height: 120.0,
                      child: Center(
                        child: Directionality(
                          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                          child: ClipOval(
                            child: Image.asset(
                              'assets/pictures/logo.PNG',
                              height: 120.0,
                              width: 120.0,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    // ID Number Input
                    TextField(
                      controller: _idNumberController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'رقم الهوية' : 'ID Number',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromARGB(255, 212, 175, 55))),
                        labelStyle: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),
                    // Governate Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedGovernate,
                        hint: Text(
                          isArabic ? 'المحافظة' : 'Governate',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedGovernate = newValue;
                          });
                        },
                        underline: const SizedBox(),
                        items: _governorates.entries.map<DropdownMenuItem<String>>((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(
                              isArabic ? entry.value : entry.key,
                              style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                            ),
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
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromARGB(255, 212, 175, 55))),
                        labelStyle: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20.0),
                    // Experience Years Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _experienceYears,
                        hint: Text(
                          isArabic ? 'سنوات الخبرة' : 'Years of Experience',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        onChanged: (String? newValue) {
                          setState(() {
                            _experienceYears = newValue;
                          });
                        },
                        underline: const SizedBox(),
                        items: _experienceOptions.map<DropdownMenuItem<String>>((option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(
                              option,
                              style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    // Complete Signup Button
                    ElevatedButton(
                      onPressed: completeSignup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 212, 175, 55),
                        foregroundColor: Color.fromARGB(255, 48, 25, 52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                      ),
                      child: Text(isArabic ? 'أكمل' : 'Continue'),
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