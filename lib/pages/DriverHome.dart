import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shahen/pages/CurrentOrders.dart';
import 'package:shahen/pages/driverProfile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shahen/main.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  final List<String> _notifications = [
    'New delivery request received.',
    'Delivery is in progress.',
    'Delivery completed.',
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedIndex = 0;
  int _streamKey = 0; // Added to force StreamBuilder rebuild

  @override
  void initState() {
    super.initState();
    _startImageSlideshow();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _startImageSlideshow() {
    Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentPage < 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(isArabicNotifier.value ? 'الإشعارات' : 'Notifications'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _notifications.map((notification) {
              return ListTile(
                leading: Icon(Icons.notifications),
                title: Text(notification),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isArabicNotifier.value ? 'إغلاق' : 'Close'),
            ),
          ],
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _openWhatsApp() async {
    const phoneNumber = '962779100812';
    final url = 'https://wa.me/$phoneNumber';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isArabicNotifier.value ? 'WhatsApp غير مثبت' : 'WhatsApp not installed')),
      );
    }
  }

  void _openWallet() {
    Navigator.pushNamed(context, '/wallet');
  }

  // Confirmation dialog for Accept, Deny, or Deliver
  Future<void> _showConfirmationDialog({
    required String orderId,
    required Map<String, dynamic> order,
    required bool isAccepting,
    bool isDelivering = false, // New parameter for Delivered action
  }) async {
    final actionText = isDelivering ? 'Delivered' : (isAccepting ? 'Accept' : 'Deny');

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isArabicNotifier.value
                ? 'هل أنت متأكد من $actionText الطلب؟'
                : 'Are you sure you want to $actionText this order?',
          ),
          content: Text(
            isArabicNotifier.value
                ? 'لا يمكن التراجع عن هذا القرار'
                : 'This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              child: Text(isArabicNotifier.value ? 'إغلاق' : 'Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(actionText),
              onPressed: () async {
                Navigator.of(context).pop();
                if (isAccepting) {
                  await _acceptOrderAction(orderId, order);
                } else if (isDelivering) {
                  await _markAsDelivered(orderId, order);
                } else {
                  await _denyOrderAction(orderId, order);
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Accept an order and update status
  Future<void> _acceptOrderAction(String orderId, Map<String, dynamic> order) async {
    try {
      final docId = order['docId'] ?? orderId; // Use document ID or fallback to orderId
      await FirebaseFirestore.instance.collection('orders').doc(docId).update({
        'driverId': FirebaseAuth.instance.currentUser?.uid,
        'status': 'shipping',
      });
      setState(() {
        _streamKey++; // Increment to force StreamBuilder rebuild
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error accepting order: $e')),
      );
    }
  }

  // Deny an order (mark as denied)
  Future<void> _denyOrderAction(String orderId, Map<String, dynamic> order) async {
    try {
      final docId = order['docId'] ?? orderId; // Use document ID or fallback to orderId
      await FirebaseFirestore.instance.collection('orders').doc(docId).update({
        'status': 'denied', // Mark as denied
      });
      setState(() {
        _streamKey++; // Increment to force StreamBuilder rebuild
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error denying order: $e')),
      );
    }
  }

  // Mark order as delivered
  Future<void> _markAsDelivered(String orderId, Map<String, dynamic> order) async {
    try {
      final docId = order['docId'] ?? orderId; // Use document ID or fallback to orderId
      await FirebaseFirestore.instance.collection('orders').doc(docId).update({
        'status': 'shipped',
      });
      setState(() {
        _streamKey++; // Increment to force StreamBuilder rebuild
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error marking as delivered: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabicNotifier.value ? 'سائق' : 'Driver',
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 2, 36, 68),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: _showNotifications, // Fixed to call notifications dialog
            tooltip: isArabicNotifier.value ? 'الإشعارات' : 'Notifications',
            color: Colors.white,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 2, 36, 68),
              ),
              child: Text(
                'Driver Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(isArabicNotifier.value ? 'الإعدادات' : 'Settings'),
              onTap: () {
                Navigator.pushNamed(context, '/settings');
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: Text(isArabicNotifier.value ? 'الملف الشخصي' : 'Profile'),
              onTap: () {
                setState(() {
                  _selectedIndex = 2;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: Text(isArabicNotifier.value ? 'المحفظة' : 'Wallet'),
              onTap: _openWallet,
            ),
            ListTile(
              leading: const Icon(Icons.directions_car),
              title: Text(isArabicNotifier.value ? 'حالة المركبة' : 'Vehicle Status'),
              onTap: () {
                Navigator.pushNamed(context, '/vehicle_status');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(isArabicNotifier.value ? 'دعم العملاء' : 'Customer Support'),
              onTap: _openWhatsApp,
            ),
            ListTile(
              leading: const Icon(Icons.question_answer),
              title: Text(isArabicNotifier.value ? 'الأسئلة الشائعة' : 'FAQs'),
              onTap: () {
                Navigator.pushNamed(context, '/FAQs');
              },
            ),
            ListTile(
              leading: const Icon(Icons.exit_to_app),
              title: Text(isArabicNotifier.value ? 'تسجيل الخروج' : 'Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20.0, left: 16.0, right: 16.0),
                  child: ImageSlideshow(
                    pageController: _pageController,
                    currentPage: _currentPage,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 22),
                      Text(
                        isArabicNotifier.value ? 'الشحنات المطلوبة' : 'Requested Deliveries',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      StreamBuilder<QuerySnapshot>(
                        key: ValueKey(_streamKey),
                        stream: FirebaseFirestore.instance
                            .collection('orders')
                            .where('status', isEqualTo: 'pending')
                            .where('driverId', isEqualTo: null) // Unassigned orders
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const CircularProgressIndicator();
                          }
                          if (snapshot.hasError) {
                            return Text('Error: ${snapshot.error}');
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Container(
                              height: 100,
                              color: Colors.grey[300],
                              child: Center(
                                child: Text(
                                  isArabicNotifier.value ? 'لا توجد شحنات مطلوبة' : 'No requested deliveries',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            );
                          }
                          final orders = snapshot.data!.docs;
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: orders.length,
                            itemBuilder: (context, index) {
                              final order = orders[index].data() as Map<String, dynamic>;
                              final docId = orders[index].id; // Use document ID
                              order['docId'] = docId; // Add docId to order map for consistency
                              final pickup = order['pickupLocation'] as GeoPoint?;
                              final dropoff = order['dropoffLocation'] as GeoPoint?;
                              final randomOrderId = index % 10000 + 1;
                              final shipperId = order['shipperId'] as String;

                              return FutureBuilder<DocumentSnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('shippers')
                                    .doc(shipperId)
                                    .get(),
                                builder: (context, shipperSnapshot) {
                                  if (shipperSnapshot.connectionState == ConnectionState.waiting) {
                                    return const CircularProgressIndicator();
                                  }
                                  if (shipperSnapshot.hasError || !shipperSnapshot.hasData || !shipperSnapshot.data!.exists) {
                                    return ExpansionTile(
                                      title: Text('Order #$randomOrderId'),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text('Shipper: Unknown'),
                                              Text('Cost: \$${num.tryParse(order['cost']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'}'),
                                              Text('Distance: ${num.tryParse(order['distance']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'} km'),
                                              Text('Weight: ${num.tryParse(order['weight']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'} kg'),
                                              Text(
                                                'Pickup: ${pickup != null ? '${pickup.latitude.toStringAsFixed(3)}, ${pickup.longitude.toStringAsFixed(3)}' : 'N/A'}',
                                              ),
                                              Text(
                                                'Dropoff: ${dropoff != null ? '${dropoff.latitude.toStringAsFixed(3)}, ${dropoff.longitude.toStringAsFixed(3)}' : 'N/A'}',
                                              ),
                                              Text('Notes: ${order['notes'] ?? 'N/A'}'),
                                              Text('Governorate: ${order['governorate'] ?? 'N/A'}'),
                                              Text('Delivery Date: ${order['deliveryDate'] ?? 'N/A'}'),
                                              Text('Scheduled Date: ${order['timestamp']?.toDate().toIso8601String().split('T')[0] ?? 'N/A'}'),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                children: [
                                                  ElevatedButton(
                                                    onPressed: () => _showConfirmationDialog(
                                                      orderId: docId,
                                                      order: order,
                                                      isAccepting: true,
                                                    ),
                                                    child: Text(isArabicNotifier.value ? 'قبول' : 'Accept'),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () => _showConfirmationDialog(
                                                      orderId: docId,
                                                      order: order,
                                                      isAccepting: false,
                                                    ),
                                                    child: Text(isArabicNotifier.value ? 'رفض' : 'Deny'),
                                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }
                                  final shipperData = shipperSnapshot.data!.data() as Map<String, dynamic>?;
                                  final shipperName = shipperData?['fullName'] as String? ?? 'Unknown';

                                  return ExpansionTile(
                                    title: Text('Order #$randomOrderId'),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(16.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Shipper: $shipperName'),
                                            Text('Cost: \$${num.tryParse(order['cost']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'}'),
                                            Text('Distance: ${num.tryParse(order['distance']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'} km'),
                                            Text('Weight: ${num.tryParse(order['weight']?.toString() ?? '0')?.toStringAsFixed(3) ?? 'N/A'} kg'),
                                            Text(
                                              'Pickup: ${pickup != null ? '${pickup.latitude.toStringAsFixed(3)}, ${pickup.longitude.toStringAsFixed(3)}' : 'N/A'}',
                                            ),
                                            Text(
                                              'Dropoff: ${dropoff != null ? '${dropoff.latitude.toStringAsFixed(3)}, ${dropoff.longitude.toStringAsFixed(3)}' : 'N/A'}',
                                            ),
                                            Text('Notes: ${order['notes'] ?? 'N/A'}'),
                                            Text('Governorate: ${order['governorate'] ?? 'N/A'}'),
                                            Text('Delivery Date: ${order['deliveryDate'] ?? 'N/A'}'),
                                            Text('Scheduled Date: ${order['timestamp']?.toDate().toIso8601String().split('T')[0] ?? 'N/A'}'),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: [
                                                ElevatedButton(
                                                  onPressed: () => _showConfirmationDialog(
                                                    orderId: docId,
                                                    order: order,
                                                    isAccepting: true,
                                                  ),
                                                  child: Text(isArabicNotifier.value ? 'قبول' : 'Accept'),
                                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () => _showConfirmationDialog(
                                                    orderId: docId,
                                                    order: order,
                                                    isAccepting: false,
                                                  ),
                                                  child: Text(isArabicNotifier.value ? 'رفض' : 'Deny'),
                                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CurrentOrders(
            onDeliver: ({bool isAccepting = false, bool isDelivering = true, Map<String, dynamic> order = const {}, String orderId = ''}) {
              return Future.value(_showConfirmationDialog(
                orderId: orderId,
                order: order,
                isAccepting: isAccepting,
                isDelivering: isDelivering,
              ));
            },
            onMarkAsDelivered: (String orderId) => _markAsDelivered(orderId, {}), // Placeholder; adjust if order data is needed
          ),
          driverProfile(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: isArabicNotifier.value ? 'الرئيسية' : 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: isArabicNotifier.value ? 'الشحنات الحالية' : 'Current Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: isArabicNotifier.value ? 'الملف الشخصي' : 'Profile',
          ),
        ],
      ),
    );
  }
}

class ImageSlideshow extends StatefulWidget {
  final PageController pageController;
  final int currentPage;

  const ImageSlideshow({required this.pageController, required this.currentPage, super.key});

  @override
  State<ImageSlideshow> createState() => _ImageSlideshowState();
}

class _ImageSlideshowState extends State<ImageSlideshow> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.pageController.hasClients) {
        widget.pageController.jumpToPage(widget.currentPage);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8.0,
      borderRadius: BorderRadius.circular(20.0),
      child: SizedBox(
        height: 200,
        child: PageView.builder(
          controller: widget.pageController,
          onPageChanged: (index) {
            setState(() {});
          },
          itemCount: 2,
          itemBuilder: (context, index) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                index == 0
                    ? 'assets/pictures/MAINbanner2.PNG'
                    : 'assets/pictures/MAINbanner1.PNG',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.grey);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
