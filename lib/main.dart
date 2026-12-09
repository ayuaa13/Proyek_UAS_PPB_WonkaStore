import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'repositories/store_repository.dart';
import 'config/dependency_container.dart';
import 'screens/auth_screen.dart';
import 'screens/store_shell.dart';
import 'theme.dart';
import 'viewmodels/store_view_model.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final viewModel = StoreViewModel(StoreRepository());
  await viewModel.initialize();
  runApp(
    MultiProvider(
      providers: DependencyContainer.providers(viewModel),
      child: const WonkaStoreApp(),
    ),
  );
}

class WonkaStoreApp extends StatelessWidget {
  const WonkaStoreApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Wonka Store',
        debugShowCheckedModeBanner: false,
        theme: WonkaTheme.light(),
        home: const _AppGate(),
      );
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) => Consumer<StoreViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Scaffold(
              body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: WonkaTheme.gold), SizedBox(height: 18), WonkaLogo(), SizedBox(height: 8), Text('Menyiapkan dunia cokelat...', style: TextStyle(color: WonkaTheme.muted))])),
            );
          }
          if (vm.currentUser == null) return const AuthScreen();
          return const StoreShell();
        },
      );
}
