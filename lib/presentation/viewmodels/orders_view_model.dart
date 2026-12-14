import 'package:flutter/foundation.dart';

import '../../models/store_order.dart';
import '../../viewmodels/store_view_model.dart';

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._store) {
    _store.addListener(_relay);
  }

  final StoreViewModel _store;
  void _relay() => notifyListeners();
  List<StoreOrder> get orders => _store.myOrders;
  @override
  void dispose() {
    _store.removeListener(_relay);
    super.dispose();
  }
}

//
