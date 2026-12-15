import 'package:flutter/material.dart';

/// Clé globale du Navigator : elle permet de changer d'écran depuis du code
/// qui n'a pas de "context" (par exemple quand le token expire en plein milieu d'un appel réseau, voir session.dart)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();