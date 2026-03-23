import 'package:flutter/material.dart';

class NavigationProvider with ChangeNotifier {
  bool _isCollapsed = false;

  bool get isCollapsed => _isCollapsed;

  void toggleDrawer() {
    _isCollapsed = !_isCollapsed;
    notifyListeners();
  }
}
