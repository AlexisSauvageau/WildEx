import 'package:flutter/material.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/wild_image.dart';
import 'processing_screen.dart';

/// On montre la photo prise et on laisse le choix : lancer l'identification, ou reprendre une photo
class PhotoPreviewScreen extends StatelessWidget {
  const PhotoPreviewScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text('Confirm photo', style: Theme.of(context).textTheme.titleMedium),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // La photo prend toute la place restante
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: WildImage(filePath: imagePath, radius: 24),
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Identify species',
                icon: Icons.auto_awesome,
                // pushReplacement : on REMPLACE cet écran, pour qu'un "retour"
                // depuis le résultat ramène directement à la caméra.
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                      builder: (_) => ProcessingScreen(imagePath: imagePath)),
                ),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Retake',
                icon: Icons.refresh,
                onPressed: () => Navigator.of(context).pop(), // retour à la caméra
              ),
            ],
          ),
        ),
      ),
    );
  }
}