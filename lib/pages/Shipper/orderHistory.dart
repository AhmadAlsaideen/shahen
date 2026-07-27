import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shahen/main.dart';

class orderHistory extends StatelessWidget {
  const orderHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid; // Firebase Auth User ID
    print("Firebase Auth User ID: $userId"); // Debug: Log Firebase Auth User ID

    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? ' :سجل الطلبات' : 'Order History :',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 2, 36, 68),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('orders')
                      .where('shipperId', isEqualTo: userId) // Changed to shipperId
                      .where('status', isEqualTo: 'shipped') // Filter for shipped orders
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      print('Stream error: ${snapshot.error}'); // Debug log
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      print('No data or empty for shipperId $userId, status: shipped'); // Debug log
                      print('Documents: ${snapshot.data?.docs.map((doc) => {'id': doc.id, 'data': doc.data()}).toList()}'); // Log document IDs and data
                      return Center(
                        child: Text(
                          isArabic ? 'لا توجد طلبات مكتملة' : 'No completed orders',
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
                        order['docId'] = docId; // Ensure docId is available
                        final pickup = order['pickupLocation'] as GeoPoint?;
                        final dropoff = order['dropoffLocation'] as GeoPoint?;
                        final deliveryDate = order['deliveryDate'] as String?;

                        return Card(
                          margin: const EdgeInsets.all(8.0),
                          child: ExpansionTile(
                            title: Text('Order #${order['orderId']}'),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${isArabic ? 'الحالة' : 'Status'}: ${isArabic ? 'تم الشحن' : 'Shipped'}',
                                    ),
                                    Text(
                                      '${isArabic ? 'التكلفة' : 'Cost'}: ${order['cost']?.toStringAsFixed(2) ?? 'N/A'}',
                                    ),
                                    Text(
                                      '${isArabic ? 'تاريخ التسليم' : 'Delivery Date'}: ${deliveryDate ?? 'N/A'}',
                                    ),
                                    Text(
                                      '${isArabic ? 'موقع الالتقاط' : 'Pickup'}: ${pickup?.latitude}, ${pickup?.longitude}',
                                    ),
                                    Text(
                                      '${isArabic ? 'موقع التسليم' : 'Drop-off'}: ${dropoff?.latitude}, ${dropoff?.longitude}',
                                    ),
                                    Text(
                                      '${isArabic ? 'الوزن' : 'Weight'}: ${order['weight'] ?? 'N/A'} kg',
                                    ),
                                    Text(
                                      '${isArabic ? 'الملاحظات' : 'Notes'}: ${order['notes'] ?? 'N/A'}',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
} 
