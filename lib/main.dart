import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shahen/pages/CurrentOrders.dart';
import 'package:shahen/pages/DriverHome.dart';
import 'package:shahen/pages/Shipper/FAQs.dart';
import 'package:shahen/pages/Shipper/ShipperHome.dart';
import 'package:shahen/pages/Shipper/orderHistory.dart';
import 'package:shahen/pages/Shipper/scheduleDeliveryMap.dart';
import 'package:shahen/pages/Shipper/walletPage.dart';
import 'package:shahen/pages/driverProfile.dart';
import 'package:shahen/pages/registration/driver_signup.dart';
import 'package:shahen/pages/registration/truck_registration.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shahen/pages/registration/shipper_signup.dart';
import 'package:shahen/pages/registration/signup.dart';
import 'package:shahen/pages/registration/logIn.dart';
import 'package:shahen/pages/profile.dart';
import 'package:shahen/pages/delivery_history.dart';
import 'package:shahen/pages/setting.dart';

// Color constants
const darkBlue = Color.fromARGB(255, 2, 36, 68); // Dark Blue
const gold = Color.fromARGB(255, 212, 175, 55); // Gold
const lightBackground = Color.fromARGB(255, 255, 255, 255); // Light Background
const darkBackground = Color.fromARGB(255, 30, 30, 30); // Dark Background

// Global notifiers
final ValueNotifier<bool> isArabicNotifier = ValueNotifier<bool>(false);
final ValueNotifier<String> accountTypeNotifier = ValueNotifier<String>('customer');
final ValueNotifier<bool> isDarkModeNotifier = ValueNotifier<bool>(false);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Load initial settings
  final prefs = await SharedPreferences.getInstance();
  final savedDarkMode = prefs.getBool('is_dark_mode') ?? false;
  final savedLanguage = prefs.getString('language') ?? 'en'; // Default to English

  isDarkModeNotifier.value = savedDarkMode;
  isArabicNotifier.value = savedLanguage == 'ar'; // Initialize based on saved language
  accountTypeNotifier.value = prefs.getString('account_type') ?? 'customer'; // Default to 'customer'

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiValueListenableBuilder(
      valueListenables: [isDarkModeNotifier, isArabicNotifier],
      builder: (context, values, child) {
        final isDarkMode = values[0] as bool;
        final isArabic = values[1] as bool;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Shahen App',
          theme: _buildThemeData(Brightness.light),
          darkTheme: _buildThemeData(Brightness.dark),
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          locale: isArabic ? const Locale('ar') : const Locale('en'),
          initialRoute: accountTypeNotifier.value == 'customer' ? '/login' : '/shipperHome',
          routes: {
            '/settings': (context) => const SettingsPage(),
            '/delivery_history': (context) => const DeliveryHistoryPage(),
            '/profile': (context) => const Profile(),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const SignupPage(),
            '/shipper_signup': (context) => const ShipperSignupPage(),
            '/driver_signup': (context) => const DriverSignupPage(),
            '/truck_registration': (context) => const TruckRegistrationPage(),
            '/shipperHome': (context) => const ShipperHome(),
            '/driverHome': (context) => const DriverHome(),
            '/FAQs': (context) => FAQs(),
            '/wallet': (context) => const WalletPage(),
            '/schedule_delivery_map': (context) => const ScheduleDeliveryMap(),
            '/order_history': (context) => orderHistory(),
            '/current_orders': (context) => CurrentOrders(
              onDeliver: ({required String orderId, required Map<String, dynamic> order, required bool isAccepting, bool isDelivering = false}) async {
                // Dummy implementation, to be handled by DriverHome
              },
              onMarkAsDelivered: (orderId) async {
                // Dummy implementation, to be handled by DriverHome
              },
            ),
            '/driver_profile': (context) => driverProfile(),
            '/vehicle_status': (context) => Placeholder(),
          },
        );
      },
    );
  }

  ThemeData _buildThemeData(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      primaryColor: darkBlue,
      colorScheme: isDark
          ? ColorScheme.dark(secondary: gold, surface: darkBackground)
          : ColorScheme.light(secondary: gold, surface: lightBackground),
      scaffoldBackgroundColor: isDark ? darkBackground : lightBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: darkBlue,
        elevation: 0,
        iconTheme: IconThemeData(color: gold),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 27,
          fontWeight: FontWeight.w300,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: darkBlue,
        selectedItemColor: gold,
        unselectedItemColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: darkBlue,
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: isDark ? Colors.white : Colors.black),
        bodyMedium: TextStyle(color: isDark ? Colors.white : Colors.black),
        titleLarge: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: isDark ? Colors.white : Colors.black),
        labelLarge: TextStyle(color: isDark ? Colors.white : Colors.black),
      ),
      iconTheme: IconThemeData(color: gold),
    );
  }
}

// Custom MultiValueListenableBuilder to listen to multiple ValueNotifiers
class MultiValueListenableBuilder extends StatelessWidget {
  final List<ValueNotifier> valueListenables;
  final Widget Function(BuildContext, List<dynamic>, Widget?) builder;
  final Widget? child;

  const MultiValueListenableBuilder({
    super.key,
    required this.valueListenables,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<dynamic>>(
      valueListenable: _combineValueListenables(valueListenables),
      builder: builder,
      child: child,
    );
  }

  ValueNotifier<List<dynamic>> _combineValueListenables(List<ValueNotifier> listenables) {
    final combined = ValueNotifier<List<dynamic>>(listenableValues(listenables));
    for (var notifier in listenables) {
      notifier.addListener(() {
        combined.value = listenableValues(listenables);
      });
    }
    return combined;
  }

  List<dynamic> listenableValues(List<ValueNotifier> listenables) {
    return listenables.map((notifier) => notifier.value).toList();
  }
}