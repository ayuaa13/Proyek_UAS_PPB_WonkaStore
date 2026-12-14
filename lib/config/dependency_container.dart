import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/datasources/region_api_service.dart';
import '../data/repositories/device_services_repository_impl.dart';
import '../data/repositories/region_repository_impl.dart';
import '../presentation/viewmodels/cart_view_model.dart';
import '../presentation/viewmodels/checkout_view_model.dart';
import '../presentation/viewmodels/favorites_view_model.dart';
import '../presentation/viewmodels/home_view_model.dart';
import '../presentation/viewmodels/orders_view_model.dart';
import '../presentation/viewmodels/profile_view_model.dart';
import '../presentation/viewmodels/theme_view_model.dart';
import '../viewmodels/store_view_model.dart';

/// Composition root (DI) — tempat semua implementasi dirangkai dengan kontraknya.
class DependencyContainer {
  static List<SingleChildWidget> providers(
    StoreViewModel store,
    ThemeViewModel theme,
  ) => [
    ChangeNotifierProvider<StoreViewModel>.value(value: store),
    ChangeNotifierProvider<ThemeViewModel>.value(value: theme),
    ChangeNotifierProvider(create: (_) => HomeViewModel(store)),
    ChangeNotifierProvider(create: (_) => CartViewModel(store)),
    ChangeNotifierProvider(create: (_) => FavoritesViewModel(store)),
    ChangeNotifierProvider(create: (_) => OrdersViewModel(store)),
    ChangeNotifierProvider(
      create: (_) => ProfileViewModel(store, DeviceServicesRepositoryImpl()),
    ),
    ChangeNotifierProvider(
      create: (_) => CheckoutViewModel(
        regions: RegionRepositoryImpl(RegionApiService()),
        device: DeviceServicesRepositoryImpl(),
        store: store,
      ),
    ),
  ];
}

