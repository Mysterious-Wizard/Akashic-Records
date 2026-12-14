import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Environment override or default emulator URL (defaults to empty string for open-source setup)
const String kDefaultBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: '',
);

/// Key used in local storage for user override
const String kBaseUrlStorageKey = 'api_base_url_override';

/// Provider for SharedPreferences instance.
/// Can be overridden in ProviderScope or resolved lazily.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) {
  return null;
});

class BaseUrlNotifier extends StateNotifier<String> {
  final SharedPreferences? _prefs;

  BaseUrlNotifier([this._prefs])
      : super(_prefs?.getString(kBaseUrlStorageKey) ?? kDefaultBaseUrl);

  /// Sets user-provided base URL (e.g. Cloudflare tunnel URL) and saves to local storage.
  Future<void> setBaseUrl(String newUrl) async {
    final sanitized = sanitizeUrl(newUrl);
    state = sanitized;
    if (_prefs != null) {
      if (sanitized.isEmpty) {
        await _prefs.remove(kBaseUrlStorageKey);
      } else {
        await _prefs.setString(kBaseUrlStorageKey, sanitized);
      }
    }
  }

  /// Resets back to default environment / unconfigured URL and clears override from local storage.
  Future<void> resetBaseUrl() async {
    state = kDefaultBaseUrl;
    if (_prefs != null) {
      await _prefs.remove(kBaseUrlStorageKey);
    }
  }

  /// Normalizes and trims URL, ensuring http/https scheme and removing trailing slashes.
  static String sanitizeUrl(String url) {
    var trimmed = url.trim();
    if (trimmed.isEmpty) return '';
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}

/// Dynamic Base URL provider.
final baseUrlNotifierProvider =
    StateNotifierProvider<BaseUrlNotifier, String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BaseUrlNotifier(prefs);
});

/// Alias provider for direct base URL reading.
final baseUrlProvider = Provider<String>((ref) {
  return ref.watch(baseUrlNotifierProvider);
});
