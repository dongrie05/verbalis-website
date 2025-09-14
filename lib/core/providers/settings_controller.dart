import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState {
  final bool musicEnabled;
  final double musicVolume;
  final bool soundEnabled;
  final double soundVolume;
  final Locale currentLocale;
  final bool isDarkMode;
  final double textScale;
  // Connections game progress (legacy field used by Connections)
  final int currentLevel;
  // Word Search game progress (kept separate to avoid mixing)
  final int wordSearchLevel;

  const SettingsState({
    this.musicEnabled = true,
    this.musicVolume = 0.8,
    this.soundEnabled = true,
    this.soundVolume = 0.8,
    this.currentLocale = const Locale('pt', 'PT'),
    this.isDarkMode = false,
    this.textScale = 1.0,
    this.currentLevel = 1,
    this.wordSearchLevel = 1,
  });

  SettingsState copyWith({
    bool? musicEnabled,
    double? musicVolume,
    bool? soundEnabled,
    double? soundVolume,
    Locale? currentLocale,
    bool? isDarkMode,
    double? textScale,
    int? currentLevel,
    int? wordSearchLevel,
  }) {
    return SettingsState(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicVolume: musicVolume ?? this.musicVolume,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      currentLocale: currentLocale ?? this.currentLocale,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      textScale: textScale ?? this.textScale,
      currentLevel: currentLevel ?? this.currentLevel,
      wordSearchLevel: wordSearchLevel ?? this.wordSearchLevel,
    );
  }
}

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController() : super(const SettingsState()) {
    _loadSettings();
  }

  static const String _musicEnabledKey = 'music_enabled';
  static const String _musicVolumeKey = 'music_volume';
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _soundVolumeKey = 'sound_volume';
  static const String _localeKey = 'current_locale';
  static const String _darkModeKey = 'dark_mode';
  static const String _textScaleKey = 'text_scale';
  static const String _currentLevelKey = 'current_level';
  static const String _wordSearchLevelKey = 'word_search_level';

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    final musicEnabled = prefs.getBool(_musicEnabledKey) ?? true;
    final musicVolume = prefs.getDouble(_musicVolumeKey) ?? 0.8;
    final soundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
    final soundVolume = prefs.getDouble(_soundVolumeKey) ?? 0.8;
    final localeCode = prefs.getString(_localeKey) ?? 'pt_PT';
    final isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    final textScale = prefs.getDouble(_textScaleKey) ?? 1.0;
    final currentLevel = prefs.getInt(_currentLevelKey) ?? 1;
    final wordSearchLevel = prefs.getInt(_wordSearchLevelKey) ?? 1;

    final locale = Locale(
      localeCode.split('_')[0],
      localeCode.split('_')[1],
    );

    state = state.copyWith(
      musicEnabled: musicEnabled,
      musicVolume: musicVolume,
      soundEnabled: soundEnabled,
      soundVolume: soundVolume,
      currentLocale: locale,
      isDarkMode: isDarkMode,
      textScale: textScale,
      currentLevel: currentLevel,
      wordSearchLevel: wordSearchLevel,
    );
  }

  Future<void> setMusicEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicEnabledKey, enabled);
    state = state.copyWith(musicEnabled: enabled);
  }

  Future<void> setMusicVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_musicVolumeKey, volume);
    state = state.copyWith(musicVolume: volume);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
    state = state.copyWith(soundEnabled: enabled);
  }

  Future<void> setSoundVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_soundVolumeKey, volume);
    state = state.copyWith(soundVolume: volume);
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, '${locale.languageCode}_${locale.countryCode}');
    state = state.copyWith(currentLocale: locale);
  }

  Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
    state = state.copyWith(isDarkMode: isDark);
  }

  Future<void> setTextScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_textScaleKey, scale);
    state = state.copyWith(textScale: scale);
  }

  Future<void> setCurrentLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentLevelKey, level);
    state = state.copyWith(currentLevel: level);
  }

  Future<void> incrementLevel() async {
    await setCurrentLevel(state.currentLevel + 1);
  }

  // Word Search specific progress
  Future<void> setWordSearchLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_wordSearchLevelKey, level);
    state = state.copyWith(wordSearchLevel: level);
  }

  Future<void> incrementWordSearchLevel() async {
    await setWordSearchLevel(state.wordSearchLevel + 1);
  }
}

final settingsProvider = StateNotifierProvider<SettingsController, SettingsState>(
  (ref) => SettingsController(),
);
