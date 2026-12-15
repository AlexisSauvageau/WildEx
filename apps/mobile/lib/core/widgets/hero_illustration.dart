import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Grande illustration (le paysage avec montagnes et soleil)
class HeroIllustration extends StatelessWidget {
  const HeroIllustration({
    super.key,
    this.asset,
    this.height = 200,
    this.radius = 24,
    this.fallbackIcon,
  });

  final String? asset;
  final double height;
  final double radius;
  final IconData? fallbackIcon; // icône optionnelle au centre du placeholder

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: asset == null
            ? _fallback()
            : Image.asset(
          asset!,
          fit: BoxFit.cover,
          // Si le fichier n'existe pas -> on tombe sur le placeholder.
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      ),
    );
  }

  Widget _fallback() {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _LandscapePainter()),
        if (fallbackIcon != null)
          Center(child: Icon(fallbackIcon, size: 72, color: AppColors.orange)),
      ],
    );
  }
}

/// Dessine un paysage très simple : ciel, soleil, montagnes, colline, sapins.
/// "CustomPainter" = on dessine nous-mêmes avec un Canvas, comme sur une feuille.
class _LandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1) Le ciel (dégradé jaune pâle)
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF3D6), Color(0xFFFFE0A0)],
        ).createShader(rect),
    );

    // 2) Le soleil
    canvas.drawCircle(Offset(w * 0.55, h * 0.4), h * 0.28,
        Paint()..color = AppColors.yellow.withAlpha(200));

    // 3) Les montagnes
    final mountains = Path()
      ..moveTo(0, h * 0.75)
      ..lineTo(w * 0.28, h * 0.42)
      ..lineTo(w * 0.52, h * 0.68)
      ..lineTo(w * 0.78, h * 0.4)
      ..lineTo(w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(mountains, Paint()..color = const Color(0xFFD9A877));

    // 4) La colline verte
    final hill = Path()
      ..moveTo(0, h * 0.82)
      ..quadraticBezierTo(w * 0.5, h * 0.58, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF6A9A3E));

    // 5) Quelques sapins (des triangles)
    final tree = Paint()..color = const Color(0xFF3F6B2A);
    for (var i = 0; i < 6; i++) {
      final x = w * (0.08 + i * 0.17);
      final base = h * (0.9 + (i.isEven ? 0.0 : 0.04));
      final tri = Path()
        ..moveTo(x, base - h * 0.28)
        ..lineTo(x - h * 0.08, base)
        ..lineTo(x + h * 0.08, base)
        ..close();
      canvas.drawPath(tri, tree);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}