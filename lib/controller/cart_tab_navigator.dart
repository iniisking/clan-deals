import 'package:flutter/foundation.dart';

class CartTabNavigator extends ChangeNotifier {
  int? _requestedTab;

  int? get requestedTab => _requestedTab;

  void requestNavigateToCart() {
    _requestedTab = 1;
    notifyListeners();
  }

  void clearRequest() {
    _requestedTab = null;
    notifyListeners();
  }
}
