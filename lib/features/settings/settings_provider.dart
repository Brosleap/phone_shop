import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Colors the user can choose from (stored by index).
const kColorChoices = <Color>[
  Colors.indigo,
  Colors.blue,
  Colors.teal,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.pink,
  Colors.purple,
];

class AppSettings {
  final int colorIndex;
  final ThemeMode themeMode;

  const AppSettings({this.colorIndex = 0, this.themeMode = ThemeMode.system});

  Color get seedColor => kColorChoices[colorIndex];

  AppSettings copyWith({int? colorIndex, ThemeMode? themeMode}) => AppSettings(
        colorIndex: colorIndex ?? this.colorIndex,
        themeMode: themeMode ?? this.themeMode,
      );
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kColor = 'color_index';
  static const _kMode = 'theme_mode';

  @override
  AppSettings build() {
    _load();
    return const AppSettings();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final c = prefs.getInt(_kColor) ?? 0;
    final m = prefs.getInt(_kMode) ?? ThemeMode.system.index;
    state = AppSettings(
      colorIndex: (c >= 0 && c < kColorChoices.length) ? c : 0,
      themeMode: (m >= 0 && m < ThemeMode.values.length)
          ? ThemeMode.values[m]
          : ThemeMode.system,
    );
  }

  Future<void> setColor(int index) async {
    state = state.copyWith(colorIndex: index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kColor, index);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMode, mode.index);
  }

  Future<void> reset() async {
    await setColor(0);
    await setThemeMode(ThemeMode.system);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
