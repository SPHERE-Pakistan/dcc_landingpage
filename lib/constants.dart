import 'package:flutter/material.dart';

class AppColors {
  // ── Primary Brand — Deep Navy + Teal Accent ─────────────────────────────
  static const Color primary       = Color(0xFF02374A); // Deep teal navy
  static const Color primaryLight  = Color(0xFF04526E); // lighter teal
  static const Color primaryDark   = Color(0xFF011F2B); // very dark
  static const Color accent        = Color(0xFF0A8FBF); // bright teal-blue
  static const Color accentLight   = Color(0xFF00C9E0); // electric cyan
  static const Color accentGold    = Color(0xFFF59E0B); // amber highlight
  static const Color success       = Color(0xFF10B981); // emerald
  static const Color error         = Color(0xFFEF4444);

  // ── Neutrals ────────────────────────────────────────────────────────────
  static const Color dark          = Color(0xFF0A1628);
  static const Color darkGray      = Color(0xFF1E293B);
  static const Color mediumGray    = Color(0xFF64748B);
  static const Color lightGray     = Color(0xFFF1F5F9);
  static const Color white         = Color(0xFFFFFFFF);
  static const Color cardBg        = Color(0xFFF8FAFC);
  static const Color borderColor   = Color(0xFFE2E8F0);

  // ── Gradients ────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF02374A), Color(0xFF035A74), Color(0xFF0A8FBF)],
  );
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF011F2B), Color(0xFF02374A), Color(0xFF04526E)],
  );
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF0A8FBF), Color(0xFF00C9E0)],
  );
}

class AppSizes {
  static const double maxWidth         = 1200.0;
  static const double sectionPaddingV  = 90.0;
  static const double sectionPaddingH  = 24.0;
}
