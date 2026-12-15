import 'package:flutter/material.dart';

import 'app.dart';

/// Point d'entrée de l'application : exécuté quand on lance WildEx
void main() {
  // Nécessaire si on fait des choses "asynchrones" avant runApp
  // (plus tard : lire le token de connexion, etc.)
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WildexApp());
}