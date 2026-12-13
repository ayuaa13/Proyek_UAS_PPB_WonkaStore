import 'dart:convert';

class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
  });
  final String productId;
  final String name;
  final int quantity;
  final int price;

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: json['productId'] as String,
    name: json['name'] as String,
    quantity: (json['quantity'] as num).toInt(),
    price: (json['price'] as num).toInt(),
  );
}

class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.userId,
    required this.userName,
    required this.createdAt,
    required this.subtotal,
    required this.discount,
    required this.total,
    required this.voucherCode,
    required this.status,
    required this.items,
    this.phone,
    this.addressLine,
    this.provinceName,
    this.regencyName,
    this.districtName,
    this.villageName,
    this.paymentMethod,
    this.latitude,
    this.longitude,
  });

  final int id;
  final int userId;
  final String userName;
  final DateTime createdAt;
  final int subtotal;
  final int discount;
  final int total;
  final String? voucherCode;
  final String status;
  final List<OrderLine> items;
  final String? phone;
  final String? addressLine;
  final String? provinceName;
  final String? regencyName;
  final String? districtName;
  final String? villageName;
  final String? paymentMethod;
  final double? latitude;
  final double? longitude;

  String get fullShippingAddress => [
    addressLine,
    villageName,
    districtName,
    regencyName,
    provinceName,
  ].where((part) => part != null && part.trim().isNotEmpty).join(', ');

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory StoreOrder.fromMap(Map<String, Object?> map) {
    final decoded = jsonDecode(map['items_json'] as String) as List<dynamic>;
    return StoreOrder(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      userName: map['user_name'] as String? ?? 'Pelanggan',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      subtotal: map['subtotal'] as int,
      discount: map['discount'] as int,
      total: map['total'] as int,
      voucherCode: map['voucher_code'] as String?,
      status: map['status'] as String,
      items: decoded
          .map((item) => OrderLine.fromJson(item as Map<String, dynamic>))
          .toList(),
      phone: map['phone'] as String?,
      addressLine: map['address_line'] as String?,
      provinceName: map['province_name'] as String?,
      regencyName: map['regency_name'] as String?,
      districtName: map['district_name'] as String?,
      villageName: map['village_name'] as String?,
      paymentMethod: map['payment_method'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }
}
