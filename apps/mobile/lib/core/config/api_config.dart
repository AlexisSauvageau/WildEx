import 'package:flutter/foundation.dart';

/// Adresse du back Spring Boot : l'URL est choisie automatiquement
class ApiConfig {
  ApiConfig._();

  // Lue au moment de la compilation ; vide si on ne la fournit pas
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (kIsWeb) return 'http://localhost:8080';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  /// Le back peut renvoyer une URL complète ("https://...")
  static String resolveUrl(String url) {
    if (url.startsWith('http')) return url;
    return url.startsWith('/') ? '$baseUrl$url' : '$baseUrl/$url';
  }
}