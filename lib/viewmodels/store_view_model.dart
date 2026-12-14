import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/checkout_details.dart';
import '../models/store_order.dart';
import '../models/store_user.dart';
import '../models/store_voucher.dart';
import '../domain/repositories/store_repository.dart';

class StoreViewModel extends ChangeNotifier {
  StoreViewModel(this._repository);
  final StoreRepositoryContract _repository;

  StoreUser? currentUser;
  List<Product> products = [];
  List<StoreUser> users = [];
  List<StoreVoucher> vouchers = [];
  List<StoreOrder> orders = [];
  Map<String, int> cart = {};
  Set<String> claimedVouchers = {};
  Set<String> usedVouchers = {};
  Set<String> favorites = {};

  bool isLoading = true;
  String? errorMessage;
  String? selectedVoucherCode;

  int get cartCount => cart.values.fold(0, (sum, quantity) => sum + quantity);
  int get cartSubtotal => cart.entries.fold(0, (sum, entry) {
    final product = productById(entry.key);
    return sum + (product == null ? 0 : product.price * entry.value);
  });
  Product? productById(String id) {
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<StoreOrder> get myOrders => currentUser == null
      ? []
      : orders.where((order) => order.userId == currentUser!.id).toList();

  StoreVoucher? get selectedVoucher {
    for (final voucher in vouchers) {
      if (voucher.code == selectedVoucherCode) return voucher;
    }
    return null;
  }

  int get currentDiscount =>
      selectedVoucher != null && claimedVouchers.contains(selectedVoucherCode)
      ? selectedVoucher!.discountFor(cartSubtotal)
      : 0;
  int get checkoutTotal => cartSubtotal - currentDiscount;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    try {
      await _repository.initialize();
      final sessionId = await _repository.savedSessionUserId();
      if (sessionId != null) {
        currentUser = await _repository.userById(sessionId);
      }

      await refresh();
    } catch (error) {
      errorMessage = 'Aplikasi gagal memuat data: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    products = await _repository.getProducts();
    vouchers = await _repository.getVouchers();
    orders = await _repository.getOrders();
    if (currentUser != null) {
      cart = await _repository.getCart(currentUser!.id);
      claimedVouchers = await _repository.getClaimedVouchers(currentUser!.id);
      usedVouchers = await _repository.getUsedVouchers(currentUser!.id);
      favorites = await _repository.getFavorites(currentUser!.id);
    }
    if (currentUser?.isAdmin ?? false) users = await _repository.getUsers();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    errorMessage = null;
    final user = await _repository.login(email, password);
    if (user == null) {
      errorMessage = 'Email atau kata sandi tidak sesuai.';
      notifyListeners();
      return false;
    }
    currentUser = user;
    selectedVoucherCode = null;
    await refresh();
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    errorMessage = await _repository.register(name, email, password);
    if (errorMessage != null) {
      notifyListeners();
      return false;
    }
    final sessionId = await _repository.savedSessionUserId();
    if (sessionId != null) currentUser = await _repository.userById(sessionId);
    await refresh();
    return true;
  }

  Future<void> logout() async {
    await _repository.clearSession();
    currentUser = null;
    cart = {};
    claimedVouchers = {};
    usedVouchers = {};
    favorites = {};
    selectedVoucherCode = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> changeCartQuantity(Product product, int delta) async {
    if (currentUser == null || currentUser!.isAdmin) return false;
    final current = cart[product.id] ?? 0;
    final next = current + delta;
    if (next > product.stock) {
      errorMessage = 'Stok ${product.name} tersisa ${product.stock}.';
      notifyListeners();
      return false;
    }
    await _repository.setCartQuantity(currentUser!.id, product.id, next);
    cart = await _repository.getCart(currentUser!.id);
    if (next <= 0 && selectedVoucherCode != null) selectedVoucherCode = null;
    notifyListeners();
    return true;
  }

  Future<void> setQuantity(Product product, int quantity) async {
    if (currentUser == null || currentUser!.isAdmin) return;
    if (quantity > product.stock) {
      throw Exception('Stok ${product.name} hanya ${product.stock}.');
    }
    await _repository.setCartQuantity(currentUser!.id, product.id, quantity);
    cart = await _repository.getCart(currentUser!.id);
    notifyListeners();
  }

  Future<void> toggleFavorite(Product product) async {
    if (currentUser == null || currentUser!.isAdmin) return;
    final shouldFavorite = !favorites.contains(product.id);
    await _repository.setFavorite(currentUser!.id, product.id, shouldFavorite);
    favorites = await _repository.getFavorites(currentUser!.id);
    notifyListeners();
  }

  Future<void> updateProfilePhoto(String? base64Photo) async {
    if (currentUser == null) return;
    await _repository.updateProfilePhoto(currentUser!.id, base64Photo);
    currentUser = await _repository.userById(currentUser!.id);
    notifyListeners();
  }

  Future<SavedCheckoutProfile?> savedCheckoutProfile() async {
    if (currentUser == null) return null;
    return _repository.getSavedCheckoutProfile(currentUser!.id);
  }

  Future<void> claimVoucher(StoreVoucher voucher) async {
    if (currentUser == null || currentUser!.isAdmin) return;
    if (!voucher.isActive || DateTime.now().isAfter(voucher.expiresAt)) return;

    if (!claimedVouchers.contains(voucher.code)) {
      await _repository.claimVoucher(currentUser!.id, voucher.code);
      claimedVouchers = await _repository.getClaimedVouchers(currentUser!.id);
    }

    // Voucher yang diklaim langsung dipilih agar potongannya muncul pada checkout.
    if (!usedVouchers.contains(voucher.code)) {
      selectedVoucherCode = voucher.code;
    }
    notifyListeners();
  }

  void selectVoucher(String? code) {
    selectedVoucherCode = code;
    notifyListeners();
  }

  Future<void> checkout(CheckoutDetails details) async {
    if (currentUser == null) return;
    try {
      await _repository.checkout(
        currentUser!.id,
        voucherCode: selectedVoucherCode,
        details: details,
      );
      selectedVoucherCode = null;
      errorMessage = null;
      await refresh();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addStock(Product product, int quantity) async {
    if (quantity <= 0) return;
    await _repository.addStock(product.id, quantity);
    await refresh();
  }

  Future<void> toggleVoucher(StoreVoucher voucher) async {
    await _repository.setVoucherActive(voucher.code, !voucher.isActive);
    await refresh();
  }

  List<StoreOrder> ordersForRange(DateTime start, DateTime end) =>
      orders.where((order) {
        final date = order.createdAt;
        return !date.isBefore(start) && date.isBefore(end);
      }).toList();

  int revenueFor(List<StoreOrder> list) =>
      list.fold(0, (sum, order) => sum + order.total);
  int unitsFor(List<StoreOrder> list) =>
      list.fold(0, (sum, order) => sum + order.itemCount);
}

//
