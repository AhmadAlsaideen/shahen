import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shahen/main.dart';

class ScheduleDeliveryMap extends StatefulWidget {
  const ScheduleDeliveryMap({super.key});

  @override
  State<ScheduleDeliveryMap> createState() => _ScheduleDeliveryMapState();
}

class _ScheduleDeliveryMapState extends State<ScheduleDeliveryMap> 
{
  final MapController _mapController = MapController();
  latlng.LatLng? _pickupPoint;
  latlng.LatLng? _dropoffPoint;
  double _distance = 0.0;
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  final _distanceCalculator = latlng.Distance();
  String? _loadType = 'machines'; // Default value for Load Type
  String? _truckType = 'Flatbed'; // Default value for Truck Type
  String? _governorate; // Variable to store the selected governorate
  final _deliveryDateController = TextEditingController(); // Delivery date controller

  // List of all Jordan governorates
  final List<String> _governorates = [
    'Amman', 'Irbid', 'Zarqa', 'Aqaba', 'Madaba', 'Mafraq', 'Karak', 'Tafilah', 
    'Ma\'an', 'Ajloun', 'Jerash', 'Balqa', 'Qunetra'
  ];

  @override
  void dispose() {
    _mapController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    _deliveryDateController.dispose();
    super.dispose();
  }

  void _onMapTap(TapPosition tapPosition, latlng.LatLng point) {
    print('Tapped at: ${point.latitude}, ${point.longitude}');
    setState(() {
      if (_pickupPoint == null) {
        _pickupPoint = point;
        print('Pickup set to: ${point.latitude}, ${point.longitude}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isArabicNotifier.value ? 'تم اختيار نقطة البداية' : 'Pickup point set')),
        );
      } else if (_dropoffPoint == null) {
        _dropoffPoint = point;
        _calculateDistance();
        print('Dropoff set to: ${point.latitude}, ${point.longitude}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isArabicNotifier.value ? 'تم اختيار نقطة التوصيل' : 'Drop-off point set')),
        );
      } else {
        _pickupPoint = point;
        _dropoffPoint = null;
        _distance = 0.0;
        print('Reset to new pickup: ${point.latitude}, ${point.longitude}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isArabicNotifier.value ? 'تم إعادة تعيين النقطة' : 'Reset to new pickup')),
        );
      }
    });
  }

  void _calculateDistance() {
    if (_pickupPoint != null && _dropoffPoint != null)
    {
      _distance = _distanceCalculator.as(
        latlng.LengthUnit.Kilometer,
        _pickupPoint!,
        _dropoffPoint!,
      );
      print('Distance calculated: ${_distance.toStringAsFixed(2)} km');
      setState(() {});
    }
  }

  Future<void> _submitOrder() async {
    if (_pickupPoint == null || _dropoffPoint == null || _weightController.text.isEmpty || _governorate == null || _deliveryDateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'يرجى اختيار النقاط، المحافظة، إدخال الوزن، وتاريخ التسليم' : 'Please select points, governorate, enter weight, and delivery date')),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'يرجى تسجيل الدخول' : 'Please log in')),
      );
      return;
    }
    try {
      final docRef = await FirebaseFirestore.instance.collection('orders').add({
        'orderId': DateTime.now().millisecondsSinceEpoch.toString(),
        'pickupLocation': GeoPoint(_pickupPoint!.latitude, _pickupPoint!.longitude),
        'dropoffLocation': GeoPoint(_dropoffPoint!.latitude, _dropoffPoint!.longitude),
        'weight': double.tryParse(_weightController.text) ?? 0.0, // Convert to double
        'status': 'pending',
        'shipperId': user.uid,
        'driverId': null,
        'timestamp': FieldValue.serverTimestamp(),
        'notes': _notesController.text,
        'distance': _distance,
        'cost': _calculateCost(_distance, _parseWeight(_weightController.text), _truckType!),
        'governorate': _governorate,
        'deliveryDate': _deliveryDateController.text,
        'loadType': _loadType, // Added loadType
        'truckType': _truckType, // Added truckType
      });
      print('Order saved with ID: ${docRef.id}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'تم جدولة الشحنة بنجاح' : 'Order scheduled successfully')),
      );
      _weightController.clear();
      _notesController.clear();
      _deliveryDateController.clear();
      setState(() {
        _pickupPoint = null;
        _dropoffPoint = null;
        _distance = 0.0;
        _governorate = null;
      });
      Navigator.pop(context);
    } catch (e) {
      print('Error saving order: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'خطأ أثناء الحفظ: $e' : 'Error saving: $e')),
      );
    }
  }

  double _parseWeight(String weight) {
    return weight.isEmpty ? 0.0 : double.tryParse(weight) ?? 0.0;
  }

  double _calculateCost(double distance, double weight, String truckType) {
    double baseDistanceCost = distance * 1;
    double weightCost = 0.0;

    switch (truckType) 
    {
      case 'Flatbed':
        weightCost = weight * 0.5;
        break;
      case 'Box truck':
        if (weight <= 4000) {
          weightCost = weight * 0.4;
        } else if (weight <= 8000) {
          weightCost = weight * 0.6;
        } else {
          weightCost = weight * 0.7;
        }
        break;
      case 'Refrigerated':
        weightCost = weight * 0.6;
        break;
      case 'Winch truck':
        weightCost = weight * 0.8;
        break;
      default:
        weightCost = weight * 0.5;
        break;
    }

    return baseDistanceCost + weightCost;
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
                isArabic ? 'جدولة التوصيل' : 'Schedule Delivery',
                style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w300),
              ),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              iconTheme: const IconThemeData(color: Color.fromARGB(255, 212, 175, 55)),
            ),
            body: Column(
              children: [
                Expanded(
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: latlng.LatLng(31.963158, 35.930359),
                      initialZoom: 12.0,
                      minZoom: 3.0,
                      maxZoom: 18.0,
                      interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
                      onTap: _onMapTap,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                        userAgentPackageName: 'com.example.shahen',
                        maxZoom: 19,
                        errorTileCallback: (tile, error, stackTrace) {
                          print('Tile loading error: $error');
                        },
                      ),
                      MarkerLayer(
                        markers: [
                          if (_pickupPoint != null)
                            Marker(
                              point: _pickupPoint!,
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.green,
                                size: 40,
                              ),
                            ),
                          if (_dropoffPoint != null)
                            Marker(
                              point: _dropoffPoint!,
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Governorate Dropdown
                      DropdownButtonFormField<String>(
                        value: _governorate,
                        hint: Text(isArabic ? 'اختر المحافظة' : 'Select Governorate'),
                        items: _governorates.map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _governorate = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _weightController,
                        decoration: InputDecoration(labelText: isArabic ? 'الوزن (كجم)' : 'Weight (kg)'),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      // Load Type Dropdown
                      DropdownButtonFormField<String>(
                        value: _loadType,
                        hint: Text(isArabic ? 'اختر نوع الحمولة' : 'Select Load Type'),
                        items: <String>['machines', 'construction materials', 'natural resources', 'fruits/vegetables', 'food', 'furniture', 'vehicles']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _loadType = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      // Truck Type Dropdown
                      DropdownButtonFormField<String>(
                        value: _truckType,
                        hint: Text(isArabic ? 'اختر نوع الشاحنة' : 'Select Truck Type'),
                        items: <String>['Flatbed', 'Box truck', 'Refrigerated', 'Winch truck']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _truckType = newValue;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _notesController,
                        decoration: InputDecoration(labelText: isArabic ? 'ملاحظات/تعليمات' : 'Instructions/Notes'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _deliveryDateController,
                        decoration: InputDecoration(labelText: isArabic ? 'تاريخ التسليم' : 'Delivery Date'),
                        onTap: () async {
                          DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            _deliveryDateController.text = picked.toIso8601String().split('T')[0];
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      if (_distance > 0)
                        Text(
                          isArabic
                              ? 'المسافة: ${_distance.toStringAsFixed(2)} كم، التكلفة: ${_calculateCost(_distance, _parseWeight(_weightController.text), _truckType!).toStringAsFixed(2)} '
                              : 'Distance: ${_distance.toStringAsFixed(2)} km, Cost: ${_calculateCost(_distance, _parseWeight(_weightController.text), _truckType!).toStringAsFixed(2)} ',
                        ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _submitOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 2, 36, 68),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(isArabic ? 'إرسال الطلب' : 'Submit Order'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}