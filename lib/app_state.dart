import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  bool _needsRefresh = false;

  bool get needsRefresh => _needsRefresh;

  void triggerRefresh() {
    _needsRefresh = !_needsRefresh;
    notifyListeners();
  }
}
