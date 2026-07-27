import 'package:flutter/material.dart';

class FAQs extends StatelessWidget {
  // Constructor with the correct syntax
   FAQs({super.key});

  // List of FAQs
  final List<Map<String, String>> faqs = [
    {
      "question": "How can I schedule a delivery?",
      "answer": "To schedule a delivery, go to 'Schedule Delivery' from the home screen, enter the details of the delivery, and submit the request."
    },
    {
      "question": "What should I do if my shipment is delayed?",
      "answer": "If your shipment is delayed, you can check the status in 'My Orders'. If there are issues, contact our support team for assistance."
    },
    {
      "question": "How can I contact customer support?",
      "answer": "You can contact customer support by clicking on 'Customer Support' in the menu. You will be redirected to WhatsApp to chat with us."
    },
    {
      "question": "How do I change my account details?",
      "answer": "To change your account details, go to 'Profile' in the menu and update your information."
    },
    {
      "question": "How can I track my deliveries?",
      "answer": "To track your deliveries, go to 'Track Delivery' in the menu, and enter the tracking number or status."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FAQs'),
        backgroundColor: const Color.fromARGB(255, 2, 36, 68),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: faqs.length,
          itemBuilder: (context, index) {
            return ExpansionTile(
              title: Text(
                faqs[index]["question"]!,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    faqs[index]["answer"]!,
                    style: TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
