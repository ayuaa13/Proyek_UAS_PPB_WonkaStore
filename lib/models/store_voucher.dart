class StoreVoucher {
  const StoreVoucher({
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.minPurchase,
    required this.maxDiscount,
    required this.expiresAt,
    required this.isActive,
  });

  final String code;
  final String title;
  final String description;
  final String discountType;
  final int discountValue;
  final int minPurchase;
  final int maxDiscount;
  final DateTime expiresAt;
  final bool isActive;

  bool get isPercent => discountType == 'percent';

  int discountFor(int subtotal) {
    if (subtotal < minPurchase || !isActive || DateTime.now().isAfter(expiresAt)) return 0;
    if (isPercent) {
      final calculated = (subtotal * discountValue / 100).round();
      return maxDiscount > 0 ? calculated.clamp(0, maxDiscount) : calculated;
    }
    return discountValue.clamp(0, subtotal);
  }

  factory StoreVoucher.fromMap(Map<String, Object?> map) => StoreVoucher(
        code: map['code'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        discountType: map['discount_type'] as String,
        discountValue: map['discount_value'] as int,
        minPurchase: map['min_purchase'] as int,
        maxDiscount: map['max_discount'] as int,
        expiresAt: DateTime.tryParse(map['expires_at'] as String? ?? '') ?? DateTime(2030),
        isActive: (map['is_active'] as int? ?? 0) == 1,
      );
}
