import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../models/plant_scan.dart';

/// Offline-safe botanical thumbnail card representing a captured plant photo.
class PlantThumbnail extends StatelessWidget {
  const PlantThumbnail({
    super.key,
    required this.style,
    this.size = 54,
    this.imageBytes,
  });

  final PlantVisualStyle style;
  final double size;
  final Uint8List? imageBytes;

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Image.memory(
          imageBytes!,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    final _ThumbnailPalette palette = _paletteFor(style);

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.bgStart, palette.bgEnd],
          ),
        ),
        child: CustomPaint(
          painter: _BotanicalLeafPainter(
            leafColor: palette.leaf,
            veinColor: palette.vein,
            accentColor: palette.accent,
            style: style,
          ),
        ),
      ),
    );
  }

  _ThumbnailPalette _paletteFor(PlantVisualStyle style) {
    switch (style) {
      case PlantVisualStyle.monstera:
        return const _ThumbnailPalette(
          bgStart: Color(0xFFD6DEC9),
          bgEnd: Color(0xFFB3C29F),
          leaf: Color(0xFF335221),
          vein: Color(0xFF8FB06A),
          accent: Color(0xFF567A39),
        );
      case PlantVisualStyle.pothos:
        return const _ThumbnailPalette(
          bgStart: Color(0xFFEAE3CF),
          bgEnd: Color(0xFFD7C9A6),
          leaf: Color(0xFF6B7D3B),
          vein: Color(0xFFB8A35E),
          accent: Color(0xFF9C7A2D),
        );
      case PlantVisualStyle.fiddleLeaf:
        return const _ThumbnailPalette(
          bgStart: Color(0xFFDDE0D6),
          bgEnd: Color(0xFFC2C6B8),
          leaf: Color(0xFF3B4F2B),
          vein: Color(0xFF9AA77F),
          accent: Color(0xFF8C4C3D),
        );
      case PlantVisualStyle.calathea:
        return const _ThumbnailPalette(
          bgStart: Color(0xFFDCE5D5),
          bgEnd: Color(0xFFB5C7A8),
          leaf: Color(0xFF2D4B28),
          vein: Color(0xFFA9C398),
          accent: Color(0xFF587C46),
        );
      case PlantVisualStyle.snakePlant:
        return const _ThumbnailPalette(
          bgStart: Color(0xFFE3E7D7),
          bgEnd: Color(0xFFC7D0B5),
          leaf: Color(0xFF426133),
          vein: Color(0xFF9BB47C),
          accent: Color(0xFFD1C68A),
        );
    }
  }
}

class _ThumbnailPalette {
  const _ThumbnailPalette({
    required this.bgStart,
    required this.bgEnd,
    required this.leaf,
    required this.vein,
    required this.accent,
  });

  final Color bgStart;
  final Color bgEnd;
  final Color leaf;
  final Color vein;
  final Color accent;
}

class _BotanicalLeafPainter extends CustomPainter {
  const _BotanicalLeafPainter({
    required this.leafColor,
    required this.veinColor,
    required this.accentColor,
    required this.style,
  });

  final Color leafColor;
  final Color veinColor;
  final Color accentColor;
  final PlantVisualStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;

    final Paint veinPaint = Paint()
      ..color = veinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final Path leafPath = Path()
      ..moveTo(w * 0.50, h * 0.14)
      ..quadraticBezierTo(w * 0.86, h * 0.34, w * 0.66, h * 0.78)
      ..quadraticBezierTo(w * 0.50, h * 0.88, w * 0.34, h * 0.78)
      ..quadraticBezierTo(w * 0.14, h * 0.34, w * 0.50, h * 0.14)
      ..close();

    canvas.drawPath(leafPath, leafPaint);

    // Central stem & veins
    canvas.drawLine(
      Offset(w * 0.50, h * 0.22),
      Offset(w * 0.50, h * 0.90),
      veinPaint,
    );
    for (final double yFactor in [0.38, 0.52, 0.66]) {
      canvas.drawLine(
        Offset(w * 0.50, h * yFactor),
        Offset(w * 0.66, h * (yFactor - 0.08)),
        veinPaint,
      );
      canvas.drawLine(
        Offset(w * 0.50, h * yFactor),
        Offset(w * 0.34, h * (yFactor - 0.08)),
        veinPaint,
      );
    }

    // Subtle accent spot for alert styles
    if (style == PlantVisualStyle.fiddleLeaf ||
        style == PlantVisualStyle.pothos) {
      canvas.drawCircle(
        Offset(w * 0.60, h * 0.58),
        w * 0.07,
        Paint()..color = accentColor.withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BotanicalLeafPainter oldDelegate) {
    return oldDelegate.style != style ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.veinColor != veinColor;
  }
}
