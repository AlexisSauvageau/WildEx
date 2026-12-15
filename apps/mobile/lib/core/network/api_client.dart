import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../services/session.dart';
import '../services/token_storage.dart';

/// Erreur renvoyée par le back (ou problème réseau)
/// `message` est déjà écrit pour être affiché tel quel à l'utilisateur
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.isNetworkError = false});

  final String message;
  final int? statusCode; // 400, 401, 409, 500...  (null = pas de réponse)
  final bool isNetworkError; // true = pas d'internet / serveur injoignable

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Client HTTP : ajoute l'URL du back, le JSON, le token, et transforme les erreurs en `ApiException`
class ApiClient {
  ApiClient._();

  static const _timeout = Duration(seconds: 15);

  static Future<Map<String, dynamic>> get(
      String path, {
        bool auth = true,
        bool handleUnauthorized = true,
      }) =>
      _send('GET', path, auth: auth, handleUnauthorized: handleUnauthorized);

  static Future<Map<String, dynamic>> post(
      String path, {
        Map<String, dynamic>? body,
        bool auth = true,
      }) =>
      _send('POST', path, body: body, auth: auth);

  static Future<Map<String, dynamic>> _send(
      String method,
      String path, {
        Map<String, dynamic>? body,
        required bool auth,
        bool handleUnauthorized = true,
      }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');

    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (auth) {
      final token = await TokenStorage.read();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    final http.Response response;
    try {
      response = method == 'GET'
          ? await http.get(uri, headers: headers).timeout(_timeout)
          : await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.',
          isNetworkError: true);
    } catch (_) {
      throw const ApiException(
          'Could not reach the server. Check your internet connection.',
          isNetworkError: true);
    }

    // On décode nous-mêmes en UTF-8 : sans "charset" dans la réponse, les accents seraient cassés
    final text = utf8.decode(response.bodyBytes);
    Map<String, dynamic> json = {};
    if (text.isNotEmpty) {
      try {
        final decoded = jsonDecode(text);
        if (decoded is Map<String, dynamic>) json = decoded;
      } catch (_) {}
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return json;

    // Token expiré / invalide sur une requête authentifiée -> retour au Login.
    if (auth && response.statusCode == 401 && handleUnauthorized) {
      await Session.handleUnauthorized();
    }
    throw ApiException(_messageFor(response.statusCode, json),
        statusCode: response.statusCode);
  }

  /// Message lisible selon le code HTTP
  static String _messageFor(int status, Map<String, dynamic> json) {
    switch (status) {
      case 400:
        return 'Please check the information you entered.';
      case 401:
        return 'Your session has expired. Please log in again.';
      case 409:
      // Le back dit précisément si c'est l'email ou le pseudo, MAIS Spring
      // Boot masque le champ "message" par défaut. Pour l'activer :
      //   server.error.include-message=always   (application.properties)
        final backendMessage = json['message'];
        return backendMessage is String && backendMessage.isNotEmpty
            ? backendMessage
            : 'This email or username is already in use.';
      default:
        return status >= 500
            ? 'Server error. Please try again later.'
            : 'Something went wrong. Please try again.';
    }
  }
}