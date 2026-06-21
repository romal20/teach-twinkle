import 'package:flutter/material.dart' show Color;

/// Represents one object Twinkle can learn about.
class TeachObject {
  final String id;
  final String label;      // display name e.g. "Apple"
  final String emoji;      // large emoji used as the visual
  final String assetPath;  // optional image asset (empty = use emoji only)
  final String voiceAsset; // legacy audio fallback (may be empty)
  final Color cardColor;   // tinted card background

  const TeachObject({
    required this.id,
    required this.label,
    required this.emoji,
    this.assetPath = '',
    this.voiceAsset = '',
    this.cardColor = const Color(0xFFFFF9E6),
  });
}
