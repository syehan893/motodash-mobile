import 'package:flutter/material.dart';

/// Motodash design tokens — Airbnb-inspired warm neutrals + coral CTA.
abstract final class AppColors {
  static const Color ink = Color(0xFF222222);
  static const Color inkMuted = Color(0xFF717171);
  static const Color inkFaint = Color(0xFFB0B0B0);

  /// Primary CTA accent (Airbnb Rausch-inspired). Use sparingly.
  static const Color coral = Color(0xFFFF385C);
  static const Color coralDeep = Color(0xFFE31C5F);
  static const Color coralSoft = Color(0xFFFFE8EC);

  static const Color canvas = Color(0xFFF7F7F7);
  static const Color canvasAlt = Color(0xFFEBEBEB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceRaised = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFDDDDDD);
  static const Color borderStrong = Color(0xFFB0B0B0);

  static const Color success = Color(0xFF008A05);
  static const Color warning = Color(0xFFC13515);
  static const Color danger = Color(0xFFC13515);
  static const Color dangerSoft = Color(0xFFFCE8E6);

  static const Color washerAccent = Color(0xFF222222);
  static const Color ownerAccent = Color(0xFF222222);

  /// Soft wash background — near-white, barely warm.
  static const LinearGradient softCanvas = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFF7F7F7)],
  );

  /// Subtle brand panel (not a loud hero gradient).
  static const LinearGradient brandPanel = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF222222), Color(0xFF3F3F3F)],
  );
}
