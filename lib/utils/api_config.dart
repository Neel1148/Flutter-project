import 'package:flutter/foundation.dart';

/// Where the CodeIgniter API lives.
///
///  * Auto-discovery: fetches the active tunnel URL from [discoveryUrl]
///    (published automatically by `technova_api/start_api_tunnel.ps1`).
///  * Optional override: pass `--dart-define=API_ORIGIN=http://...` at build time.
///  * Fallback [tunnelUrl] -> used if [discoveryUrl] hasn't loaded yet.
///  * Same Wi-Fi -> set [discoveryUrl] and [tunnelUrl] to null, [lanIp] to PC Wi-Fi IP.
///  * Emulator / desktop -> set [discoveryUrl], [tunnelUrl], and [lanIp] to null.
class ApiConfig {
  static const int port = 8080;

  /// Optional build-time override (`--dart-define=API_ORIGIN=...`).
  /// Keep defaultValue empty so phones on other networks use auto-discovery.
  static const String apiOrigin = String.fromEnvironment(
    'API_ORIGIN',
    defaultValue: '',
  );

  /// Fixed Firebase Hosting JSON that always holds the latest Pinggy URL.
  static const String discoveryUrl =
      'https://flutter1-5e326.web.app/api_url.json';

  /// Fallback tunnel origin (without trailing `/api`) if offline on first boot.
  static const String tunnelUrl =
      'https://mfooc-110-225-253-160.run.pinggy-free.link';
  static const String? lanIp = null;

  static String? _liveOrigin;

  static String? get liveOrigin => _liveOrigin;

  static void setLiveOrigin(String? origin) {
    final normalized = normalizeOrigin(origin);
    _liveOrigin = normalized.isEmpty ? null : normalized;
  }

  static String normalizeOrigin(String? raw) {
    if (raw == null) return '';
    var s = raw.trim();
    while (s.endsWith('/')) {
      s = s.substring(0, s.length - 1);
    }
    if (s.endsWith('/api')) {
      s = s.substring(0, s.length - 4);
    }
    return s;
  }

  static String get origin {
    if (apiOrigin.trim().isNotEmpty) {
      return normalizeOrigin(apiOrigin);
    }
    if (_liveOrigin != null) {
      return _liveOrigin!;
    }
    if (tunnelUrl != null && tunnelUrl!.isNotEmpty) {
      return normalizeOrigin(tunnelUrl);
    }
    if (lanIp != null) return 'http://$lanIp:$port';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port';
    }
    return 'http://localhost:$port';
  }

  static String get baseUrl => '$origin/api';

  /// Turns relative API paths like `/uploads/avatars/...` into full URLs.
  static String resolveUrl(String? url) {
    final trimmed = (url ?? '').trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return trimmed.startsWith('/') ? '$origin$trimmed' : '$origin/$trimmed';
  }
}
