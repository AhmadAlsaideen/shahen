import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shahen/main.dart';

class DeliveryHistoryPage extends StatefulWidget {
  const DeliveryHistoryPage({super.key});

  @override
  State<DeliveryHistoryPage> createState() => _DeliveryHistoryPageState();
}

class _DeliveryHistoryPageState extends State<DeliveryHistoryPage> {
  List<String> _deliveryHistory = [];

  @override
  void initState() {
    super.initState();
    _loadDeliveryHistory();
  }

  Future<void> _loadDeliveryHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _deliveryHistory = prefs.getStringList('delivery_history') ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              isArabic ? 'سجل الشحنات' : 'Delivery History',
              style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w300),
            ),
            centerTitle: true,
            backgroundColor: const Color.fromARGB(255, 2, 36, 68), // Dark blue
          ),
          body: _deliveryHistory.isEmpty
              ? Center(child: Text(isArabic ? 'لا يوجد سجل شحنات' : 'No delivery history', style: TextStyle(color: Color.fromARGB(255, 2, 36, 68)))) // Dark blue
              : ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: _deliveryHistory.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(_deliveryHistory[index], style: const TextStyle(color: Colors.black)),
                      tileColor: index % 2 == 0 ? Colors.grey[200] : null,
                    );
                  },
                ),
        );
      },
    );
  }
}