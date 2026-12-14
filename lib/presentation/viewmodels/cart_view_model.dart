import 'package:flutter/foundation.dart';

import '../../models/product.dart';
import '../../viewmodels/store_view_model.dart';

class CartViewModel extends ChangeNotifier {
  CartViewModel(this._store) {
    _store.addListener(_relay);
  }

  final StoreViewModel _store;
  void _relay() => notifyListeners();
  Map<String, int> get cart => _store.cart;
  int get cartCount => _store.cartCount;
  int get subtotal => _store.cartSubtotal;
  Product? productById(String id) => _store.productById(id);
  Future<bool> changeQuantity(Product product, int delta) =>
      _store.changeCartQuantity(product, delta);
  @override
  void dispose() {
    _store.removeListener(_relay);
    super.dispose();
  }
}


