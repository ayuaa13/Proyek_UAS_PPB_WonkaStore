import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'dart:convert';

import '../domain/entities/region.dart';
import '../models/checkout_details.dart';
import 'about_page.dart';
import '../presentation/viewmodels/checkout_view_model.dart';
import '../presentation/viewmodels/home_view_model.dart';
import '../presentation/viewmodels/cart_view_model.dart';
import '../presentation/viewmodels/favorites_view_model.dart';
import '../presentation/viewmodels/profile_view_model.dart';
import '../presentation/viewmodels/orders_view_model.dart';

import '../models/product.dart';
import '../models/store_order.dart';
import '../models/store_voucher.dart';
import '../theme.dart';
import '../viewmodels/store_view_model.dart';
import '../widgets/common.dart';

class UserHomePage extends StatelessWidget {
  const UserHomePage({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => Consumer<HomeViewModel>(
    builder: (context, vm, _) {
      final featured = vm.featuredProducts;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 24, 25, 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WelcomeBanner(onBrowse: onBrowse),
                const SizedBox(height: 30),
                PageHeading(
                  eyebrow: 'Curated for you',
                  title: 'A little taste of wonder',
                  subtitle: 'Kreasi cokelat pilihan dari dunia Wonka.',
                  trailing: TextButton.icon(
                    onPressed: onBrowse,
                    icon: const Icon(Icons.arrow_forward, size: 17),
                    label: const Text('Lihat semua'),
                  ),
                ),
                ProductGrid(products: featured, maxItems: 4),
                const SizedBox(height: 29),
                _PerkStrip(),
                const SizedBox(height: 24),
                const VoucherOffersSection(),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 620;
      return Container(
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF59372D), Color(0xFF301C19)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -70,
              child: Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .08),
                    width: 35,
                  ),
                ),
              ),
            ),
            Positioned(
              right: compact ? -18 : 35,
              bottom: -28,
              child: Image.asset(
                'assets/images/wonka_bar.png',
                width: compact ? 160 : 245,
                height: compact ? 160 : 245,
                fit: BoxFit.contain,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 23 : 35,
                compact ? 28 : 36,
                compact ? 140 : 275,
                compact ? 28 : 37,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SoftBadge(
                    'THE WONKA COLLECTION',
                    color: Color(0xFF71513E),
                    textColor: Color(0xFFFFE8BE),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    compact
                        ? 'Taste the\nextraordinary.'
                        : 'Taste the extraordinary.',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: compact ? 29 : 38,
                      height: 1.08,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Delapan kreasi. Delapan cerita. Satu dunia penuh keajaiban.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onBrowse,
                    style: FilledButton.styleFrom(
                      backgroundColor: WonkaTheme.gold,
                      foregroundColor: WonkaTheme.chocolate,
                    ),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: const Text('Explore collection'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _PerkStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final horizontal = constraints.maxWidth < 580;
      final items = [
        (
          Icons.auto_awesome_outlined,
          'Made for wonder',
          'Setiap produk punya cerita',
        ),
        (
          Icons.card_giftcard_outlined,
          'Little surprises',
          'Voucher untuk member',
        ),
        (Icons.lock_outline, 'Easy & secure', 'Riwayat pesanan tersimpan'),
      ];
      return Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFF3EDE3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Flex(
          direction: horizontal ? Axis.vertical : Axis.horizontal,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0)
                horizontal
                    ? const Divider(height: 18)
                    : const SizedBox(width: 14),
              ExpandedIfHorizontal(
                horizontal: horizontal,
                child: Row(
                  children: [
                    Icon(items[i].$1, color: WonkaTheme.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: WonkaTheme.chocolate,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            items[i].$3,
                            style: const TextStyle(
                              color: WonkaTheme.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class ExpandedIfHorizontal extends StatelessWidget {
  const ExpandedIfHorizontal({
    super.key,
    required this.horizontal,
    required this.child,
  });
  final bool horizontal;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      horizontal ? child : Expanded(child: child);
}

class VoucherOffersSection extends StatelessWidget {
  const VoucherOffersSection({super.key});

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final active = vm.vouchers
          .where(
            (voucher) =>
                voucher.isActive && DateTime.now().isBefore(voucher.expiresAt),
          )
          .toList();
      if (active.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_outlined, color: WonkaTheme.gold),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Voucher spesial member',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 17,
                  ),
                ),
              ),
              Text(
                '${active.length} penawaran',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final voucher in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _HomeVoucherCard(voucher: voucher),
            ),
        ],
      );
    },
  );
}

class _HomeVoucherCard extends StatelessWidget {
  const _HomeVoucherCard({required this.voucher});

  final StoreVoucher voucher;

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final claimed = vm.claimedVouchers.contains(voucher.code);
      final used = vm.usedVouchers.contains(voucher.code);
      final selected = vm.selectedVoucherCode == voucher.code;
      final discountLabel = voucher.isPercent
          ? '${voucher.discountValue}% OFF'
          : formatRupiah(voucher.discountValue);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEEE2D0),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? WonkaTheme.gold : const Color(0xFFE4D4BD),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 430;
            final info = Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    voucher.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: WonkaTheme.chocolate,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    voucher.description,
                    style: const TextStyle(
                      color: WonkaTheme.muted,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SoftBadge(voucher.code, color: const Color(0xFFF8F3EA)),
                      Text(
                        'Min. ${formatRupiah(voucher.minPurchase)}',
                        style: const TextStyle(
                          color: WonkaTheme.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
            final action = _voucherAction(
              context,
              claimed: claimed,
              used: used,
              selected: selected,
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: WonkaTheme.paper,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.confirmation_number_outlined,
                          color: WonkaTheme.burgundy,
                        ),
                      ),
                      const SizedBox(width: 11),
                      info,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        discountLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: WonkaTheme.burgundy,
                        ),
                      ),
                      const Spacer(),
                      action,
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: WonkaTheme.paper,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.confirmation_number_outlined,
                    color: WonkaTheme.burgundy,
                  ),
                ),
                const SizedBox(width: 13),
                info,
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      discountLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: WonkaTheme.burgundy,
                      ),
                    ),
                    const SizedBox(height: 7),
                    action,
                  ],
                ),
              ],
            );
          },
        ),
      );
    },
  );

  Widget _voucherAction(
    BuildContext context, {
    required bool claimed,
    required bool used,
    required bool selected,
  }) {
    if (used) {
      return const SoftBadge(
        'SUDAH DIPAKAI',
        color: Color(0xFFECE7E0),
        textColor: WonkaTheme.muted,
      );
    }
    if (selected) {
      return const SoftBadge(
        'TERPILIH',
        color: Color(0xFFE3EEE4),
        textColor: Color(0xFF48734F),
      );
    }

    return OutlinedButton(
      onPressed: () async {
        final vm = context.read<StoreViewModel>();
        try {
          if (!claimed) {
            await vm.claimVoucher(voucher);
          } else {
            vm.selectVoucher(voucher.code);
          }
          if (context.mounted) {
            showAppMessage(
              context,
              'Voucher ${voucher.code} dipilih. Potongan akan dihitung pada checkout jika minimum belanja terpenuhi.',
            );
          }
        } catch (error) {
          if (context.mounted) {
            showAppMessage(
              context,
              error.toString().replaceFirst('Exception: ', ''),
              isError: true,
            );
          }
        }
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
      child: Text(claimed ? 'Gunakan voucher' : 'Klaim & gunakan'),
    );
  }
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _search = TextEditingController();
  String _category = 'All';
  final _categories = const ['All', 'Signature', 'Premium', 'Classic', 'Fresh'];
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final query = _search.text.toLowerCase().trim();
      final products = vm.products
          .where(
            (product) =>
                (_category == 'All' || product.category == _category) &&
                (product.name.toLowerCase().contains(query) ||
                    product.description.toLowerCase().contains(query)),
          )
          .toList();
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 25, 25, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'The collection',
                  title: 'Shop our chocolates',
                  subtitle: 'Delapan kreasi spesial. Pilih rasa yang paling menggambarkan harimu.',
                ),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari cokelat favoritmu...',
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final category in _categories)
                      ChoiceChip(
                        label: Text(category),
                        selected: category == _category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      '${products.length} products',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Prices in IDR',
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                ProductGrid(products: products),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, this.maxItems});
  final List<Product> products;
  final int? maxItems;

  @override
  Widget build(BuildContext context) {
    final shown = maxItems == null
        ? products
        : products.take(maxItems!).toList();
    if (shown.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'Belum ada produk',
        message: 'Coba kata kunci atau kategori yang berbeda.',
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: shown.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 285,
          mainAxisExtent: 362,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemBuilder: (context, index) => ProductCard(product: shown[index]),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final outOfStock = product.stock <= 0;
      final qty = vm.cart[product.id] ?? 0;
      return Material(
        color: WonkaTheme.paper,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          onTap: () => showProductDetail(context, product),
          borderRadius: BorderRadius.circular(21),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              border: Border.all(color: const Color(0xFFEDE5D9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: ProductImage(
                            source: product.image,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: SoftBadge(
                          product.category.toUpperCase(),
                          color: Colors.white.withValues(alpha: .91),
                        ),
                      ),
                      Positioned(
                        top: 7,
                        right: 7,
                        child: Consumer<FavoritesViewModel>(
                          builder: (context, favorites, _) => Material(
                            color: Colors.white.withValues(alpha: .94),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: favorites.isFavorite(product)
                                  ? 'Hapus dari favorit'
                                  : 'Tambahkan ke favorit',
                              visualDensity: VisualDensity.compact,
                              onPressed: () async => favorites.toggle(product),
                              icon: Icon(
                                favorites.isFavorite(product)
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: WonkaTheme.burgundy,
                                size: 19,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (outOfStock)
                        const Positioned(
                          bottom: 12,
                          right: 12,
                          child: SoftBadge(
                            'SOLD OUT',
                            color: WonkaTheme.burgundy,
                            textColor: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: WonkaTheme.chocolate,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: WonkaTheme.muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatRupiah(product.price),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: WonkaTheme.chocolate,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (!outOfStock)
                            IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Tambah ke keranjang',
                              onPressed: () async {
                                final added = await context
                                    .read<StoreViewModel>()
                                    .changeCartQuantity(product, 1);
                                if (context.mounted) {
                                  if (added) {
                                    showCartCountNotification(
                                      context,
                                      context.read<StoreViewModel>().cartCount,
                                    );
                                  } else {
                                    showAppMessage(
                                      context,
                                      context
                                              .read<StoreViewModel>()
                                              .errorMessage ??
                                          'Produk tidak dapat ditambahkan.',
                                      isError: true,
                                    );
                                  }
                                }
                              },
                              icon: Icon(
                                qty > 0 ? Icons.add_shopping_cart : Icons.add,
                                size: 18,
                              ),
                            )
                          else
                            const Icon(
                              Icons.remove_shopping_cart_outlined,
                              color: WonkaTheme.muted,
                              size: 19,
                            ),
                        ],
                      ),
                      Text(
                        'Stock: ${product.stock}',
                        style: TextStyle(
                          color: product.stock <= 5
                              ? WonkaTheme.burgundy
                              : WonkaTheme.muted,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showProductDetail(BuildContext context, Product product) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ProductDetailPage(product: product),
    ),
  );
}

/// Halaman detail menerima objek Product dari halaman katalog. Tombol kembali
/// pada AppBar menutup route dan mengembalikan pengguna ke katalog sebelumnya.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        Consumer<FavoritesViewModel>(
          builder: (context, favorites, _) => IconButton(
            tooltip: favorites.isFavorite(product)
                ? 'Hapus dari favorit'
                : 'Simpan ke favorit',
            onPressed: () => favorites.toggle(product),
            icon: Icon(
              favorites.isFavorite(product)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: WonkaTheme.burgundy,
            ),
          ),
        ),
      ],
    ),
    body: Consumer<StoreViewModel>(
      builder: (context, store, _) {
        final currentProduct = store.productById(product.id) ?? product;
        return LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 640;
            final productImage = ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ProductImage(
                source: currentProduct.image,
                width: double.infinity,
                height: wide ? 440 : 290,
                fit: BoxFit.cover,
              ),
            );
            final productInformation = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftBadge(currentProduct.category.toUpperCase()),
                const SizedBox(height: 14),
                Text(
                  currentProduct.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontFamily: 'Georgia',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  currentProduct.tagline,
                  style: const TextStyle(
                    color: WonkaTheme.gold,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  currentProduct.description,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 18,
                      color: WonkaTheme.muted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Stok tersedia: ${currentProduct.stock}',
                      style: const TextStyle(color: WonkaTheme.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  formatRupiah(currentProduct.price),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: currentProduct.stock <= 0
                        ? null
                        : () async {
                            final added = await context
                                .read<StoreViewModel>()
                                .changeCartQuantity(currentProduct, 1);
                            if (!context.mounted) return;
                            if (added) {
                              showCartCountNotification(
                                context,
                                context.read<StoreViewModel>().cartCount,
                              );
                            } else {
                              showAppMessage(
                                context,
                                context.read<StoreViewModel>().errorMessage ??
                                    'Produk tidak dapat ditambahkan.',
                                isError: true,
                              );
                            }
                          },
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(
                      currentProduct.stock <= 0
                          ? 'Stok habis'
                          : 'Tambahkan ke keranjang',
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Kembali ke katalog'),
                  ),
                ),
              ],
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExpandedIfHorizontal(
                        horizontal: wide,
                        child: productImage,
                      ),
                      SizedBox(width: wide ? 30 : 0, height: wide ? 0 : 24),
                      ExpandedIfHorizontal(
                        horizontal: wide,
                        child: productInformation,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<CartViewModel>(
    builder: (context, vm, _) {
      final items = vm.cart.entries.where((entry) => entry.value > 0).toList();
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 25, 25, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'Your selection',
                  title: 'Shopping bag',
                  subtitle: 'Periksa pilihan manismu sebelum checkout.',
                ),
                if (items.isEmpty)
                  const EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Your bag is waiting',
                    message: 'Belum ada cokelat di keranjang. Saatnya menemukan sesuatu yang spesial.',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth > 760;
                      final lineWidgets = <Widget>[];
                      for (final entry in items) {
                        final product = vm.productById(entry.key);
                        if (product != null) {
                          lineWidgets.add(
                            _CartLine(product: product, quantity: entry.value),
                          );
                        }
                      }
                      final list = Column(children: lineWidgets);
                      final summary = _CartSummary();
                      return wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: list),
                                const SizedBox(width: 22),
                                Expanded(flex: 4, child: summary),
                              ],
                            )
                          : Column(
                              children: [
                                list,
                                const SizedBox(height: 18),
                                summary,
                              ],
                            );
                    },
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.product, required this.quantity});
  final Product product;
  final int quantity;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: ProductImage(
              source: product.image,
              width: 92,
              height: 92,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: WonkaTheme.chocolate,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: WonkaTheme.cocoa,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _QuantityButton(
                      icon: Icons.remove,
                      onTap: () async {
                        await context.read<StoreViewModel>().changeCartQuantity(
                          product,
                          -1,
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '$quantity',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    _QuantityButton(
                      icon: Icons.add,
                      onTap: () async {
                        final changed = await context
                            .read<StoreViewModel>()
                            .changeCartQuantity(product, 1);
                        if (!changed && context.mounted) {
                          showAppMessage(
                            context,
                            context.read<StoreViewModel>().errorMessage ??
                                'Stok tidak mencukupi.',
                            isError: true,
                          );
                        }
                      },
                    ),
                    const Spacer(),
                    Text(
                      formatRupiah(product.price * quantity),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: WonkaTheme.chocolate,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 27,
      height: 27,
      decoration: BoxDecoration(
        color: const Color(0xFFF0E8DC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 15, color: WonkaTheme.chocolate),
    ),
  );
}

class _CartSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final selectedVoucher = vm.selectedVoucher;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(19),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order summary',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: WonkaTheme.chocolate,
                ),
              ),
              const SizedBox(height: 16),
              if (selectedVoucher != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF1E7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_offer_outlined,
                        color: Color(0xFF547451),
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Voucher ${selectedVoucher.code} dipilih',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                                color: Color(0xFF547451),
                              ),
                            ),
                            Text(
                              'Min. belanja ${formatRupiah(selectedVoucher.minPurchase)}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF547451),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Lepas voucher',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => vm.selectVoucher(null),
                        icon: const Icon(
                          Icons.close,
                          size: 17,
                          color: Color(0xFF547451),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F0E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Klaim dan pilih voucher dari Beranda untuk mendapatkan potongan harga.',
                    style: TextStyle(
                      fontSize: 11,
                      color: WonkaTheme.muted,
                      height: 1.5,
                    ),
                  ),
                ),
              const SizedBox(height: 17),
              _SummaryRow(
                label: 'Subtotal',
                value: formatRupiah(vm.cartSubtotal),
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'Diskon',
                value: '- ${formatRupiah(vm.currentDiscount)}',
                valueColor: const Color(0xFF5D8A65),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              _SummaryRow(
                label: 'Total pembayaran',
                value: formatRupiah(vm.checkoutTotal),
                isBold: true,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: vm.cartCount == 0
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutPage(),
                          ),
                        ),
                  icon: const Icon(Icons.lock_outline, size: 17),
                  label: const Text('Checkout now'),
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Pembayaran simulasi untuk kebutuhan demonstrasi proyek.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: WonkaTheme.muted),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: isBold ? WonkaTheme.chocolate : WonkaTheme.muted,
            fontWeight: isBold ? FontWeight.w900 : FontWeight.w500,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          color: valueColor ?? WonkaTheme.chocolate,
          fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
          fontSize: isBold ? 17 : 13,
        ),
      ),
    ],
  );
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<FavoritesViewModel>(
    builder: (context, vm, _) {
      final products = vm.favoriteProducts;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 25, 25, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'Your personal collection',
                  title: 'Chocolate favorites',
                  subtitle: 'Simpan kreasi Wonka yang paling kamu sukai agar mudah ditemukan kembali.',
                ),
                if (products.isEmpty)
                  const EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Belum ada cokelat favorit',
                    message: 'Ketuk ikon hati pada produk untuk menyimpannya di daftar favoritmu.',
                  )
                else
                  ProductGrid(products: products),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = 'Transfer Bank (Simulasi)';
  bool _didPrefill = false;

  static const _paymentMethods = [
    'Transfer Bank (Simulasi)',
    'E-Wallet (Simulasi)',
    'COD – Bayar di Tempat',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<CheckoutViewModel>();
      await vm.initialize();
      if (!mounted || _didPrefill) return;
      final saved = vm.savedProfile;
      if (saved != null) {
        _phoneController.text = saved.phone;
        _addressController.text = saved.addressLine;
        if (_paymentMethods.contains(saved.paymentMethod)) {
          _paymentMethod = saved.paymentMethod;
        }
      }
      _didPrefill = true;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Consumer2<CheckoutViewModel, StoreViewModel>(
        builder: (context, checkout, store, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 36),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.25,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'DELIVERY & PAYMENT',
                                  style: TextStyle(
                                    color: WonkaTheme.gold,
                                    letterSpacing: 1.4,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.arrow_back, size: 16),
                                  label: const Text('Kembali'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Lengkapi pesanan',
                              style: TextStyle(
                                fontSize: 24,
                                height: 1.15,
                                fontWeight: FontWeight.w900,
                                color: WonkaTheme.chocolate,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Isi kontak dan alamat pengiriman, lalu pilih metode pembayaran.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: WonkaTheme.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (checkout.errorMessage != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8EAE7),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: WonkaTheme.burgundy,
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                checkout.errorMessage!,
                                style: const TextStyle(
                                  color: WonkaTheme.burgundy,
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            if (checkout.canRetryRegions)
                              TextButton(
                                onPressed: checkout.retryRegions,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text('Coba lagi'),
                              ),
                          ],
                        ),
                      ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth > 790;
                        final form = _checkoutForm(checkout);
                        final summary = _checkoutSummary(store, checkout);
                        return wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 6, child: form),
                                  const SizedBox(width: 20),
                                  Expanded(flex: 4, child: summary),
                                ],
                              )
                            : Column(
                                children: [
                                  form,
                                  const SizedBox(height: 18),
                                  summary,
                                ],
                              );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _checkoutForm(CheckoutViewModel vm) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi penerima',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: WonkaTheme.chocolate,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              style: const TextStyle(
                color: WonkaTheme.chocolate,
                fontWeight: FontWeight.w500,
              ),
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor telepon / WhatsApp',
                prefixIcon: Icon(Icons.phone_outlined),
                hintText: '08xxxxxxxxxx',
              ),
              validator: (value) {
                final phone = value?.trim() ?? '';
                if (phone.isEmpty) return 'Nomor telepon wajib diisi.';
                if (!RegExp(r'^[0-9+() -]{9,18}$').hasMatch(phone)) {
                  return 'Format nomor telepon belum benar.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Alamat pengiriman',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: WonkaTheme.chocolate,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: vm.isGettingLocation
                      ? null
                      : () async {
                          final position = await vm.useCurrentLocation();
                          if (mounted && position != null) {
                            showAppMessage(
                              context,
                              'Lokasi GPS berhasil diambil: ${position.coordinateLabel}',
                            );
                          }
                          if (mounted &&
                              position == null &&
                              vm.errorMessage != null) {
                            showAppMessage(
                              context,
                              vm.errorMessage!,
                              isError: true,
                            );
                          }
                        },
                  icon: vm.isGettingLocation
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 16),
                  label: const Text('Gunakan GPS'),
                ),
              ],
            ),
            const SizedBox(height: 9),
            if (vm.deviceLocation != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1E7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF547451),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Koordinat: ${vm.deviceLocation!.coordinateLabel}  •  akurasi ±${vm.deviceLocation!.accuracyMeters.toStringAsFixed(0)} m',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF547451),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            TextFormField(
              controller: _addressController,
              style: const TextStyle(
                color: WonkaTheme.chocolate,
                fontWeight: FontWeight.w500,
              ),
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Nama jalan, nomor rumah, RT/RW, patokan',
                prefixIcon: Icon(Icons.home_work_outlined),
                alignLabelWithHint: true,
              ),
              validator: (value) => (value?.trim().length ?? 0) < 8
                  ? 'Masukkan alamat yang lebih lengkap.'
                  : null,
            ),
            const SizedBox(height: 14),
            if (vm.isLoadingRegions && vm.provinces.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              _regionDropdown(
                label: 'Provinsi',
                icon: Icons.map_outlined,
                options: vm.provinces,
                value: vm.selectedProvince,
                onChanged: vm.selectProvince,
              ),
              const SizedBox(height: 11),
              _regionDropdown(
                label: 'Kabupaten / Kota',
                icon: Icons.location_city_outlined,
                options: vm.regencies,
                value: vm.selectedRegency,
                enabled: vm.selectedProvince != null,
                onChanged: vm.selectRegency,
              ),
              const SizedBox(height: 11),
              _regionDropdown(
                label: 'Kecamatan',
                icon: Icons.signpost_outlined,
                options: vm.districts,
                value: vm.selectedDistrict,
                enabled: vm.selectedRegency != null,
                onChanged: vm.selectDistrict,
              ),
              const SizedBox(height: 11),
              _regionDropdown(
                label: 'Kelurahan / Desa',
                icon: Icons.holiday_village_outlined,
                options: vm.villages,
                value: vm.selectedVillage,
                enabled: vm.selectedDistrict != null,
                onChanged: vm.selectVillage,
              ),
            ],
            const SizedBox(height: 20),
            const Text(
              'Metode pembayaran',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: WonkaTheme.chocolate,
              ),
            ),
            const SizedBox(height: 11),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              style: const TextStyle(
                color: WonkaTheme.chocolate,
                fontWeight: FontWeight.w600,
              ),
              dropdownColor: WonkaTheme.paper,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.payments_outlined),
                labelText: 'Pilih metode pembayaran',
              ),
              items: _paymentMethods
                  .map(
                    (method) =>
                        DropdownMenuItem(value: method, child: Text(method)),
                  )
                  .toList(),
              onChanged: (value) => setState(
                () => _paymentMethod = value ?? _paymentMethods.first,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Metode pembayaran hanya simulasi untuk demonstrasi tugas. Tidak ada uang yang ditagihkan.',
              style: TextStyle(
                color: WonkaTheme.muted,
                fontSize: 10,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _regionDropdown({
    required String label,
    required IconData icon,
    required List<Region> options,
    required Region? value,
    required ValueChanged<Region?> onChanged,
    bool enabled = true,
  }) => DropdownButtonFormField<Region>(
    style: const TextStyle(
      color: WonkaTheme.chocolate,
      fontWeight: FontWeight.w600,
    ),

    dropdownColor: WonkaTheme.paper,
    initialValue: options.any((region) => region.code == value?.code)
        ? value
        : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    hint: Text('Pilih $label'),
    items: options
        .map(
          (region) => DropdownMenuItem(
            value: region,
            child: Text(region.name, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: enabled && options.isNotEmpty ? onChanged : null,
    validator: (selected) => selected == null ? '$label wajib dipilih.' : null,
  );

  Widget _checkoutSummary(
    StoreViewModel store,
    CheckoutViewModel checkout,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan pesanan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: WonkaTheme.chocolate,
            ),
          ),
          const SizedBox(height: 15),
          if (store.selectedVoucher != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1E7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_offer_outlined,
                    color: Color(0xFF547451),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Voucher ${store.selectedVoucher!.code} • ${store.selectedVoucher!.isPercent ? '${store.selectedVoucher!.discountValue}%' : formatRupiah(store.selectedVoucher!.discountValue)}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF547451),
                          ),
                        ),
                        Text(
                          'Min. belanja ${formatRupiah(store.selectedVoucher!.minPurchase)}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF547451),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Lepas voucher',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => store.selectVoucher(null),
                    icon: const Icon(
                      Icons.close,
                      size: 17,
                      color: Color(0xFF547451),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0E8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Belum ada voucher dipilih. Klaim voucher di Beranda sebelum checkout untuk memperoleh diskon.',
                style: TextStyle(
                  fontSize: 10,
                  height: 1.4,
                  color: WonkaTheme.muted,
                ),
              ),
            ),
          for (final entry in store.cart.entries)
            if (store.productById(entry.key) != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${store.productById(entry.key)!.name} × ${entry.value}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: WonkaTheme.muted,
                        ),
                      ),
                    ),
                    Text(
                      formatRupiah(
                        store.productById(entry.key)!.price * entry.value,
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: WonkaTheme.chocolate,
                      ),
                    ),
                  ],
                ),
              ),
          const Divider(height: 20),
          _SummaryRow(
            label: 'Subtotal',
            value: formatRupiah(store.cartSubtotal),
          ),
          const SizedBox(height: 8),
          _SummaryRow(
            label: 'Diskon voucher',
            value: '- ${formatRupiah(store.currentDiscount)}',
            valueColor: const Color(0xFF5D8A65),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Divider(),
          ),
          _SummaryRow(
            label: 'Total pembayaran',
            value: formatRupiah(store.checkoutTotal),
            isBold: true,
          ),
          const SizedBox(height: 17),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: checkout.isSubmitting || store.cartCount == 0
                  ? null
                  : _submitCheckout,
              icon: checkout.isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.lock_outline, size: 17),
              label: Text(
                checkout.isSubmitting ? 'Membuat pesanan...' : 'Buat pesanan',
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _submitCheckout() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<CheckoutViewModel>();
    final province = vm.selectedProvince!;
    final regency = vm.selectedRegency!;
    final district = vm.selectedDistrict!;
    final village = vm.selectedVillage!;
    final location = vm.deviceLocation;
    final details = CheckoutDetails(
      phone: _phoneController.text.trim(),
      addressLine: _addressController.text.trim(),
      provinceCode: province.code,
      provinceName: province.name,
      regencyCode: regency.code,
      regencyName: regency.name,
      districtCode: district.code,
      districtName: district.name,
      villageCode: village.code,
      villageName: village.name,
      paymentMethod: _paymentMethod,
      latitude: location?.latitude,
      longitude: location?.longitude,
    );
    final ok = await vm.submit(details);
    if (!mounted) return;
    if (ok) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF5D8A65),
            size: 40,
          ),
          title: const Text('Pesanan berhasil dibuat'),
          content: const Text(
            'Terima kasih! Detail pesanan tersimpan dan dapat dilihat di halaman Akun.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } else {
      showAppMessage(
        context,
        vm.errorMessage ?? 'Pesanan belum dapat dibuat.',
        isError: true,
      );
    }
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final user = vm.currentUser!;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(25, 25, 25, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'Your account',
                  title: 'My chocolate corner',
                  subtitle: 'Informasi akun dan perjalanan pesananmu.',
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(19),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => _openPhotoPicker(context),
                          customBorder: const CircleBorder(),
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 31,
                                backgroundColor: const Color(0xFFF0E5D4),
                                backgroundImage: user.profilePhoto == null
                                    ? null
                                    : MemoryImage(
                                        base64Decode(user.profilePhoto!),
                                      ),
                                child: user.profilePhoto == null
                                    ? Text(
                                        user.name.isEmpty
                                            ? 'W'
                                            : user.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: WonkaTheme.chocolate,
                                          fontSize: 22,
                                        ),
                                      )
                                    : null,
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: WonkaTheme.gold,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    color: WonkaTheme.chocolate,
                                    size: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: WonkaTheme.chocolate,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: const TextStyle(
                                  color: WonkaTheme.muted,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const SoftBadge(
                                'WONKA MEMBER',
                                color: Color(0xFFF0E5D4),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: vm.logout,
                          icon: const Icon(Icons.logout, size: 16),
                          label: const Text('Keluar'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.tune_rounded,
                      color: WonkaTheme.cocoa,
                    ),
                    title: const Text(
                      'Tampilan & tentang aplikasi',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: WonkaTheme.chocolate,
                      ),
                    ),
                    subtitle: const Text(
                      'Atur mode terang/gelap, warna tema, dan informasi versi.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AboutPage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Consumer<OrdersViewModel>(
                  builder: (context, ordersVm, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Order history',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          SoftBadge('${ordersVm.orders.length} orders'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (ordersVm.orders.isEmpty)
                        const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No orders yet',
                          message: 'Pesanan yang berhasil dibuat akan muncul di sini.',
                        ),
                      for (final order in ordersVm.orders)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OrderCard(order: order),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});
  final StoreOrder order;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order #${order.id.toString().padLeft(5, '0')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: WonkaTheme.chocolate,
                  ),
                ),
              ),
              SoftBadge(
                order.status,
                color: const Color(0xFFE8EFE4),
                textColor: const Color(0xFF547451),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            formatDateTime(order.createdAt),
            style: const TextStyle(fontSize: 10, color: WonkaTheme.muted),
          ),
          if (order.phone != null ||
              (order.fullShippingAddress.isNotEmpty)) ...[
            const SizedBox(height: 9),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F0E8),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (order.phone != null)
                    Text(
                      'Penerima: ${order.phone}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: WonkaTheme.cocoa,
                      ),
                    ),
                  if (order.fullShippingAddress.isNotEmpty)
                    Text(
                      order.fullShippingAddress,
                      style: const TextStyle(
                        fontSize: 10,
                        color: WonkaTheme.muted,
                        height: 1.4,
                      ),
                    ),
                  if (order.paymentMethod != null)
                    Text(
                      'Pembayaran: ${order.paymentMethod}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: WonkaTheme.cocoa,
                      ),
                    ),
                  if (order.latitude != null && order.longitude != null)
                    Text(
                      'GPS: ${order.latitude!.toStringAsFixed(5)}, ${order.longitude!.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontSize: 9,
                        color: WonkaTheme.muted,
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 13),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.name}  × ${item.quantity}',
                      style: const TextStyle(
                        color: WonkaTheme.cocoa,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    formatRupiah(item.price * item.quantity),
                    style: const TextStyle(
                      color: WonkaTheme.cocoa,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 20),
          Row(
            children: [
              if (order.voucherCode != null)
                SoftBadge(order.voucherCode!, color: const Color(0xFFF2E6D5)),
              const Spacer(),
              const Text(
                'Total  ',
                style: TextStyle(color: WonkaTheme.muted, fontSize: 11),
              ),
              Text(
                formatRupiah(order.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: WonkaTheme.chocolate,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> _openPhotoPicker(BuildContext context) async {
  final profile = context.read<ProfileViewModel>();
  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            title: Text(
              'Foto profil',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: WonkaTheme.chocolate,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Ambil foto dengan kamera'),
            onTap: () => Navigator.pop(sheetContext, 'camera'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Pilih dari galeri'),
            onTap: () => Navigator.pop(sheetContext, 'gallery'),
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_outline,
              color: WonkaTheme.burgundy,
            ),
            title: const Text('Hapus foto profil'),
            onTap: () => Navigator.pop(sheetContext, 'remove'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'remove') {
    await profile.removePhoto();
    if (context.mounted) {
      showAppMessage(context, profile.message ?? 'Foto profil dihapus.');
    }
    return;
  }
  final ok = await profile.choosePhoto(useCamera: choice == 'camera');
  if (context.mounted) {
    final message =
        profile.message ??
        (ok
            ? 'Foto profil berhasil diperbarui.'
            : 'Tidak ada foto yang dipilih.');
    showAppMessage(
      context,
      message,
      isError: !ok && choice.isNotEmpty && profile.message != null,
    );
  }
}
// Kontribusi Angel - perbaikan UI Checkout.
