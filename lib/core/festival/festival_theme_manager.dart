import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_date_config.dart';
import 'package:flutter_application_1/core/festival/festival_theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized state manager for TechNova's Dynamic Festival UI Theme System.
class FestivalThemeManager extends ChangeNotifier {
  FestivalThemeManager._();
  static final FestivalThemeManager instance = FestivalThemeManager._();

  static const String _modeKey = 'technova_festival_theme_mode';
  static const String _animKey = 'technova_festival_animations_enabled';

  static const String modeAuto = 'auto';
  static const String modeDefault = 'default';

  String _mode = modeAuto;
  bool _animationsEnabled = true;
  FestivalId _resolvedFestivalId = FestivalId.none;

  String get mode => _mode;
  bool get isAutomatic => _mode == modeAuto;
  bool get animationsEnabled => _animationsEnabled;
  FestivalId get activeFestivalId => _resolvedFestivalId;
  FestivalThemeData get currentTheme =>
      FestivalThemeData.byId(_resolvedFestivalId);
  bool get isFestivalActive => _resolvedFestivalId != FestivalId.none;
  List<FestivalThemeData> get allFestivals => FestivalThemeData.festivals;

  /// Loads saved preferences and resolves the active festival for today.
  Future<void> init([DateTime? now]) async {
    final prefs = await SharedPreferences.getInstance();
    _mode = prefs.getString(_modeKey) ?? modeAuto;
    _animationsEnabled = prefs.getBool(_animKey) ?? true;
    _resolve(now ?? DateTime.now());
  }

  /// Re-evaluates the automatic festival for [date] (defaults to today).
  void refreshAutoFestival([DateTime? date]) {
    final prev = _resolvedFestivalId;
    _resolve(date ?? DateTime.now());
    if (prev != _resolvedFestivalId) {
      notifyListeners();
    }
  }

  /// Sets the user's theme mode: `'auto'`, `'default'`, or a [FestivalId.name].
  Future<void> setMode(String newMode, {DateTime? testDate}) async {
    _mode = newMode;
    _resolve(testDate ?? DateTime.now());
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, _mode);
  }

  /// Enables or disables lightweight festival animations.
  Future<void> setAnimationsEnabled(bool enabled) async {
    if (_animationsEnabled == enabled) return;
    _animationsEnabled = enabled;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_animKey, enabled);
  }

  void _resolve(DateTime date) {
    if (_mode == modeDefault) {
      _resolvedFestivalId = FestivalId.none;
      return;
    }
    if (_mode == modeAuto) {
      _resolvedFestivalId = FestivalDateConfig.resolveFestivalForDate(date);
      return;
    }
    final matched = FestivalId.values.where((f) => f.name == _mode);
    _resolvedFestivalId = matched.isNotEmpty
        ? matched.first
        : FestivalDateConfig.resolveFestivalForDate(date);
  }
}
