import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shahen/main.dart';

// Color constants
const gold = Color.fromARGB(255, 212, 175, 55);

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final _cardNumberController = TextEditingController();
  final _expiryDateController = TextEditingController();
  final _cvvController = TextEditingController();
  final _cardholderNameController = TextEditingController();
  final _depositAmountController = TextEditingController();
  double _currentBalance = 0.0; // Initialize balance to 0
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCurrentBalance();
  }

  // Fetch current balance from Firestore
  Future<void> _fetchCurrentBalance() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        final doc = await FirebaseFirestore.instance
            .collection('wallet_info')
            .doc(userId)
            .get();
        if (doc.exists) {
          setState(() {
            _currentBalance = (doc.data()?['balance'] as num?)?.toDouble() ?? 0.0;
          });
        }
      }
    } catch (e) {
      print('Error fetching balance: $e');
    }
  }

  // Process payment and update balance in Firestore
  Future<void> _processPayment() async {
    final cardNumber = _cardNumberController.text.trim();
    final expiryDate = _expiryDateController.text.trim();
    final cvv = _cvvController.text.trim();
    final cardholderName = _cardholderNameController.text.trim();
    final depositAmount = double.tryParse(_depositAmountController.text.trim());

    // Validate inputs
    if (cardNumber.isEmpty || expiryDate.isEmpty || cvv.isEmpty || cardholderName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value ? 'يرجى ملء جميع حقول البطاقة' : 'Please fill in all card fields',
          ),
        ),
      );
      return;
    }
    if (depositAmount == null || depositAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'يرجى إدخال مبلغ إيداع صالح (أكبر من 0)'
                : 'Please enter a valid deposit amount (greater than 0)',
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabicNotifier.value ? 'لم يتم العثور على مستخدم مسجل' : 'No user is logged in',
            ),
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      // Update balance
      final newBalance = _currentBalance + depositAmount;

      // Save wallet info to Firestore under userId
      await FirebaseFirestore.instance.collection('wallet_info').doc(userId).set({
        'userId': userId,
        'cardNumber': cardNumber,
        'expiryDate': expiryDate,
        'cvv': cvv,
        'cardholderName': cardholderName,
        'balance': newBalance,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Update local balance
      setState(() {
        _currentBalance = newBalance;
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value
                ? 'تم إضافة ${depositAmount.toStringAsFixed(2)} دينار بنجاح!'
                : 'Successfully added ${depositAmount.toStringAsFixed(2)} JOD!',
          ),
        ),
      );

      // Clear fields
      _cardNumberController.clear();
      _expiryDateController.clear();
      _cvvController.clear();
      _cardholderNameController.clear();
      _depositAmountController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabicNotifier.value ? 'فشل في معالجة الدفع: $e' : 'Payment processing failed: $e',
          ),
        ),
      );
      print('Error saving wallet info: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _cardholderNameController.dispose();
    _depositAmountController.dispose();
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
              title: Text(
                isArabic ? 'المحفظة' : 'Wallet',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w300,
                ),
              ),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              actions: [
                IconButton(
                  icon: const Icon(Icons.language, color: gold),
                  onPressed: () => isArabicNotifier.value = !isArabicNotifier.value,
                  tooltip: isArabic ? 'English' : 'العربية',
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'أدخل معلومات بطاقتك' : 'Enter Your Card Information',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    // Current Balance Field
                    Text(
                      isArabic
                          ? 'الرصيد الحالي: ${_currentBalance.toStringAsFixed(2)} دينار'
                          : 'Current Balance: ${_currentBalance.toStringAsFixed(2)} JOD',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: gold),
                    ),
                    const SizedBox(height: 20),
                    // Deposit Amount Field
                    TextField(
                      controller: _depositAmountController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'مبلغ الإيداع' : 'Deposit Amount',
                        hintText: isArabic ? 'مثال: 50.00' : 'e.g., 50.00',
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: gold),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 16),
                    // Card Number Field
                    TextField(
                      controller: _cardNumberController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'رقم البطاقة' : 'Card Number',
                        hintText: isArabic ? '1234 5678 9876 5432' : '1234 5678 9876 5432',
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: gold),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 16,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 16),
                    // Expiry Date and CVV Row
                    Row(
                      mainAxisAlignment: isArabic ? MainAxisAlignment.end : MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _expiryDateController,
                            decoration: InputDecoration(
                              labelText: isArabic ? 'تاريخ الانتهاء (MM/YY)' : 'Expiry Date (MM/YY)',
                              hintText: isArabic ? 'MM/YY' : 'MM/YY',
                              border: const OutlineInputBorder(),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: gold),
                              ),
                              labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 5,
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,2}/?\d{0,2}'))],
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _cvvController,
                            decoration: InputDecoration(
                              labelText: isArabic ? 'CVV' : 'CVV',
                              hintText: isArabic ? '123' : '123',
                              border: const OutlineInputBorder(),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: gold),
                              ),
                              labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                            ),
                            keyboardType: TextInputType.number,
                            maxLength: 3,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Cardholder Name Field
                    TextField(
                      controller: _cardholderNameController,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'اسم حامل البطاقة' : 'Cardholder Name',
                        hintText: isArabic ? 'مثال: محمد أحمد' : 'e.g., Ahmad Mustafa',
                        border: const OutlineInputBorder(),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide(color: gold),
                        ),
                        labelStyle: const TextStyle(color: Color.fromARGB(255, 48, 25, 52)),
                      ),
                      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                    ),
                    const SizedBox(height: 20),
                    // Add Balance Button
                    Center(
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _processPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: const Color.fromARGB(255, 48, 25, 52),
                          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                                isArabic ? 'إضافة الرصيد' : 'Add Balance',
                                style: const TextStyle(fontSize: 16),
                              ),
                      ),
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