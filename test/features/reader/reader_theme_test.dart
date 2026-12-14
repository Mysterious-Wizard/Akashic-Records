import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_reader_client/core/theme/reader_theme.dart';

void main() {
  group('ReaderTheme and Settings Tests', () {
    test('ReaderPalette palettes are properly defined', () {
      final oled = ReaderPalette.fromMode(ReaderThemeMode.oledBlack);
      expect(oled.backgroundColor, equals(const Color(0xFF000000)));
      expect(oled.brightness, equals(Brightness.dark));

      final charcoal = ReaderPalette.fromMode(ReaderThemeMode.midnightCharcoal);
      expect(charcoal.backgroundColor, equals(const Color(0xFF121212)));

      final sepia = ReaderPalette.fromMode(ReaderThemeMode.vintageSepia);
      expect(sepia.backgroundColor, equals(const Color(0xFFFBF0D9)));
      expect(sepia.brightness, equals(Brightness.light));

      final paper = ReaderPalette.fromMode(ReaderThemeMode.cleanPaper);
      expect(paper.backgroundColor, equals(const Color(0xFFFFFFFF)));
      expect(paper.brightness, equals(Brightness.light));
    });

    test('ReaderSettingsNotifier updates and persists values', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final notifier = ReaderSettingsNotifier(prefs);
      expect(notifier.state.themeMode, equals(ReaderThemeMode.oledBlack));
      expect(notifier.state.fontSize, equals(18.0));
      expect(notifier.state.dimmerOpacity, equals(0.0));

      // Update settings
      notifier.setThemeMode(ReaderThemeMode.vintageSepia);
      notifier.setFontFamily('Merriweather');
      notifier.setFontSize(22.0);
      notifier.setLineHeight(1.8);
      notifier.setParagraphSpacing(16.0);
      notifier.setVolumeNavigation(false);
      notifier.setKeepScreenOn(false);
      notifier.setDimmerOpacity(0.45);

      expect(notifier.state.themeMode, equals(ReaderThemeMode.vintageSepia));
      expect(notifier.state.fontFamily, equals('Merriweather'));
      expect(notifier.state.fontSize, equals(22.0));
      expect(notifier.state.lineHeight, equals(1.8));
      expect(notifier.state.paragraphSpacing, equals(16.0));
      expect(notifier.state.volumeNavigation, isFalse);
      expect(notifier.state.keepScreenOn, isFalse);
      expect(notifier.state.dimmerOpacity, equals(0.45));

      // Test clamp
      notifier.setDimmerOpacity(0.95);
      expect(notifier.state.dimmerOpacity, equals(0.75));

      // Verify new notifier reloads persisted values
      final reloaded = ReaderSettingsNotifier(prefs);
      expect(reloaded.state.themeMode, equals(ReaderThemeMode.vintageSepia));
      expect(reloaded.state.fontFamily, equals('Merriweather'));
      expect(reloaded.state.fontSize, equals(22.0));
      expect(reloaded.state.volumeNavigation, isFalse);
      expect(reloaded.state.dimmerOpacity, equals(0.75));
    });
  });
}
