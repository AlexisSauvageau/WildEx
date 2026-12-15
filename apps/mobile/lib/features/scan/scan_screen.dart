import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../states/error_states.dart';
import 'photo_preview_screen.dart';

/// Écran "caméra"
/// ⚠️ Version simplifiée : au lieu d'un aperçu caméra en direct, on dessine
/// un viseur et, au clic sur le bouton rond, on ouvre l'appareil photo du
/// téléphone via `image_picker`.
/// TODO: pour avoir le vrai aperçu en direct comme sur la maquette, passer
/// au package `camera` (CameraController + CameraPreview) et gérer le flash,
/// le changement de caméra avant/arrière, etc.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _picker = ImagePicker();
  bool _busy = false; // évite de lancer deux fois la caméra si on tape vite
  bool _flashOn = false; // purement visuel pour l'instant

  /// Ouvre la caméra (ou la galerie) puis envoie vers l'écran de confirmation.
  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85, // compresse un peu : upload plus rapide vers le back
        maxWidth: 1920,
      );
      if (file == null) return; // l'utilisateur a annulé
      if (!mounted) return;

      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PhotoPreviewScreen(imagePath: file.path)));
    } on PlatformException {
      // Typiquement : permission caméra / photos refusée.
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const CameraPermissionDeniedScreen()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Faux "fond de caméra" : un dégradé vert très sombre
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF22351C), Color(0xFF0B0F0A)],
                ),
              ),
            ),
          ),

          // Le viseur (4 coins blancs) + un petit texte d'aide
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 120, 40, 200),
              child: CustomPaint(painter: _ViewfinderPainter()),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            bottom: 120,
            child: Center(
              child: Text('Frame the animal',
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
            ),
          ),

          // Barre du haut : fermer + flash
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RoundIconButton(
                      icon: Icons.close, onTap: () => Navigator.of(context).pop()),
                  _RoundIconButton(
                    icon: _flashOn ? Icons.flash_on : Icons.flash_off,
                    // TODO: brancher sur controller.setFlashMode(...)
                    onTap: () => setState(() => _flashOn = !_flashOn),
                  ),
                ],
              ),
            ),
          ),

          // Barre du bas : sélecteur Photo/Gallery + déclencheur
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Petit sélecteur "Photo | Gallery"
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Pill(label: 'Photo', selected: true, onTap: () {}),
                          _Pill(
                              label: 'Gallery',
                              selected: false,
                              onTap: () => _pick(ImageSource.gallery)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Miniature de la dernière photo -> ouvre la galerie
                        _RoundIconButton(
                            icon: Icons.photo_library_outlined,
                            onTap: () => _pick(ImageSource.gallery)),
                        // Le gros déclencheur blanc
                        GestureDetector(
                          onTap: () => _pick(ImageSource.camera),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            padding: const EdgeInsets.all(5),
                            child: Container(
                              decoration: const BoxDecoration(
                                  color: Colors.white, shape: BoxShape.circle),
                              child: _busy
                                  ? const Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(strokeWidth: 3),
                              )
                                  : null,
                            ),
                          ),
                        ),
                        // TODO: basculer caméra avant/arrière
                        _RoundIconButton(icon: Icons.cameraswitch_outlined, onTap: () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.black : Colors.white,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Dessine les quatre coins du viseur (des "L" blancs arrondis)
class _ViewfinderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const len = 36.0; // longueur de chaque branche du "L"
    final w = size.width;
    final h = size.height;

    // Haut-gauche
    canvas.drawLine(const Offset(0, 0), const Offset(len, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, len), paint);
    // Haut-droite
    canvas.drawLine(Offset(w, 0), Offset(w - len, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, len), paint);
    // Bas-gauche
    canvas.drawLine(Offset(0, h), Offset(len, h), paint);
    canvas.drawLine(Offset(0, h), Offset(0, h - len), paint);
    // Bas-droite
    canvas.drawLine(Offset(w, h), Offset(w - len, h), paint);
    canvas.drawLine(Offset(w, h), Offset(w, h - len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}