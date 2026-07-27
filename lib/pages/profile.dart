import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';  // Import Firestore
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:shahen/main.dart';  // Assuming the isArabicNotifier is in your main.dart

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _areaController = TextEditingController();
  final _streetController = TextEditingController();
  final _buildingController = TextEditingController();
  final _idNumberController = TextEditingController();  // ID number controller
  String? governate = 'Amman';
  File? _profileImage;

  final ImagePicker _picker = ImagePicker();
  bool _isEditing = false;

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
    'Tafilah': 'الطفيلة',
  };

  // Create a map for English translation of the governorates
  final Map<String, String> _governoratesEnglish = {
    'Amman': 'Amman',
    'Irbid': 'Irbid',
    'Zarqa': 'Zarqa',
    'Aqaba': 'Aqaba',
    'Balqa': 'Balqa',
    'Karak': 'Karak',
    'Madaba': 'Madaba',
    'Mafraq': 'Mafraq',
    'Ma\'an': 'Ma\'an',
    'Ajloun': 'Ajloun',
    'Jerash': 'Jerash',
    'Tafilah': 'Tafilah',
  };

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        final userDoc = await FirebaseFirestore.instance.collection('user_shipper').doc(currentUser.uid).get();

        if (userDoc.exists) {
          setState(() {
            _nameController.text = userDoc['fullName'] ?? '';
            _phoneController.text = userDoc['phone'] ?? '';
            _areaController.text = userDoc['area'] ?? '';
            _streetController.text = userDoc['street'] ?? '';
            _buildingController.text = userDoc['building'] ?? '';
            _idNumberController.text = userDoc['idNumber'] ?? '';  // Set the ID number
            governate = userDoc['governate'] ?? 'Amman';
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
      }
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final area = _areaController.text.trim();
    final street = _streetController.text.trim();
    final building = _buildingController.text.trim();
    final idNumber = _idNumberController.text.trim();

    if (name.isEmpty || phone.isEmpty || area.isEmpty || street.isEmpty || building.isEmpty || idNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        FirebaseFirestore firestore = FirebaseFirestore.instance;
        DocumentReference shipperRef = firestore.collection('user_shipper').doc(currentUser.uid);
        await shipperRef.update({
          'fullName': name,
          'phone': phone,
          'area': area,
          'street': street,
          'building': building,
          'governate': governate,
          'idNumber': idNumber,  // Save ID number to Firestore
        });

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile saved!')));
        setState(() {
          _isEditing = false;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving profile: $e')));
      }
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _takePicture() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    _streetController.dispose();
    _buildingController.dispose();
    _idNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,  // Listen to language change
      builder: (context, isArabic, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(isArabic ? 'الملف الشخصي' : 'Profile'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => Wrap(
                          children: [
                            ListTile(
                              leading: Icon(Icons.photo),
                              title: Text(isArabic ? 'اختيار من المعرض' : 'Pick from Gallery'),
                              onTap: () {
                                _pickImage();
                                Navigator.pop(context);
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.camera_alt),
                              title: Text(isArabic ? 'التقاط صورة' : 'Take a Picture'),
                              onTap: () {
                                _takePicture();
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: _profileImage == null
                            ? Icon(Icons.account_circle, size: 50, color: Colors.grey[600])
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.file(
                                  _profileImage!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الاسم' : 'Name',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الهاتف' : 'Phone',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _idNumberController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'رقم الهوية' : 'ID Number',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                  ),
                  const SizedBox(height: 16.0),
                  DropdownButton<String>(
                    value: governate,
                    isExpanded: true,
                    onChanged: _isEditing
                        ? (String? newValue) {
                            setState(() {
                              governate = newValue!;
                            });
                          }
                        : null,
                    items: (_isEditing
                            ? _governorates.entries
                            : _governoratesEnglish.entries)
                        .map<DropdownMenuItem<String>>((entry) {
                      return DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _areaController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'منطقة السكن' : 'Area of Residence',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _streetController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'اسم الشارع' : 'Street Name',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                  ),
                  const SizedBox(height: 16.0),
                  TextField(
                    controller: _buildingController,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'رقم المبنى' : 'Building Number',
                      border: OutlineInputBorder(),
                    ),
                    readOnly: !_isEditing,
                  ),
                  const SizedBox(height: 16.0),
                  const SizedBox(height: 24.0),
                  ElevatedButton(
                    onPressed: () {
                      if (_isEditing) {
                        _saveProfile();
                      } else {
                        setState(() {
                          _isEditing = true;
                        });
                      }
                    },
                    child: Text(_isEditing ? (isArabic ? 'حفظ' : 'Save') : (isArabic ? 'تعديل' : 'Edit')),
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
