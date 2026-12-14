import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../models/store_order.dart';
import '../models/store_user.dart';
import '../models/store_voucher.dart';
import '../theme.dart';
import '../viewmodels/store_view_model.dart';
import '../widgets/common.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final today = DateTime.now();
      final todayOrders = vm.orders
          .where(
            (order) =>
                order.createdAt.year == today.year &&
                order.createdAt.month == today.month &&
                order.createdAt.day == today.day,
          )
          .toList();
      final lowStock = vm.products
          .where((product) => product.stock <= 5)
          .length;
      final recent = vm.orders.take(5).toList();
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'Store overview',
                  title: 'Good day, Wonka.',
                  subtitle: 'Berikut ringkasan aktivitas Chocolate House.',
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 950
                        ? 4
                        : constraints.maxWidth > 600
                        ? 2
                        : 1;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: columns == 1 ? 3.2 : 1.65,
                      children: [
                        StatCard(
                          label: 'Revenue hari ini',
                          value: formatRupiah(vm.revenueFor(todayOrders)),
                          icon: Icons.payments_outlined,
                          note: '${todayOrders.length} transaksi',
                          tint: const Color(0xFFF0E6D5),
                        ),
                        StatCard(
                          label: 'Total transaksi',
                          value: '${vm.orders.length}',
                          icon: Icons.receipt_long_outlined,
                          note: 'Semua periode',
                          tint: const Color(0xFFE9EDE4),
                        ),
                        StatCard(
                          label: 'Akun terdaftar',
                          value: '${vm.users.length}',
                          icon: Icons.people_outline,
                          note: 'User & admin',
                          tint: const Color(0xFFEDE7F1),
                        ),
                        StatCard(
                          label: 'Stok menipis',
                          value: '$lowStock produk',
                          icon: Icons.inventory_2_outlined,
                          note: 'Perlu diperhatikan',
                          tint: const Color(0xFFF2E5E0),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 27),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Recent orders',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    SoftBadge('${vm.orders.length} total'),
                  ],
                ),
                const SizedBox(height: 12),
                if (recent.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    message:
                        'Transaksi user akan tampil di sini setelah checkout.',
                  ),
                for (final order in recent)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: AdminOrderCard(order: order),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class AdminOrderCard extends StatelessWidget {
  const AdminOrderCard({super.key, required this.order});

  final StoreOrder order;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 17),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFF0E5D4),
          borderRadius: BorderRadius.circular(13),
        ),
        child: const Icon(Icons.receipt_long_outlined, color: WonkaTheme.cocoa),
      ),
      title: Text(
        'Pesanan #${order.id.toString().padLeft(5, '0')} • ${order.userName}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: WonkaTheme.chocolate,
          fontSize: 12,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          '${order.itemCount} item • ${formatDateTime(order.createdAt)} • ${order.status}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: WonkaTheme.muted, fontSize: 10),
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatRupiah(order.total),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: WonkaTheme.chocolate,
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 3),
          const Icon(Icons.expand_more, size: 18, color: WonkaTheme.muted),
        ],
      ),
      children: [
        const Divider(height: 1),
        const SizedBox(height: 12),
        _OrderInfoLine(
          icon: Icons.phone_outlined,
          label: 'Nomor telepon',
          value: order.phone?.isNotEmpty == true ? order.phone! : 'Belum diisi',
        ),
        const SizedBox(height: 10),
        _OrderInfoLine(
          icon: Icons.location_on_outlined,
          label: 'Alamat pengiriman',
          value: order.fullShippingAddress.isNotEmpty
              ? order.fullShippingAddress
              : 'Alamat belum tersimpan',
        ),
        const SizedBox(height: 10),
        _OrderInfoLine(
          icon: Icons.payments_outlined,
          label: 'Metode pembayaran',
          value: order.paymentMethod ?? 'Belum dipilih',
        ),
        if (order.voucherCode != null) ...[
          const SizedBox(height: 10),
          _OrderInfoLine(
            icon: Icons.local_offer_outlined,
            label: 'Voucher',
            value:
                '${order.voucherCode} • Diskon ${formatRupiah(order.discount)}',
          ),
        ],
        if (order.latitude != null && order.longitude != null) ...[
          const SizedBox(height: 10),
          _OrderInfoLine(
            icon: Icons.my_location_outlined,
            label: 'Koordinat GPS',
            value:
                '${order.latitude!.toStringAsFixed(6)}, ${order.longitude!.toStringAsFixed(6)}',
          ),
        ],
        const SizedBox(height: 13),
        const Text(
          'Rincian produk',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: WonkaTheme.chocolate,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 7),
        for (final item in order.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.name} × ${item.quantity}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: WonkaTheme.muted,
                    ),
                  ),
                ),
                Text(
                  formatRupiah(item.price * item.quantity),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: WonkaTheme.chocolate,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _OrderInfoLine extends StatelessWidget {
  const _OrderInfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 17, color: WonkaTheme.gold),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: WonkaTheme.chocolate,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 2),
            SelectableText(
              value,
              style: const TextStyle(
                color: WonkaTheme.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final orders = vm.orders;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeading(
                  eyebrow: 'Order & delivery desk',
                  title: 'Pesanan pelanggan',
                  subtitle: 'Periksa kontak, alamat pengiriman, metode pembayaran, dan koordinat GPS dari setiap pesanan.',
                  trailing: SoftBadge('${orders.length} pesanan'),
                ),
                if (orders.isEmpty)
                  const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada pesanan',
                    message: 'Detail pengiriman akan muncul di sini setelah pelanggan menyelesaikan checkout.',
                  ),
                for (final order in orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: AdminOrderCard(order: order),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class AdminInventoryPage extends StatelessWidget {
  const AdminInventoryPage({super.key});

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                eyebrow: 'Inventory control',
                title: 'Chocolate stock',
                subtitle: 'Admin hanya dapat menambahkan jumlah stok. Delapan produk dikunci sesuai katalog Wonka.',
              ),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1E9DC),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: WonkaTheme.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Katalog berisi ${vm.products.length} produk tetap. Nama, deskripsi, harga dan kategori tidak dapat ditambah atau dihapus dari panel ini.',
                        style: const TextStyle(
                          color: WonkaTheme.cocoa,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              LayoutBuilder(
                builder: (context, constraints) => GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vm.products.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 510,
                    mainAxisExtent: 184,
                    crossAxisSpacing: 13,
                    mainAxisSpacing: 13,
                  ),
                  itemBuilder: (context, index) =>
                      _InventoryCard(product: vm.products[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: ProductImage(
              source: product.image,
              width: 105,
              height: 135,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: WonkaTheme.chocolate,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(product.price),
                  style: const TextStyle(color: WonkaTheme.muted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      '${product.stock}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 23,
                        color: product.stock <= 5
                            ? WonkaTheme.burgundy
                            : WonkaTheme.chocolate,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'pcs tersedia',
                      style: TextStyle(color: WonkaTheme.muted, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () => _addStock(context, product),
                    icon: const Icon(Icons.add_box_outlined, size: 15),
                    label: const Text('Tambah stok'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      textStyle: const TextStyle(fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _addStock(BuildContext context, Product product) async {
  final controller = TextEditingController(text: '1');
  final result = await showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Tambah stok • ${product.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stok saat ini ${product.stock} pcs. Masukkan jumlah stok baru yang akan ditambahkan.',
            style: const TextStyle(color: WonkaTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah tambahan',
              suffixText: 'pcs',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final value = int.tryParse(controller.text.trim());
            if (value == null || value <= 0) return;
            Navigator.pop(dialogContext, value);
          },
          child: const Text('Tambahkan'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (result == null || !context.mounted) return;
  await context.read<StoreViewModel>().addStock(product, result);
  if (context.mounted) {
    showAppMessage(
      context,
      'Stok ${product.name} ditambah $result pcs. Total: ${product.stock + result} pcs.',
    );
  }
}

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});
  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  String _period = 'Bulan ini';
  static const _periods = ['Hari ini', 'Minggu ini', 'Bulan ini', 'Tahun ini'];

  (DateTime, DateTime) _range(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    switch (_period) {
      case 'Hari ini':
        return (today, today.add(const Duration(days: 1)));
      case 'Minggu ini':
        final start = today.subtract(Duration(days: today.weekday - 1));
        return (start, start.add(const Duration(days: 7)));
      case 'Tahun ini':
        return (DateTime(now.year), DateTime(now.year + 1));
      default:
        return (
          DateTime(now.year, now.month),
          DateTime(now.year, now.month + 1),
        );
    }
  }

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final range = _range(DateTime.now());
      final orders = vm.ordersForRange(range.$1, range.$2);
      final revenue = vm.revenueFor(orders);
      final units = vm.unitsFor(orders);
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  eyebrow: 'Sales analytics',
                  title: 'Sales reports',
                  subtitle: 'Ringkasan transaksi berdasarkan rentang waktu.',
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final period in _periods)
                      ChoiceChip(
                        label: Text(period),
                        selected: _period == period,
                        onSelected: (_) => setState(() => _period = period),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 820
                        ? 3
                        : constraints.maxWidth > 560
                        ? 2
                        : 1;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 13,
                      childAspectRatio: columns == 1 ? 3.2 : 1.65,
                      children: [
                        StatCard(
                          label: 'Total penjualan',
                          value: formatRupiah(revenue),
                          icon: Icons.payments_outlined,
                          note: _period,
                          tint: const Color(0xFFF0E6D5),
                        ),
                        StatCard(
                          label: 'Jumlah transaksi',
                          value: '${orders.length}',
                          icon: Icons.receipt_long_outlined,
                          note: 'Checkout berhasil',
                          tint: const Color(0xFFE8EEE5),
                        ),
                        StatCard(
                          label: 'Produk terjual',
                          value: '$units pcs',
                          icon: Icons.inventory_2_outlined,
                          note: 'Unit cokelat',
                          tint: const Color(0xFFEDE7F1),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 26),
                Text(
                  'Transaction details',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${formatDate(range.$1)} – ${formatDate(range.$2.subtract(const Duration(days: 1)))}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 13),
                if (orders.isEmpty)
                  const EmptyState(
                    icon: Icons.query_stats,
                    title: 'Belum ada penjualan',
                    message: 'Belum ada transaksi pada periode yang dipilih.',
                  ),
                for (final order in orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReportOrderCard(order: order),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _ReportOrderCard extends StatelessWidget {
  const _ReportOrderCard({required this.order});
  final StoreOrder order;

  @override
  Widget build(BuildContext context) => AdminOrderCard(order: order);
}

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});
  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  String _filter = 'Semua';
  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final filtered = vm.users
          .where(
            (user) =>
                _filter == 'Semua' ||
                (_filter == 'Admin' ? user.isAdmin : !user.isAdmin),
          )
          .toList();
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeading(
                  eyebrow: 'Customer directory',
                  title: 'Registered accounts',
                  subtitle: 'Data akun yang terdaftar pada aplikasi ini.',
                  trailing: SoftBadge('${vm.users.length} akun'),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final filter in ['Semua', 'User', 'Admin'])
                      ChoiceChip(
                        label: Text(filter),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                for (final user in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UserCard(user: user),
                  ),
                if (filtered.isEmpty)
                  const EmptyState(
                    icon: Icons.people_outline,
                    title: 'Belum ada akun',
                    message:
                        'Akun akan muncul setelah user melakukan pendaftaran.',
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});
  final StoreUser user;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: user.isAdmin
                ? const Color(0xFFECE4D7)
                : const Color(0xFFE6EDE4),
            child: Icon(
              user.isAdmin
                  ? Icons.admin_panel_settings_outlined
                  : Icons.person_outline,
              color: WonkaTheme.chocolate,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: WonkaTheme.chocolate,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(color: WonkaTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SoftBadge(
                user.isAdmin ? 'ADMIN' : 'USER',
                color: user.isAdmin
                    ? const Color(0xFFF0E5D4)
                    : const Color(0xFFE5EEE4),
                textColor: user.isAdmin
                    ? WonkaTheme.burgundy
                    : const Color(0xFF547451),
              ),
              const SizedBox(height: 5),
              Text(
                formatDate(user.createdAt),
                style: const TextStyle(fontSize: 9, color: WonkaTheme.muted),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class AdminVouchersPage extends StatelessWidget {
  const AdminVouchersPage({super.key});
  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 25, 28, 35),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                eyebrow: 'Promotion control',
                title: 'Voucher management',
                subtitle: 'Atur status voucher yang dapat diklaim oleh user.',
              ),
              for (final voucher in vm.vouchers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AdminVoucherCard(voucher: voucher),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AdminVoucherCard extends StatelessWidget {
  const _AdminVoucherCard({required this.voucher});
  final StoreVoucher voucher;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E5D4),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              color: WonkaTheme.burgundy,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  voucher.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: WonkaTheme.chocolate,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${voucher.code} • ${voucher.description}',
                  style: const TextStyle(color: WonkaTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                voucher.isPercent
                    ? '${voucher.discountValue}% OFF'
                    : formatRupiah(voucher.discountValue),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: WonkaTheme.burgundy,
                  fontSize: 15,
                ),
              ),

              Switch.adaptive(
                value: voucher.isActive,
                activeThumbColor: WonkaTheme.gold,
                onChanged: (_) =>
                    context.read<StoreViewModel>().toggleVoucher(voucher),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
// updated
