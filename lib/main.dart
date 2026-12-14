import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'repositories/store_repository.dart';
import 'config/dependency_container.dart';
import 'presentation/viewmodels/theme_view_model.dart';
import 'screens/auth_screen.dart';
import 'screens/store_shell.dart';
import 'theme.dart';
import 'viewmodels/store_view_model.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final viewModel = StoreViewModel(StoreRepository());
  final themeViewModel = ThemeViewModel();
  await Future.wait([viewModel.initialize(), themeViewModel.initialize()]);
  runApp(
    MultiProvider(
      providers: DependencyContainer.providers(viewModel, themeViewModel),
      child: const WonkaStoreApp(),
    ),
  );
}


class WonkaStoreApp extends StatelessWidget {
  const WonkaStoreApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer<ThemeViewModel>(
    builder: (context, theme, _) => MaterialApp(
      title: 'Wonka Store',
      debugShowCheckedModeBanner: false,
      theme: WonkaTheme.light(seedColor: theme.seedColor),
      darkTheme: WonkaTheme.dark(seedColor: theme.seedColor),
      themeMode: theme.themeMode,
      home: const _AppGate(),
    ),
  );
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
    builder: (context, vm, _) {
      if (vm.isLoading) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: WonkaTheme.gold),
                const SizedBox(height: 18),
                const WonkaLogo(),
                const SizedBox(height: 8),
                Text(
                  'Menyiapkan dunia cokelat...',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      }
      if (vm.currentUser == null) return const AuthScreen();
      return const StoreShell();
    },
  );
}

