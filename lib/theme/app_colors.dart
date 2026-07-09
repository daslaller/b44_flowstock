import 'package:flutter/material.dart';

/// Tailwind / shadcn neutral palette — pixel-matched to index.css + component classes.
abstract final class AppColors {
  // shadcn CSS variables (light mode)
  static const background = Color(0xFFFFFFFF);
  static const foreground = Color(0xFF0A0A0A);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFFF5F5F5);
  static const mutedForeground = Color(0xFF737373);
  static const border = Color(0xFFE5E5E5);
  static const input = Color(0xFFE5E5E5);
  static const primary = Color(0xFF171717);
  static const primaryForeground = Color(0xFFFAFAFA);
  static const destructive = Color(0xFFEF4444);
  static const radius = 8.0;

  // Slate
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);

  // Blue
  static const blue50 = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue200 = Color(0xFFBFDBFE);
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue950 = Color(0xFF172554);

  // Purple
  static const purple500 = Color(0xFFA855F7);
  static const purple600 = Color(0xFF9333EA);
  static const purple700 = Color(0xFF7E22CE);

  // Green / Emerald
  static const green100 = Color(0xFFDCFCE7);
  static const green500 = Color(0xFF22C55E);
  static const green600 = Color(0xFF16A34A);
  static const green700 = Color(0xFF15803D);
  static const green800 = Color(0xFF166534);
  static const emerald100 = Color(0xFFD1FAE5);
  static const emerald600 = Color(0xFF059669);

  // Yellow / Orange / Red / Amber
  static const yellow100 = Color(0xFFFEF9C3);
  static const yellow500 = Color(0xFFEAB308);
  static const yellow700 = Color(0xFFA16207);
  static const yellow800 = Color(0xFF854D0E);
  static const orange100 = Color(0xFFFFEDD5);
  static const orange200 = Color(0xFFFED7AA);
  static const orange400 = Color(0xFFFB923C);
  static const orange500 = Color(0xFFF97316);
  static const orange700 = Color(0xFFC2410C);
  static const red50 = Color(0xFFFEF2F2);
  static const red100 = Color(0xFFFEE2E2);
  static const red400 = Color(0xFFF87171);
  static const red500 = Color(0xFFEF4444);
  static const red600 = Color(0xFFDC2626);
  static const red700 = Color(0xFFB91C1C);
  static const amber50 = Color(0xFFFFFBEB);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber200 = Color(0xFFFDE68A);
  static const amber600 = Color(0xFFD97706);
  static const amber800 = Color(0xFF92400E);

  // Indigo
  static const indigo100 = Color(0xFFE0E7FF);
  static const indigo700 = Color(0xFF4338CA);

  // Sidebar
  static const sidebarBg = slate900;

  // Gradients
  static const quickIntakeGradient = LinearGradient(
    colors: [blue600, purple700],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const pageGradient = LinearGradient(
    colors: [slate50, blue50],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const onboardingGradient = LinearGradient(
    colors: [slate900, blue950, slate900],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
