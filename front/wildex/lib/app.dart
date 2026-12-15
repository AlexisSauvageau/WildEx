import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/auth/signup_screen.dart';
import 'features/auth/splash_screen.dart';
import 'features/shell/main_shell.dart';
import 'routes.dart';

/// widget racine : configure le thème et la liste des écrans
class WildexApp extends StatelessWidget {
  const WildexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WildEx',
      debugShowCheckedModeBanner: false,

      // Thème clair ET thème sombre
      // ThemeMode.system = on suit le réglage du téléphone
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      // Premier écran affiché au lancement
      initialRoute: Routes.splash,

      // Table de correspondance "adresse -> écran"
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.onboarding: (_) => const OnboardingScreen(),
        Routes.signUp: (_) => const SignUpScreen(),
        Routes.logIn: (_) => const LogInScreen(),
        Routes.home: (_) => const MainShell(),
      },
    );
  }
}