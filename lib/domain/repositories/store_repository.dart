import '../../models/checkout_details.dart';
import '../../models/product.dart';
import '../../models/store_order.dart';
import '../../models/store_user.dart';
import '../../models/store_voucher.dart';

/// Kontrak domain untuk seluruh kebutuhan data utama toko.
/// ViewModel hanya bergantung pada abstraksi ini, bukan SQLite atau HTTP.
abstract interface class StoreRepositoryContract {
  Future<void> initialize();
  Future<int?> savedSessionUserId();
  Future<void> saveSession(int userId);
  Future<void> clearSession();
  Future<StoreUser?> userById(int id);
  Future<StoreUser?> login(String email, String password);
  Future<String?> register(String name, String email, String password);
  Future<List<Product>> getProducts();
  Future<List<StoreUser>> getUsers();
  Future<List<StoreVoucher>> getVouchers();
  Future<Set<String>> getClaimedVouchers(int userId);
  Future<Set<String>> getUsedVouchers(int userId);
  Future<Set<String>> getFavorites(int userId);
  Future<void> setFavorite(int userId, String productId, bool isFavorite);
  Future<void> updateProfilePhoto(int userId, String? base64Photo);
  Future<SavedCheckoutProfile?> getSavedCheckoutProfile(int userId);
  Future<Map<String, int>> getCart(int userId);
  Future<void> setCartQuantity(int userId, String productId, int quantity);
  Future<void> claimVoucher(int userId, String code);
  Future<void> setVoucherActive(String code, bool isActive);
  Future<void> addStock(String productId, int quantity);
  Future<List<StoreOrder>> getOrders({int? userId});
  Future<void> checkout(
    int userId, {
    String? voucherCode,
    required CheckoutDetails details,
  });
}

