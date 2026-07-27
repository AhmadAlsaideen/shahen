import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Import image_picker
import 'package:firebase_auth/firebase_auth.dart'; // Import Firebase Auth
import 'package:cloud_firestore/cloud_firestore.dart'; // Firestore
import 'package:shahen/main.dart'; // Import to access isArabicNotifier

class TruckRegistrationPage extends StatefulWidget {
  const TruckRegistrationPage({super.key});

  @override
  State<TruckRegistrationPage> createState() => _TruckRegistrationPageState();
}

class _TruckRegistrationPageState extends State<TruckRegistrationPage> {
  final _truckModelController = TextEditingController();
  final _licenseExpirationController = TextEditingController();
  final _temperatureController = TextEditingController(); // For Refrigerated temperature
  bool _termsAccepted = false;

  // Truck types with English and Arabic mapping, plus icons
  final Map<String, ({String arabic, IconData icon})> _truckTypes = {
    'Flatbed': (arabic: 'شاحنة مسطحة', icon: Icons.directions_car),
    'Box Truck': (arabic: 'شاحنة صناديق', icon: Icons.store),
    'Refrigerated': (arabic: 'شاحنة مبردة', icon: Icons.ac_unit),
    'Winch Truck': (arabic: 'شاحنة ونش', icon: Icons.build),
  };

  // Truck capacities for each truck type, with sizes for Box Truck
  final Map<String, Map<String, List<String>>> _truckCapacities = {
    'Flatbed': {'Standard': ['3000 kg', '5000 kg', '8000 kg']},
    'Box Truck': {
      'Small': ['2000 kg', '3000 kg', '4000 kg'],
      'Medium': ['4000 kg', '6000 kg', '8000 kg'],
      'Large': ['8000 kg', '10000 kg', '12000 kg'],
    },
    'Refrigerated': {'Standard': ['2000 kg', '4000 kg', '6000 kg']},
    'Winch Truck': {'Standard': ['5000 kg', '8000 kg', '10000 kg']},
  };

  // Additional attributes
  final List<String> _bedLengths = ['20 ft', '40 ft', 'Custom'];
  final List<String> _winchCapacities = ['5 tons', '10 tons', '15 tons'];

  String? _selectedTruckType;
  String? _selectedSize; // For Box Truck size
  String? _selectedCapacity;
  String? _selectedBedLength; // For Flatbed
  String? _selectedWinchCapacity; // For Winch Truck

  // Image Picker instance
  final ImagePicker _picker = ImagePicker();

  // Variables to hold image file paths
  XFile? _driverLicenseImage;
  XFile? _truckLicenseImage;

  // Driver data from DriverSignupPage
  Map<String, dynamic>? _driverData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      setState(() {
        _driverData = args;
      });
    }
  }

  // Function to pick an image for driver's license
  Future<void> _pickDriverLicenseImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _driverLicenseImage = pickedFile;
    });
  }

  // Function to pick an image for truck license
  Future<void> _pickTruckLicenseImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    setState(() {
      _truckLicenseImage = pickedFile;
    });
  }

  // Complete Registration logic with driver and truck data
  Future<void> completeRegistration() async {
    if (_selectedTruckType == null || _selectedCapacity == null || !_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'Please select truck type, capacity, and accept terms' : 'يرجى اختيار نوع الشاحنة والسعة وموافقة الشروط')),
      );
      return;
    }

    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || _driverData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'No user or driver data available' : 'لا يوجد مستخدم أو بيانات سائق متاحة')),
      );
      return;
    }

    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      DocumentReference driverRef = firestore.collection('drivers').doc(currentUser.uid);

      final data = {
        'fullName': _driverData!['fullName'],
        'idNumber': _driverData!['idNumber'],
        'email': _driverData!['email'],
        'phone': _driverData!['phone'],
        'governate': _driverData!['governate'],
        'area': _driverData!['area'], 
        'truckType': _selectedTruckType,
        'truckCapacity': _selectedCapacity,
        'truckModel': _truckModelController.text.trim(),
        'licenseExpirationDate': _licenseExpirationController.text,
        'experienceYears': _driverData!['experienceYears'],
      };

      // Add type-specific attributes
      if (_selectedTruckType == 'Flatbed' && _selectedBedLength != null) {
        data['bedLength'] = _selectedBedLength;
      }
      if (_selectedTruckType == 'Refrigerated' && _temperatureController.text.isNotEmpty) {
        data['temperatureRange'] = _temperatureController.text;
      }
      if (_selectedTruckType == 'Winch Truck' && _selectedWinchCapacity != null) {
        data['winchCapacity'] = _selectedWinchCapacity;
      }

      // Add license images (paths or upload to Storage)
      if (_driverLicenseImage != null) {
        data['driverLicenseImage'] = _driverLicenseImage!.path;
      }
      if (_truckLicenseImage != null) {
        data['truckLicenseImage'] = _truckLicenseImage!.path;
      }

      await driverRef.set(data, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'Driver and Truck registration completed successfully' : 'تم تسجيل السائق والشاحنة بنجاح')),
      );

      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'An error occurred: $e' : 'حدث خطأ: $e')),
      );
    }
  }

  // Select Date logic for license expiration
  Future<void> _selectDate() async {
    DateTime initialDate = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _licenseExpirationController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  @override
  void dispose() {
    _truckModelController.dispose();
    _licenseExpirationController.dispose();
    _temperatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color.fromARGB(255, 212, 175, 55)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(isArabic ? 'تسجيل الشاحنة' : 'Truck Registration'),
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
                  TextField(
                    controller: _truckModelController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'طراز الشاحنة' : 'Truck Model',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  TextField(
                    controller: _licenseExpirationController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'تاريخ انتهاء الرخصة' : 'License Expiration Date',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.calendar_today, color: Color.fromARGB(255, 48, 25, 52)),
                        onPressed: _selectDate,
                      ),
                    ),
                    readOnly: true,
                  ),
                  const SizedBox(height: 20.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedTruckType,
                      hint: Text(
                        isArabic ? 'اختر نوع الشاحنة' : 'Select Truck Type',
                        style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      isExpanded: true,
                      underline: const SizedBox(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedTruckType = newValue;
                          _selectedSize = null;
                          _selectedCapacity = null;
                          _selectedBedLength = null;
                          _selectedWinchCapacity = null;
                          _temperatureController.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(isArabic ? 'تم إعادة تعيين السعة بسبب تغيير نوع الشاحنة' : 'Capacity reset due to truck type change')),
                          );
                        });
                      },
                      items: _truckTypes.entries.map<DropdownMenuItem<String>>((entry) {
                        return DropdownMenuItem<String>(
                          value: entry.key,
                          child: Row(
                            children: [
                              Icon(entry.value.icon, color: Colors.blue),
                              const SizedBox(width: 10),
                              Text(isArabic ? entry.value.arabic : entry.key),
                            ],
                          ),
                        );
                      }).toList(),
                      style: TextStyle(
                        fontSize: 16,
                        color: Color.fromARGB(255, 48, 25, 52),
                      ),
                      dropdownColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  // Size selector for Box Truck
                  if (_selectedTruckType == 'Box Truck')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedSize,
                        hint: Text(
                          isArabic ? 'اختر الحجم' : 'Select Size',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedSize = newValue;
                            _selectedCapacity = null;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(isArabic ? 'تم إعادة تعيين السعة بسبب تغيير الحجم' : 'Capacity reset due to size change')),
                            );
                          });
                        },
                        items: _truckCapacities['Box Truck']!.keys
                            .map<DropdownMenuItem<String>>((size) {
                          return DropdownMenuItem<String>(
                            value: size,
                            child: Text(isArabic
                                ? {'Small': 'صغير', 'Medium': 'متوسط', 'Large': 'كبير'}[size]!
                                : size),
                          );
                        }).toList(),
                        style: TextStyle(
                          fontSize: 16,
                          color: Color.fromARGB(255, 48, 25, 52),
                        ),
                        dropdownColor: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 20.0),
                  // Bed Length for Flatbed
                  if (_selectedTruckType == 'Flatbed')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedBedLength,
                        hint: Text(
                          isArabic ? 'اختر طول السرير' : 'Select Bed Length',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedBedLength = newValue;
                          });
                        },
                        items: _bedLengths.map<DropdownMenuItem<String>>((length) {
                          return DropdownMenuItem<String>(
                            value: length,
                            child: Text(length),
                          );
                        }).toList(),
                        style: TextStyle(
                          fontSize: 16,
                          color: Color.fromARGB(255, 48, 25, 52),
                        ),
                        dropdownColor: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 20.0),
                  // Temperature Range for Refrigerated
                  if (_selectedTruckType == 'Refrigerated')
                    TextField(
                      controller: _temperatureController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'نطاق الحرارة (مثال: -20 إلى 0°C)' : 'Temperature Range (e.g., -20 to 0°C)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
                        hintText: isArabic ? 'أدخل النطاق' : 'Enter range',
                      ),
                    ),
                  const SizedBox(height: 20.0),
                  // Winch Capacity for Winch Truck
                  if (_selectedTruckType == 'Winch Truck')
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedWinchCapacity,
                        hint: Text(
                          isArabic ? 'اختر سعة الونش' : 'Select Winch Capacity',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedWinchCapacity = newValue;
                          });
                        },
                        items: _winchCapacities.map<DropdownMenuItem<String>>((capacity) {
                          return DropdownMenuItem<String>(
                            value: capacity,
                            child: Text(capacity),
                          );
                        }).toList(),
                        style: TextStyle(
                          fontSize: 16,
                          color: Color.fromARGB(255, 48, 25, 52),
                        ),
                        dropdownColor: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 20.0),
                  // Capacity Dropdown
                  if (_selectedTruckType != null &&
                      (_selectedTruckType != 'Box Truck' || _selectedSize != null))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Color.fromARGB(255, 48, 25, 52), width: 1.0),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedCapacity,
                        hint: Text(
                          isArabic ? 'اختر السعة' : 'Select Truck Capacity',
                          style: TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                        ),
                        isExpanded: true,
                        underline: const SizedBox(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCapacity = newValue;
                          });
                        },
                        items: (_selectedTruckType == 'Box Truck'
                                ? _truckCapacities[_selectedTruckType]![_selectedSize!]
                                : _truckCapacities[_selectedTruckType]!['Standard']!)
                            ?.map<DropdownMenuItem<String>>((capacity) {
                          return DropdownMenuItem<String>(
                            value: capacity,
                            child: Text(capacity),
                          );
                        }).toList(),
                        style: TextStyle(
                          fontSize: 16,
                          color: Color.fromARGB(255, 48, 25, 52),
                        ),
                        dropdownColor: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: _pickDriverLicenseImage,
                    child: Text(isArabic ? 'رفع رخصة السائق' : 'Upload Driver\'s License'),
                  ),
                  if (_driverLicenseImage != null)
                    Text('Driver License Uploaded: ${_driverLicenseImage!.name}'),
                  const SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: _pickTruckLicenseImage,
                    child: Text(isArabic ? 'رفع رخصة الشاحنة' : 'Upload Truck License'),
                  ),
                  if (_truckLicenseImage != null)
                    Text('Truck License Uploaded: ${_truckLicenseImage!.name}'),
                  const SizedBox(height: 20.0),
                  CheckboxListTile(
                    title: Text(isArabic ? 'أوافق على الشروط والأحكام' : 'I agree to Terms and Conditions'),
                    value: _termsAccepted,
                    onChanged: (bool? value) {
                      setState(() {
                        _termsAccepted = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: _termsAccepted && _selectedTruckType != null && _selectedCapacity != null
                        ? completeRegistration
                        : null,
                    child: Text(isArabic ? 'إكمال التسجيل' : 'Complete Registration'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}