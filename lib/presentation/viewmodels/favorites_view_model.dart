import 'package:flutter/foundation.dart';

import '../../models/product.dart';
import '../../viewmodels/store_view_model.dart';

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this._store) {
    _store.addListener(_relay);
  }

  final StoreViewModel _store;
  void _relay() => notifyListeners();
  Set<String> get ids => _store.favorites;
  List<Product> get favoriteProducts =>
      _store.products.where((product) => ids.contains(product.id)).toList();
  bool isFavorite(Product product) => ids.contains(product.id);
  Future<void> toggle(Product product) => _store.toggleFavorite(product);
  @override
  void dispose() {
    _store.removeListener(_relay);
    super.dispose();
  }
}

//
