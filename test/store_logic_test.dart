import 'package:flutter_test/flutter_test.dart';
import 'package:wonka_store/models/product.dart';
import 'package:wonka_store/models/store_voucher.dart';
import 'package:wonka_store/models/checkout_details.dart';
import 'package:wonka_store/data/models/region_api_model.dart';
import 'package:wonka_store/models/store_order.dart';

void main() {
  group('Product model', () {
    test('reads a chocolate item from JSON', () {
      final product = Product.fromJson({
        'id': 'hoverchoc',
        'name': 'Hoverchoc',
        'tagline': 'A little taste of lift-off.',
        'description': 'Chocolate description',
        'price': 42000,
        'stock': 18,
        'category': 'Signature',
        'image': 'assets/images/hoverchoc.png',
      });
      expect(product.id, 'hoverchoc');
      expect(product.price, 42000);
      expect(product.stock, 18);
    });
  });

  group('Region API mapping', () {
    test('maps API code and name to a domain region', () {
      final region = RegionApiModel.fromJson({
        'id': '64',
        'name': 'Kalimantan Timur',
      }).toEntity();
      expect(region.code, '64');
      expect(region.name, 'Kalimantan Timur');
    });
  });

  group('Checkout address', () {
    test('combines detailed address and administrative regions', () {
      const details = CheckoutDetails(
        phone: '08123456789',
        addressLine: 'Jl. Wonka No. 8',
        provinceCode: '64',
        provinceName: 'Kalimantan Timur',
        regencyCode: '6472',
        regencyName: 'Kota Samarinda',
        districtCode: '6472010',
        districtName: 'Samarinda Ulu',
        villageCode: '6472010001',
        villageName: 'Air Hitam',
        paymentMethod: 'COD – Bayar di Tempat',
      );
      expect(
        details.fullAddress,
        'Jl. Wonka No. 8, Air Hitam, Samarinda Ulu, Kota Samarinda, Kalimantan Timur',
      );
    });
  });

  group('Voucher calculation', () {
    final percentVoucher = StoreVoucher(
      code: 'WONKA10',
      title: 'Sweet Welcome',
      description: '10 percent',
      discountType: 'percent',
      discountValue: 10,
      minPurchase: 100000,
      maxDiscount: 30000,
      expiresAt: DateTime(2030),
      isActive: true,
    );

    test('applies percentage discount when minimum is reached', () {
      expect(percentVoucher.discountFor(150000), 15000);
    });

    test('limits percentage discount to maximum cap', () {
      expect(percentVoucher.discountFor(500000), 30000);
    });

    test('does not apply discount below minimum purchase', () {
      expect(percentVoucher.discountFor(90000), 0);
    });
  });

  group('Admin shipping information', () {
    test('combines saved delivery fields for admin order details', () {
      final order = StoreOrder(
        id: 17,
        userId: 4,
        userName: 'Wonka Customer',
        createdAt: DateTime(2026, 12, 7),
        subtotal: 120000,
        discount: 12000,
        total: 108000,
        voucherCode: 'WONKA10',
        status: 'Diproses',
        items: const [],
        phone: '081234567890',
        addressLine: 'Jl. Cokelat No. 8',
        villageName: 'Air Hitam',
        districtName: 'Samarinda Ulu',
        regencyName: 'Kota Samarinda',
        provinceName: 'Kalimantan Timur',
        paymentMethod: 'COD – Bayar di Tempat',
        latitude: -0.5021,
        longitude: 117.1537,
      );

      expect(
        order.fullShippingAddress,
        'Jl. Cokelat No. 8, Air Hitam, Samarinda Ulu, Kota Samarinda, Kalimantan Timur',
      );
      expect(order.phone, '081234567890');
      expect(order.paymentMethod, 'COD – Bayar di Tempat');
      expect(order.latitude, -0.5021);
    });
  });
}

