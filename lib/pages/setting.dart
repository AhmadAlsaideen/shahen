import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shahen/main.dart';

// Color constants (redefined here for reference, already in main.dart)
const gold = Color.fromARGB(255, 212, 175, 55);

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? false;
      isArabicNotifier.value = prefs.getBool('is_arabic') ?? false;
      isDarkModeNotifier.value = prefs.getBool('is_dark_mode') ?? false;
    });
  }

  Future<void> _saveSettings({bool? notificationsEnabled, bool? darkMode, bool? isArabic}) async {
    final prefs = await SharedPreferences.getInstance();
    if (notificationsEnabled != null) {
      await prefs.setBool('notifications_enabled', notificationsEnabled);
      setState(() {
        _notificationsEnabled = notificationsEnabled;
      });
    }
    if (darkMode != null) {
      await prefs.setBool('is_dark_mode', darkMode);
      isDarkModeNotifier.value = darkMode;
    }
    if (isArabic != null) {
      await prefs.setBool('is_arabic', isArabic);
      isArabicNotifier.value = isArabic;
      setState(() {}); // Force immediate UI rebuild
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              isArabic ? 'الإعدادات' : 'Settings',
            ),
            centerTitle: true,
            backgroundColor: const Color.fromARGB(255, 2, 36, 68),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  title: Text(
                    isArabic ? 'الإشعارات' : 'Notifications',
                  ),
                  value: _notificationsEnabled,
                  activeColor: gold,
                  onChanged: (value) => _saveSettings(notificationsEnabled: value),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: isDarkModeNotifier,
                  builder: (context, isDarkMode, child) {
                    return SwitchListTile(
                      title: Text(
                        isArabic ? 'الوضع المظلم' : 'Dark Mode',
                      ),
                      value: isDarkMode,
                      activeColor: gold,
                      onChanged: (value) => _saveSettings(darkMode: value),
                    );
                  },
                ),
                const SizedBox(height: 16.0),
                Text(
                  isArabic ? 'اللغة' : 'Language',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                DropdownButton<String>(
                  value: isArabic ? 'Arabic' : 'English',
                  isExpanded: true,
                  style: Theme.of(context).textTheme.bodyLarge,
                  dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                  items: const [
                    DropdownMenuItem(
                      value: 'Arabic',
                      child: Text('Arabic'),
                    ),
                    DropdownMenuItem(
                      value: 'English',
                      child: Text('English'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == 'Arabic') {
                      _saveSettings(isArabic: true);
                    } else {
                      _saveSettings(isArabic: false);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}