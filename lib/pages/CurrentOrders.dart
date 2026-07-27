import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:shahen/main.dart';

// Define a typedef for the callback
typedef ConfirmationDialogCallback = Future<void> Function({
  required String orderId,
  required Map<String, dynamic> order,
  required bool isAccepting,
  bool isDelivering,
});

class CurrentOrders extends StatelessWidget {
  final ConfirmationDialogCallback onDeliver;
  final Future<void> Function(String orderId) onMarkAsDelivered;

  const CurrentOrders({
    super.key,
    required this.onDeliver,
    required this.onMarkAsDelivered,
  });

  // Show dialog for image selection and rating
  Future<void> _showDeliveryDialog(
    BuildContext context,
    String orderId,
    Map<String, dynamic> order,
    bool isArabic,
  ) async {
    await showDialog(
      context: context,
      builder: (context) => DeliveryConfirmationDialog(
        orderId: orderId,
        order: order,
        isArabic: isArabic,
        onConfirm: onDeliver,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .where('driverId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                .where('status', whereIn: ['shipping', 'shipped'])
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.orange));
              }
              if (snapshot.hasError) {
                print('Stream error: ${snapshot.error}');
                return Center(child: Text(isArabic ? 'خطأ: ${snapshot.error}' : 'Error: ${snapshot.error}'));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    isArabic ? 'لا توجد شحنات حالية' : 'No current orders',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 20),
                  ),
                );
              }
              final orders = snapshot.data!.docs;
              return ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index].data() as Map<String, dynamic>;
                  final docId = orders[index].id;
                  order['docId'] = docId;
                  final pickup = order['pickupLocation'] as GeoPoint?;
                  final dropoff = order['dropoffLocation'] as GeoPoint?;
                  final shipperId = order['shipperId'] as String;
                  final status = order['status'] as String?;

                  return Card(
                    margin: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          child: LinearProgressIndicator(
                            value: status == 'shipped'
                                ? 1.0
                                : status == 'shipping'
                                    ? 0.5
                                    : 0.0,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              status == 'shipped'
                                  ? Colors.green
                                  : status == 'shipping'
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                            minHeight: 10,
                          ),
                        ),
                        ExpansionTile(
                          title: Text(isArabic ? 'طلب رقم #${order['orderId']}' : 'Order #${order['orderId']}'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('user_shipper')
                                    .doc(shipperId)
                                    .get(),
                                builder: (context, shipperSnapshot) {
                                  if (shipperSnapshot.connectionState == ConnectionState.waiting) {
                                    return const Center(child: CircularProgressIndicator(color: Colors.orange));
                                  }
                                  if (shipperSnapshot.hasError) {
                                    print('Shipper error for $shipperId: ${shipperSnapshot.error}');
                                    return Text(isArabic ? 'خطأ: ${shipperSnapshot.error}' : 'Error: ${shipperSnapshot.error}');
                                  }
                                  if (!shipperSnapshot.hasData || !shipperSnapshot.data!.exists) {
                                    print('Shipper $shipperId not found');
                                    return Text(isArabic ? 'بيانات الشاحن غير موجودة' : 'Shipper data not found');
                                  }
                                  final shipperData = shipperSnapshot.data!.data() as Map<String, dynamic>?;
                                  final rawPhoneNumber = shipperData?['phone'] as String? ?? 'N/A';
                                  final phoneNumber = rawPhoneNumber.startsWith('0')
                                      ? '+962${rawPhoneNumber.substring(1)}'
                                      : rawPhoneNumber.startsWith('+')
                                          ? rawPhoneNumber
                                          : '+962$rawPhoneNumber';
                                  print('Shipper data for $shipperId: $shipperData, Raw Phone: $rawPhoneNumber, Formatted Phone: $phoneNumber');

                                  return Column(
                                    crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                    children: [
                                      Text(isArabic ? 'الشاحن: ${shipperData?['fullName'] ?? 'غير معروف'}' : 'Shipper: ${shipperData?['fullName'] ?? 'Unknown'}'),
                                      Text(isArabic ? 'رقم الشاحن: $phoneNumber' : 'Shipper Phone: $phoneNumber'),
                                      Text(isArabic ? 'التكلفة: \$${num.tryParse(order['cost']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'}' : 'Cost: \$${num.tryParse(order['cost']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'}'),
                                      Text(isArabic ? 'المسافة: ${num.tryParse(order['distance']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'} كم' : 'Distance: ${num.tryParse(order['distance']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'} km'),
                                      Text(isArabic ? 'الوزن: ${num.tryParse(order['weight']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'} كغ' : 'Weight: ${num.tryParse(order['weight']?.toString() ?? '0')?.toStringAsFixed(2) ?? 'N/A'} kg'),
                                      Text(
                                        isArabic
                                            ? 'موقع الالتقاط: ${pickup != null ? '${pickup.latitude.toStringAsFixed(2)}, ${pickup.longitude.toStringAsFixed(2)}' : 'غير متاح'}'
                                            : 'Pickup: ${pickup != null ? '${pickup.latitude.toStringAsFixed(2)}, ${pickup.longitude.toStringAsFixed(2)}' : 'N/A'}',
                                      ),
                                      Text(
                                        isArabic
                                            ? 'موقع التسليم: ${dropoff != null ? '${dropoff.latitude.toStringAsFixed(2)}, ${dropoff.longitude.toStringAsFixed(2)}' : 'غير متاح'}'
                                            : 'Dropoff: ${dropoff != null ? '${dropoff.latitude.toStringAsFixed(2)}, ${dropoff.longitude.toStringAsFixed(2)}' : 'N/A'}',
                                      ),
                                      Text(isArabic ? 'الملاحظات: ${order['notes'] ?? 'لا توجد ملاحظات'}' : 'Notes: ${order['notes'] ?? 'No notes'}'),
                                      Text(isArabic ? 'الحالة: ${status ?? 'غير متاح'}' : 'Status: ${status ?? 'N/A'}'),
                                      Text(isArabic ? 'الطابع الزمني: ${order['timestamp']?.toDate() ?? 'غير متاح'}' : 'Timestamp: ${order['timestamp']?.toDate() ?? 'N/A'}'),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: isArabic ? MainAxisAlignment.end : MainAxisAlignment.start,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.phone, size: 30),
                                            onPressed: () async {
                                              if (phoneNumber == 'N/A' || phoneNumber.isEmpty || !RegExp(r'^\+\d+$').hasMatch(phoneNumber)) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      isArabic ? 'رقم الهاتف غير صالح أو غير موجود' : 'Invalid or missing phone number',
                                                    ),
                                                  ),
                                                );
                                                return;
                                              }
                                              final url = 'tel:$phoneNumber';
                                              if (await canLaunchUrl(Uri.parse(url))) {
                                                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      isArabic ? 'لا يمكن الاتصال' : 'Cannot make call',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                          const SizedBox(width: 10),
                                          IconButton(
                                            icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 30, color: Colors.green),
                                            onPressed: () async {
                                              if (phoneNumber == 'N/A' || phoneNumber.isEmpty || !RegExp(r'^\+\d+$').hasMatch(phoneNumber)) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      isArabic ? 'رقم الهاتف غير صالح أو غير موجود' : 'Invalid or missing phone number',
                                                    ),
                                                  ),
                                                );
                                                return;
                                              }
                                              final url = 'whatsapp://send?phone=$phoneNumber';
                                              if (await canLaunchUrl(Uri.parse(url))) {
                                                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                              } else {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      isArabic ? 'WhatsApp غير مثبت' : 'WhatsApp not installed',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                      if (status == 'shipping')
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            ElevatedButton(
                                              onPressed: () => _showDeliveryDialog(context, order['orderId'], order, isArabic),
                                              child: Text(isArabic ? 'تم التسليم' : 'Delivered'),
                                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                            ),
                                          ],
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

// Dialog widget for image selection and rating (front-end only)
class DeliveryConfirmationDialog extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> order;
  final bool isArabic;
  final ConfirmationDialogCallback onConfirm;

  const DeliveryConfirmationDialog({
    super.key,
    required this.orderId,
    required this.order,
    required this.isArabic,
    required this.onConfirm,
  });

  @override
  _DeliveryConfirmationDialogState createState() => _DeliveryConfirmationDialogState();
}

class _DeliveryConfirmationDialogState extends State<DeliveryConfirmationDialog> {
  File? _image;
  int _rating = 0;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic ? 'فشل في اختيار الصورة: $e' : 'Failed to pick image: $e',
          ),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic ? 'يرجى اختيار صورة' : 'Please select an image',
          ),
        ),
      );
      return;
    }
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic ? 'يرجى اختيار تقييم' : 'Please select a rating',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Add image path and rating to the order map (not saved to Firestore)
      final updatedOrder = Map<String, dynamic>.from(widget.order)
        ..addAll({
          'deliveryImagePath': _image?.path,
          'shipperRating': _rating,
        });

      // Call the original onDeliver callback
      await widget.onConfirm(
        orderId: widget.orderId,
        order: updatedOrder,
        isAccepting: false,
        isDelivering: true,
      );
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic ? 'خطأ أثناء الإرسال: $e' : 'Error during submission: $e',
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isArabic ? 'تأكيد التسليم' : 'Confirm Delivery',
        textAlign: widget.isArabic ? TextAlign.right : TextAlign.left,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: widget.isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              widget.isArabic ? 'يرجى رفع أو التقاط صورة للطلب' : 'Please upload or capture a picture of the order',
              textAlign: widget.isArabic ? TextAlign.right : TextAlign.left,
            ),
            const SizedBox(height: 10),
            _image != null
                ? Image.file(_image!, height: 150, width: 150, fit: BoxFit.cover)
                : Container(
                    height: 150,
                    width: 150,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 50, color: Colors.grey),
                  ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.camera),
                  child: Text(widget.isArabic ? 'التقاط صورة' : 'Capture Photo'),
                ),
                ElevatedButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  child: Text(widget.isArabic ? 'اختيار صورة' : 'Choose Image'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              widget.isArabic ? 'قيم الشاحن' : 'Rate the Shipper',
              textAlign: widget.isArabic ? TextAlign.right : TextAlign.left,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                  onPressed: () => setState(() => _rating = index + 1),
                );
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(widget.isArabic ? 'إرسال' : 'Submit'),
        ),
      ],
    );
  }
}