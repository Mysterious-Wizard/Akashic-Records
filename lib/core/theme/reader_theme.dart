import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/base_url_provider.dart';

enum ReaderThemeMode {
  oledBlack,
  midnightCharcoal,
  vintageSepia,
  cleanPaper,
}

class ReaderPalette {
  final Color backgroundColor;
  final Color textColor;
  final Color surfaceColor;
  final Color secondaryTextColor;
  final Brightness brightness;

  const ReaderPalette({
    required this.backgroundColor,
    required this.textColor,
    required this.surfaceColor,
    required this.secondaryTextColor,
    required this.brightness,
  });

  static const oledBlack = ReaderPalette(
    backgroundColor: Color(0xFF000000),
    textColor: Color(0xFFE0E0E0),
    surfaceColor: Color(0xFF121212),
    secondaryTextColor: Color(0xFF9E9E9E),
    brightness: Brightness.dark,
  );

  static const midnightCharcoal = ReaderPalette(
    backgroundColor: Color(0xFF121212),
    textColor: Color(0xFFEDEDED),
    surfaceColor: Color(0xFF1E1E1E),
    secondaryTextColor: Color(0xFFAAAAAA),
    brightness: Brightness.dark,
  );

  static const vintageSepia = ReaderPalette(
    backgroundColor: Color(0xFFFBF0D9),
    textColor: Color(0xFF5F4B32),
    surfaceColor: Color(0xFFF3E5C8),
    secondaryTextColor: Color(0xFF8C7355),
    brightness: Brightness.light,
  );

  static const cleanPaper = ReaderPalette(
    backgroundColor: Color(0xFFFFFFFF),
    textColor: Color(0xFF1F1F1F),
    surfaceColor: Color(0xFFF5F5F5),
    secondaryTextColor: Color(0xFF757575),
    brightness: Brightness.light,
  );

  static ReaderPalette fromMode(ReaderThemeMode mode) {
    switch (mode) {
      case ReaderThemeMode.oledBlack:
        return oledBlack;
      case ReaderThemeMode.midnightCharcoal:
        return midnightCharcoal;
      case ReaderThemeMode.vintageSepia:
        return vintageSepia;
      case ReaderThemeMode.cleanPaper:
        return cleanPaper;
    }
  }
}

class ReaderSettings {
  final ReaderThemeMode themeMode;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final double paragraphSpacing;
  final bool volumeNavigation;
  final bool keepScreenOn;
  final double dimmerOpacity;

  const ReaderSettings({
    this.themeMode = ReaderThemeMode.oledBlack,
    this.fontFamily = 'Literata',
    this.fontSize = 18.0,
    this.lineHeight = 1.6,
    this.paragraphSpacing = 14.0,
    this.volumeNavigation = true,
    this.keepScreenOn = true,
    this.dimmerOpacity = 0.0,
  });

  ReaderPalette get palette => ReaderPalette.fromMode(themeMode);

  TextStyle getTextStyle() {
    final base = TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      color: palette.textColor,
    );

    try {
      if (!GoogleFonts.config.allowRuntimeFetching) {
        return base.copyWith(fontFamily: fontFamily);
      }
      switch (fontFamily) {
        case 'Merriweather':
          return GoogleFonts.merriweather(textStyle: base);
        case 'Lora':
          return GoogleFonts.lora(textStyle: base);
        case 'Inter':
          return GoogleFonts.inter(textStyle: base);
        case 'Roboto Slab':
          return GoogleFonts.robotoSlab(textStyle: base);
        case 'Literata':
        default:
          return GoogleFonts.literata(textStyle: base);
      }
    } catch (_) {
      return base.copyWith(fontFamily: fontFamily);
    }
  }

  ReaderSettings copyWith({
    ReaderThemeMode? themeMode,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    double? paragraphSpacing,
    bool? volumeNavigation,
    bool? keepScreenOn,
    double? dimmerOpacity,
  }) {
    return ReaderSettings(
      themeMode: themeMode ?? this.themeMode,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      paragraphSpacing: paragraphSpacing ?? this.paragraphSpacing,
      volumeNavigation: volumeNavigation ?? this.volumeNavigation,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      dimmerOpacity: dimmerOpacity ?? this.dimmerOpacity,
    );
  }
}

class ReaderSettingsNotifier extends StateNotifier<ReaderSettings> {
  final SharedPreferences? _prefs;

  static const _kThemeModeKey = 'reader_theme_mode';
  static const _kFontFamilyKey = 'reader_font_family';
  static const _kFontSizeKey = 'reader_font_size';
  static const _kLineHeightKey = 'reader_line_height';
  static const _kParagraphSpacingKey = 'reader_paragraph_spacing';
  static const _kVolumeNavKey = 'reader_volume_nav';
  static const _kKeepScreenOnKey = 'reader_keep_screen_on';
  static const _kDimmerOpacityKey = 'reader_dimmer_opacity';

  ReaderSettingsNotifier([this._prefs]) : super(_loadInitialSettings(_prefs));

  static ReaderSettings _loadInitialSettings(SharedPreferences? prefs) {
    if (prefs == null) return const ReaderSettings();

    final themeIndex = prefs.getInt(_kThemeModeKey) ?? 0;
    final themeMode = ReaderThemeMode
        .values[themeIndex.clamp(0, ReaderThemeMode.values.length - 1)];
    final fontFamily = prefs.getString(_kFontFamilyKey) ?? 'Literata';
    final fontSize = prefs.getDouble(_kFontSizeKey) ?? 18.0;
    final lineHeight = prefs.getDouble(_kLineHeightKey) ?? 1.6;
    final paragraphSpacing = prefs.getDouble(_kParagraphSpacingKey) ?? 14.0;
    final volumeNav = prefs.getBool(_kVolumeNavKey) ?? true;
    final keepScreenOn = prefs.getBool(_kKeepScreenOnKey) ?? true;
    final dimmerOpacity =
        (prefs.getDouble(_kDimmerOpacityKey) ?? 0.0).clamp(0.0, 0.75);

    return ReaderSettings(
      themeMode: themeMode,
      fontFamily: fontFamily,
      fontSize: fontSize,
      lineHeight: lineHeight,
      paragraphSpacing: paragraphSpacing,
      volumeNavigation: volumeNav,
      keepScreenOn: keepScreenOn,
      dimmerOpacity: dimmerOpacity,
    );
  }

  void setThemeMode(ReaderThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs?.setInt(_kThemeModeKey, mode.index);
  }

  void setFontFamily(String font) {
    state = state.copyWith(fontFamily: font);
    _prefs?.setString(_kFontFamilyKey, font);
  }

  void setFontSize(double size) {
    state = state.copyWith(fontSize: size);
    _prefs?.setDouble(_kFontSizeKey, size);
  }

  void setLineHeight(double height) {
    state = state.copyWith(lineHeight: height);
    _prefs?.setDouble(_kLineHeightKey, height);
  }

  void setParagraphSpacing(double spacing) {
    state = state.copyWith(paragraphSpacing: spacing);
    _prefs?.setDouble(_kParagraphSpacingKey, spacing);
  }

  void setVolumeNavigation(bool enabled) {
    state = state.copyWith(volumeNavigation: enabled);
    _prefs?.setBool(_kVolumeNavKey, enabled);
  }

  void setKeepScreenOn(bool enabled) {
    state = state.copyWith(keepScreenOn: enabled);
    _prefs?.setBool(_kKeepScreenOnKey, enabled);
  }

  void setDimmerOpacity(double opacity) {
    final clamped = opacity.clamp(0.0, 0.75);
    state = state.copyWith(dimmerOpacity: clamped);
    _prefs?.setDouble(_kDimmerOpacityKey, clamped);
  }
}

final readerSettingsProvider =
    StateNotifierProvider<ReaderSettingsNotifier, ReaderSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ReaderSettingsNotifier(prefs);
});
