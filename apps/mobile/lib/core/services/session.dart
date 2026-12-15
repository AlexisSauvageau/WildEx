import 'package:flutter/foundation.dart';

import '../../routes.dart';
import '../models/user_profile.dart';
import '../navigation/app_navigator.dart';
import 'token_storage.dart';

/// "Qui est connecté en ce moment ?"
/// `Session.user` est un ValueNotifier : les écrans qui l'écoutent (via ValueListenableBuilder) se redessinent tout seuls dès que le profil
/// change (après connexion, après rafraîchissement, après déconnexion).
class Session {
  Session._();

  static final ValueNotifier<UserProfile?> user = ValueNotifier<UserProfile?>(null);

  /// Appelée quand le back répond 401 sur une requête authentifiée
  /// (token expiré ou invalide) : on oublie tout et on renvoie vers Login
  static Future<void> handleUnauthorized() async {
    await TokenStorage.delete();
    user.value = null;
    navigatorKey.currentState
        ?.pushNamedAndRemoveUntil(Routes.logIn, (_) => false);
  }
}