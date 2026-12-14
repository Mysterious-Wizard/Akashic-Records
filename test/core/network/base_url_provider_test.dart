import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_reader_client/core/network/base_url_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BaseUrlProvider & BaseUrlNotifier Tests', () {
    test('defaults to empty string when no override or environment define is present', () {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(null),
        ],
      );
      addTearDown(container.dispose);

      final baseUrl = container.read(baseUrlProvider);
      expect(baseUrl, equals(''));
    });

    test('loads saved base URL override from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        kBaseUrlStorageKey: 'https://my-cloudflare-tunnel.trycloudflare.com',
      });
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final baseUrl = container.read(baseUrlProvider);
      expect(
        baseUrl,
        equals('https://my-cloudflare-tunnel.trycloudflare.com'),
      );
    });

    test('dynamically updates and persists new base URL override', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(baseUrlNotifierProvider.notifier);

      // Set Cloudflare tunnel URL with trailing slash
      await notifier.setBaseUrl('https://novel-tunnel.trycloudflare.com/');

      // Verify trailing slash was sanitized
      expect(
        container.read(baseUrlProvider),
        equals('https://novel-tunnel.trycloudflare.com'),
      );

      // Verify persisted in SharedPreferences
      expect(
        prefs.getString(kBaseUrlStorageKey),
        equals('https://novel-tunnel.trycloudflare.com'),
      );
    });

    test(
        'sanitizes input URL: adds https scheme if missing, strips trailing slashes',
        () {
      expect(
        BaseUrlNotifier.sanitizeUrl('tunnel.example.com/'),
        equals('https://tunnel.example.com'),
      );
      expect(
        BaseUrlNotifier.sanitizeUrl('http://192.168.1.50:8000/'),
        equals('http://192.168.1.50:8000'),
      );
      expect(
        BaseUrlNotifier.sanitizeUrl('   '),
        equals(''),
      );
    });

    test('resets to default and clears storage override', () async {
      SharedPreferences.setMockInitialValues({
        kBaseUrlStorageKey: 'https://old-tunnel.trycloudflare.com',
      });
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(baseUrlNotifierProvider.notifier);
      expect(
        container.read(baseUrlProvider),
        equals('https://old-tunnel.trycloudflare.com'),
      );

      await notifier.resetBaseUrl();

      expect(container.read(baseUrlProvider), equals(''));
      expect(prefs.containsKey(kBaseUrlStorageKey), isFalse);
    });
  });
}
