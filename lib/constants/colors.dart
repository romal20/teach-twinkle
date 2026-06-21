import 'package:flutter/material.dart';

class SproutColors {
  // ── Legacy (kept for backward compat with night-sky widgets) ──────────────
  static const Color backgroundBase = Color(0xFF0D1B2A);
  static const Color backgroundLight = Color(0xFF1A2E4A);
  static const Color twinkleGlowDim = Color(0xFFFFF4B2);
  static const Color twinkleGlowFull = Color(0xFFFFD700);

  // ── Warm playful palette ──────────────────────────────────────────────────
  static const Color skyTop = Color(0xFF6EC6F5);       // bright sky blue
  static const Color skyBottom = Color(0xFFFFE9A0);    // warm yellow horizon
  static const Color grassGreen = Color(0xFF5DBB63);   // friendly green
  static const Color sunYellow = Color(0xFFFFD54F);    // sun / star yellow
  static const Color coral = Color(0xFFFF7043);        // warm coral / orange
  static const Color mintGreen = Color(0xFF80CBC4);    // cool mint
  static const Color lavender = Color(0xFFCE93D8);     // soft purple
  static const Color warmWhite = Color(0xFFFFF8F0);    // warm off-white

  // ── Stars ─────────────────────────────────────────────────────────────────
  static const Color starFilled = Color(0xFFFFD54F);   // bright gold
  static const Color starEmpty = Color(0xFFE0E0E0);    // light grey outline
  static const Color starGlow = Color(0xFFFFEC02);     // intense yellow glow

  // ── Accent colours ────────────────────────────────────────────────────────
  static const Color accentWarm = Color(0xFFFFD166);   // kept for legacy
  static const Color accentCool = Color(0xFFA8DADC);   // kept for legacy

  // ── Feedback colours ──────────────────────────────────────────────────────
  static const Color successGreen = Color(0xFF66BB6A);
  static const Color correctGlow = Color(0xFF69F0AE);

  // ── Button colours ────────────────────────────────────────────────────────
  static const Color buttonPrimary = Color(0xFFFF7043);
  static const Color buttonSecondary = Color(0xFF42A5F5);
  static const Color buttonText = Colors.white;

  // ── Card / surface ────────────────────────────────────────────────────────
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardShadow = Color(0x33000000);
}
