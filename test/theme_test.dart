import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wonka_store/theme.dart';

void main() {
  test('light theme uses Material 3 and a seed-derived color scheme', () {
    final theme = WonkaTheme.light(seedColor: const Color(0xFF386653));

    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, const Color(0xFF386653));
  });

  test('dark theme is available and uses a dark surface', () {
    final theme = WonkaTheme.dark();

    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF211A17));
  });
}

