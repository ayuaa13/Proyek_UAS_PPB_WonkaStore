import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme.dart';
import '../viewmodels/store_view_model.dart';
import '../presentation/viewmodels/theme_view_model.dart';
import '../widgets/common.dart';
import 'about_page.dart';
import 'admin_pages.dart';
import 'shop_pages.dart';

class _NavItem {
  const _NavItem(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int _selectedIndex = 0;

  static const _userItems = [
    _NavItem('Beranda', Icons.home_outlined, Icons.home_rounded),
    _NavItem('Belanja', Icons.storefront_outlined, Icons.storefront),
    _NavItem('Keranjang', Icons.shopping_bag_outlined, Icons.shopping_bag),
    _NavItem('Favorit', Icons.favorite_border, Icons.favorite),
    _NavItem('Akun', Icons.person_outline, Icons.person),
  ];

  static const _adminItems = [
    _NavItem('Ringkasan', Icons.grid_view_outlined, Icons.grid_view_rounded),
    _NavItem('Stok produk', Icons.inventory_2_outlined, Icons.inventory_2),
    _NavItem('Pesanan', Icons.receipt_long_outlined, Icons.receipt_long),
    _NavItem('Laporan', Icons.bar_chart_outlined, Icons.bar_chart_rounded),
    _NavItem('Pengguna', Icons.people_outline, Icons.people),
    _NavItem('Voucher', Icons.local_offer_outlined, Icons.local_offer),
  ];

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      final admin = vm.currentUser?.isAdmin ?? false;
      final items = admin ? _adminItems : _userItems;
      if (_selectedIndex >= items.length) _selectedIndex = 0;
      return LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 840;
          final page = _buildPage(vm, admin);
          if (wide) {
            return Scaffold(
              body: Row(
                children: [
                  _DesktopSidebar(
                    items: items,
                    selectedIndex: _selectedIndex,
                    isAdmin: admin,
                    onSelect: (index) => setState(() => _selectedIndex = index),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        _TopBar(
                          isAdmin: admin,
                          title: items[_selectedIndex].label,
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey('$admin-$_selectedIndex'),
                              child: page,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return Scaffold(
            appBar: AppBar(
              title: const WonkaLogo(compact: true),
              actions: [
                IconButton(
                  tooltip: 'Muat ulang data',
                  onPressed: vm.refresh,
                  icon: const Icon(Icons.refresh_rounded),
                ),
                const _ThemeModeButton(),
                IconButton(
                  tooltip: 'Tentang aplikasi',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const AboutPage()),
                  ),
                  icon: const Icon(Icons.info_outline),
                ),
                IconButton(
                  tooltip: 'Keluar',
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout_rounded),
                ),
                const SizedBox(width: 5),
              ],
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: KeyedSubtree(
                key: ValueKey('$admin-$_selectedIndex'),
                child: page,
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                for (var index = 0; index < items.length; index++)
                  NavigationDestination(
                    icon: !admin && index == 2 && vm.cartCount > 0
                        ? Badge(
                            label: Text('${vm.cartCount}'),
                            child: Icon(items[index].icon),
                          )
                        : Icon(items[index].icon),
                    selectedIcon: !admin && index == 2 && vm.cartCount > 0
                        ? Badge(
                            label: Text('${vm.cartCount}'),
                            child: Icon(items[index].selectedIcon),
                          )
                        : Icon(items[index].selectedIcon),
                    label: items[index].label,
                  ),
              ],
            ),
          );
        },
      );
    },
  );

  Widget _buildPage(StoreViewModel vm, bool admin) {
    if (admin) {
      return switch (_selectedIndex) {
        0 => const AdminDashboardPage(),
        1 => const AdminInventoryPage(),
        2 => const AdminOrdersPage(),
        3 => const AdminReportsPage(),
        4 => const AdminUsersPage(),
        _ => const AdminVouchersPage(),
      };
    }
    return switch (_selectedIndex) {
      0 => UserHomePage(onBrowse: () => setState(() => _selectedIndex = 1)),
      1 => const ShopPage(),
      2 => const CartPage(),
      3 => const FavoritesPage(),
      _ => const AccountPage(),
    };
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<StoreViewModel>().logout();
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton();

  @override
  Widget build(BuildContext context) => Consumer<ThemeViewModel>(
    builder: (context, theme, _) => IconButton(
      tooltip: theme.themeMode == ThemeMode.dark
          ? 'Gunakan mode terang'
          : 'Gunakan mode gelap',
      onPressed: () => context.read<ThemeViewModel>().toggleTheme(),
      icon: Icon(
        theme.themeMode == ThemeMode.dark
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
      ),
    ),
  );
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.items,
    required this.selectedIndex,
    required this.isAdmin,
    required this.onSelect,
  });
  final List<_NavItem> items;
  final int selectedIndex;
  final bool isAdmin;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    width: 248,
    color: WonkaTheme.chocolate,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(23, 25, 18, 28),
            child: WonkaLogo(light: true),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Icon(
                    isAdmin
                        ? Icons.admin_panel_settings_outlined
                        : Icons.auto_awesome,
                    color: WonkaTheme.gold,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAdmin ? 'ADMIN WORKSPACE' : 'CHOCOLATE CLUB',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        isAdmin ? 'Store management' : 'Member experience',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 16, 9),
            child: Text(
              'MENU UTAMA',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .42),
                fontSize: 9,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          for (var i = 0; i < items.length; i++)
            _SidebarTile(
              item: items[i],
              selected: i == selectedIndex,
              onTap: () => onSelect(i),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF5A382E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    color: WonkaTheme.gold,
                    size: 20,
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Pure imagination.',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Georgia',
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A little wonder goes a long way.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .62),
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
    child: Material(
      color: selected ? const Color(0xFF63463A) : Colors.transparent,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          child: Row(
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                color: selected ? WonkaTheme.gold : Colors.white60,
                size: 20,
              ),
              const SizedBox(width: 13),
              Text(
                item.label,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              if (selected)
                const Icon(
                  Icons.chevron_right,
                  color: WonkaTheme.gold,
                  size: 17,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.isAdmin, required this.title});
  final bool isAdmin;
  final String title;

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) => Container(
      height: 82,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isAdmin
                    ? 'ADMINISTRATOR / $title'
                    : 'WONKA CHOCOLATE HOUSE / $title',
                style: const TextStyle(
                  fontSize: 9,
                  color: WonkaTheme.gold,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hello, ${vm.currentUser?.name.split(' ').first ?? 'friend'}',
                style: TextStyle(
                  fontSize: 17,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: vm.refresh,
            icon: Icon(
              Icons.refresh_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const _ThemeModeButton(),
          IconButton(
            tooltip: 'Tentang aplikasi',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const AboutPage())),
            icon: const Icon(Icons.info_outline),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFFF0E5D3),
            backgroundImage: !isAdmin && vm.currentUser?.profilePhoto != null
                ? MemoryImage(base64Decode(vm.currentUser!.profilePhoto!))
                : null,
            child: !isAdmin && vm.currentUser?.profilePhoto != null
                ? null
                : Icon(
                    isAdmin
                        ? Icons.admin_panel_settings_outlined
                        : Icons.person_outline,
                    color: WonkaTheme.chocolate,
                  ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                vm.currentUser?.name ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 12,
                ),
              ),
              Text(
                isAdmin ? 'Administrator' : 'Member',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(width: 7),
          IconButton(
            tooltip: 'Keluar',
            onPressed: vm.logout,
            icon: Icon(
              Icons.logout_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
// updated
