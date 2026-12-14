import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../presentation/viewmodels/theme_view_model.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tentang & tampilan')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const WonkaLogo(),
                      const SizedBox(height: 18),
                      Text(
                        'Wonka Store',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: WonkaTheme.chocolate,
                            ),
                      ),

                      const SizedBox(height: 6),
                      const Text(
                        'Aplikasi simulasi toko cokelat dengan katalog, keranjang, voucher, checkout, dan panel admin.',
                        style: TextStyle(color: WonkaTheme.muted, height: 1.5),
                      ),
                      const Divider(height: 28),
                      const _InfoLine(
                        label: 'Versi aplikasi',
                        value: appVersion,
                      ),
                      const _InfoLine(
                        label: 'Lingkungan build',
                        value: appEnvironment,
                      ),
                      const _InfoLine(
                        label: 'Arsitektur',
                        value: 'MVVM + Clean Architecture',
                      ),
                      const _InfoLine(
                        label: 'Database lokal',
                        value: 'SQLite + SharedPreferences',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Consumer<ThemeViewModel>(
                    builder: (context, theme, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mode tampilan',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: WonkaTheme.chocolate,
                              ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Pilihan ini disimpan pada perangkat dan digunakan lagi saat aplikasi dibuka.',
                          style: TextStyle(
                            color: WonkaTheme.muted,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final entry in const [
                              (
                                ThemeMode.system,
                                'Ikuti perangkat',
                                Icons.brightness_auto_outlined,
                              ),
                              (
                                ThemeMode.light,
                                'Terang',
                                Icons.light_mode_outlined,
                              ),
                              (
                                ThemeMode.dark,
                                'Gelap',
                                Icons.dark_mode_outlined,
                              ),
                            ])
                              ChoiceChip(
                                avatar: Icon(entry.$3, size: 17),
                                label: Text(entry.$2),
                                selected: theme.themeMode == entry.$1,
                                onSelected: (_) => theme.setThemeMode(entry.$1),
                              ),
                          ],
                        ),
                        const Divider(height: 28),
                        Text(
                          'Warna benih Material 3',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: WonkaTheme.chocolate,
                              ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Pilih warna utama untuk menghasilkan skema warna aplikasi.',
                          style: TextStyle(color: WonkaTheme.muted),
                        ),
                        const SizedBox(height: 13),
                        Wrap(
                          spacing: 14,
                          children: [
                            for (
                              var index = 0;
                              index < ThemeViewModel.availableSeedColors.length;
                              index++
                            )
                              _SeedColorButton(
                                color:
                                    ThemeViewModel.availableSeedColors[index],
                                label: const ['Wonka', 'Berry', 'Mint'][index],
                                selected:
                                    theme.seedColor ==
                                    ThemeViewModel.availableSeedColors[index],
                                onTap: () => theme.setSeedColor(
                                  ThemeViewModel.availableSeedColors[index],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catatan penggunaan',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: WonkaTheme.chocolate,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Aplikasi ini dibuat untuk demonstrasi akademik. Pembayaran hanya simulasi. Akun, keranjang, favorit, profil, voucher, pesanan, dan cache wilayah tersimpan secara lokal pada perangkat atau browser yang digunakan.',
                        style: TextStyle(color: WonkaTheme.muted, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: WonkaTheme.muted)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: WonkaTheme.chocolate,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SeedColorButton extends StatelessWidget {
  const _SeedColorButton({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.onSurface
                : Colors.transparent,
            width: 3,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : null,
      ),
    ),
  );
}
// updated
