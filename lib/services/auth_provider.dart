import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String _user = "";
  String get user => _user;

  void setUser(String username) {
    _user = username;
    notifyListeners();
  }

  void clearUser() {
    _user = "";
    notifyListeners();
  }
}
