import 'package:flutter/material.dart';

/// Motodash design tokens — cool wash-ops palette (teal + slate).
/// Avoids purple-on-white and cream/terracotta AI clichés.
abstract final class AppColors {
  static const Color ink = Color(0xFF0B1F2A);
  static const Color inkMuted = Color(0xFF4A5C68);
  static const Color inkFaint = Color(0xFF7A8B96);

  static const Color tealDeep = Color(0xFF0A5C5C);
  static const Color teal = Color(0xFF0E8A82);
  static const Color tealBright = Color(0xFF1AB3A6);
  static const Color tealSoft = Color(0xFFD5F2EF);

  static const Color canvas = Color(0xFFEEF3F5);
  static const Color canvasAlt = Color(0xFFE2EBEF);
  static const Color surface = Color(0xFFF8FBFC);
  static const Color surfaceRaised = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFD0DCE3);
  static const Color borderStrong = Color(0xFFB4C4CE);

  static const Color success = Color(0xFF1F7A4D);
  static const Color warning = Color(0xFFB86E1A);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerSoft = Color(0xFFFCE8E6);

  static const Color washerAccent = Color(0xFF0E8A82);
  static const Color ownerAccent = Color(0xFF1D4E78);

  static const LinearGradient heroWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0B1F2A),
      Color(0xFF0A3D44),
      Color(0xFF0E6B63),
    ],
    stops: [0.0, 0.45, 1.0],
  );

  static const LinearGradient softCanvas = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF4F8FA), Color(0xFFE8F0F3)],
  );
}
