import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shahen/pages/Shipper/TrackingMap.dart';
import 'package:shahen/pages/Shipper/orderHistory.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shahen/main.dart';
import 'package:url_launcher/url_launcher.dart';

class ShipperHome extends StatefulWidget {
  const ShipperHome({super.key});

  @override
  State<ShipperHome> createState() => _ShipperHomeState();
}

class _ShipperHomeState extends State<ShipperHome> {
  final List<String> _notifications = [
    'Your shipment has been scheduled.',
    'Your shipment is on the way!',
    'Your package was delivered.',
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedIndex = 0;
  late StreamSubscription<QuerySnapshot> _orderSubscription;

  @override
  void initState() {
    super.initState();
    _startImageSlideshow();
    _setupOrderListener(); // Listen for order status changes
  }

  @override
  void dispose() {
    _pageController.dispose();
    _orderSubscription.cancel(); // Clean up subscription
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

  void _setupOrderListener() {
    _orderSubscription = FirebaseFirestore.instance
        .collection('orders')
        .where('shipperId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
        .snapshots()
        .listen((snapshot) {
      for (var doc in snapshot.docChanges) {
        if (doc.type == DocumentChangeType.modified && doc.doc.data()?['status'] == 'shipped') {
          setState(() {
            _notifications.insert(0, 'Your package was delivered on ${DateTime.now().toLocal()}');
            if (_notifications.length > 3) _notifications.removeLast(); // Limit to 3 notifications
          });
          _showNotifications(); // Trigger notification dialog
        }
      }
    }, onError: (error) {
      print('Order listener error: $error');
    });
  }

  Widget _buildServiceRectangle(double width, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 100,
        margin: const EdgeInsets.all(4.0),
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 49, 78, 117),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceRectangleWidth = (MediaQuery.of(context).size.width - 42) / 3;

    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return ValueListenableBuilder<String>(
          valueListenable: accountTypeNotifier,
          builder: (context, userType, child) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  isArabic ? 'شاحن' : 'Shahen',
                  style: const TextStyle(color: Colors.white),
                ),
                centerTitle: true,
                backgroundColor: const Color.fromARGB(255, 2, 36, 68),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: _showNotifications,
                    tooltip: isArabic ? 'الإشعارات' : 'Notifications',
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
                        'Shipper Menu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings),
                      title: Text(isArabic ? 'الإعدادات' : 'Settings'),
                      onTap: () {
                        Navigator.pushNamed(context, '/settings');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.account_circle),
                      title: Text(isArabic ? 'الملف الشخصي' : 'Profile'),
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.account_balance_wallet),
                      title: Text(isArabic ? 'المحفظة' : 'Wallet'),
                      onTap: _openWallet,
                    ),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: Text(isArabic ? 'دعم العملاء' : 'Customer Support'),
                      onTap: _openWhatsApp,
                    ),
                    ListTile(
                      leading: const Icon(Icons.question_answer),
                      title: Text(isArabic ? 'الأسئلة الشائعة' : 'FAQs'),
                      onTap: () {
                        Navigator.pushNamed(context, '/FAQs');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.exit_to_app),
                      title: Text(isArabic ? 'تسجيل الخروج' : 'Logout'),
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
                              _buildServiceRectangle(
                                serviceRectangleWidth,
                                Icons.add,
                                isArabic ? 'طلب خدمة نقل جديدة' : 'Schedule Delivery',
                                () => Navigator.pushNamed(context, '/schedule_delivery_map'),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                isArabic ? ' :الطلبات الحالية' : 'Current Orders :',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('orders')
                                    .where('shipperId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                                    .where('status', whereIn: ['pending']) // Exclude 'shipped'
                                    .snapshots(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) {
                                    return const CircularProgressIndicator();
                                  }
                                  if (snapshot.hasError) {
                                    return Text('Error: ${snapshot.error}');
                                  }
                                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                    return const Text('No current orders found');
                                  }
                                  final orders = snapshot.data!.docs.map((doc) => {
                                    ...doc.data() as Map<String, dynamic>,
                                    'docId': doc.id,
                                  }).toList();
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: orders.length,
                                    itemBuilder: (context, index) {
                                      final order = orders[index];
                                      final pickup = order['pickupLocation'] as GeoPoint?;
                                      final dropoff = order['dropoffLocation'] as GeoPoint?;
                                      final deliveryDate = order['deliveryDate'] as String?;
                                      final randomOrderId = 1 + (index % 10000);
                                      final status = order['status'] as String?;

                                      return Card(
                                        elevation: 5,
                                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        child: Column(
                                          children: [
                                            // Progress Bar
                                            Container(
                                              padding: const EdgeInsets.all(8.0),
                                              child: LinearProgressIndicator(
                                                value: status == 'shipping'
                                                    ? 0.5
                                                    : 0.0,
                                                backgroundColor: Colors.grey[300],
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  status == 'shipping'
                                                      ? Colors.orange
                                                      : Colors.red,
                                                ),
                                                minHeight: 10,
                                              ),
                                            ),
                                            ExpansionTile(
                                              title: Text('Order #$randomOrderId'),
                                              subtitle: Text(
                                                '${isArabic ? 'الحالة' : 'Status'}: ${status == 'pending' ? (isArabic ? 'قيد الانتظار' : 'Pending') : (status == 'shipping' ? (isArabic ? 'قيد الشحن' : 'Shipping') : status ?? 'N/A')}\n'
                                                '${isArabic ? 'التكلفة' : 'Cost'}: ${order['cost']?.toStringAsFixed(2) ?? 'N/A'}\n'
                                                '${isArabic ? 'تاريخ التسليم' : 'Delivery Date'}: ${deliveryDate ?? 'N/A'}',
                                              ),
                                              children: [
                                                ListTile(
                                                  title: Text('${isArabic ? 'موقع الالتقاط' : 'Pickup'}: ${pickup?.latitude}, ${pickup?.longitude}'),
                                                ),
                                                ListTile(
                                                  title: Text('${isArabic ? 'موقع التسليم' : 'Drop-off'}: ${dropoff?.latitude}, ${dropoff?.longitude}'),
                                                ),
                                                ListTile(
                                                  title: Text('${isArabic ? 'الوزن' : 'Weight'}: ${order['weight'] ?? 'N/A'} kg'),
                                                ),
                                                ListTile(
                                                  title: Text('${isArabic ? 'الملاحظات' : 'Notes'}: ${order['notes'] ?? 'N/A'}'),
                                                ),
                                                if (pickup != null && dropoff != null)
                                                  ListTile(
                                                    trailing: IconButton(
                                                      icon: const Icon(Icons.map),
                                                      onPressed: () {
                                                        Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (context) => TrackingMap(
                                                              orderId: order['orderId'],
                                                              latitude: dropoff.latitude,
                                                              longitude: dropoff.longitude,
                                                            ),
                                                          ),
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
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  orderHistory(), // Order History tab
                ],
              ),
              bottomNavigationBar: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home),
                    label: isArabic ? 'الرئيسية' : 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.history),
                    label: isArabic ? 'سجل الطلبات' : 'Order History',
                  ),
                ],
              ),
            );
          },
        );
      },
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