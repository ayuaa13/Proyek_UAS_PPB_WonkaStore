import 'package:flutter/foundation.dart';

import '../../models/product.dart';
import '../../models/store_voucher.dart';
import '../../viewmodels/store_view_model.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._store) {
    _store.addListener(_relay);
  }

  final StoreViewModel _store;
  void _relay() => notifyListeners();
  List<Product> get featuredProducts => _store.products.take(4).toList();
  List<StoreVoucher> get vouchers => _store.vouchers;
  int get activeVoucherCount =>
      _store.vouchers.where((voucher) => voucher.isActive).length;
  @override
  void dispose() {
    _store.removeListener(_relay);
    super.dispose();
  }
}

//
