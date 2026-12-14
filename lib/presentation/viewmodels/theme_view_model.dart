import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi tampilan aplikasi. Nilainya disimpan agar tetap berlaku
/// setelah aplikasi ditutup dan dibuka kembali.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _modeKey = 'wonka_theme_mode';
  static const _seedKey = 'wonka_theme_seed_color';

  static const List<Color> availableSeedColors = [
    Color(0xFF472820), // Wonka Chocolate
    Color(0xFF74384A), // Berry Burgundy
    Color(0xFF386653), // Mint Forest
  ];

  final SharedPreferencesAsync _preferences;
  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = availableSeedColors.first;

  ThemeMode get themeMode => _themeMode;
  Color get seedColor => _seedColor;

  Future<void> initialize() async {
    final savedMode = await _preferences.getString(_modeKey);
    final savedSeed = await _preferences.getInt(_seedKey);

    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => ThemeMode.system,
    );

    if (savedSeed != null) {
      final candidate = Color(savedSeed);
      if (availableSeedColors.contains(candidate)) _seedColor = candidate;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _preferences.setString(_modeKey, mode.name);
    notifyListeners();
  }

  Future<void> toggleTheme() => setThemeMode(
    _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
  );

  Future<void> setSeedColor(Color color) async {
    if (!availableSeedColors.contains(color) || _seedColor == color) return;
    _seedColor = color;
    await _preferences.setInt(_seedKey, color.toARGB32());
    notifyListeners();
  }
}

//

