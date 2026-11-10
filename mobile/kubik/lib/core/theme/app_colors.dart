import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 1. Light Palette
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);

  // 2. High-End Dark Palette (Luxury Obsidian / Neutral Slate)
  // Replaces harsh pitch-black & mud-blue with smooth, eye-friendly layered surfaces
  static const Color backgroundDark = Color(0xFF0F1115); // Deep Charcoal Obsidian
  static const Color surfaceDark = Color(0xFF181C24);    // Layer 1: Elevated card
  static const Color cardDark = Color(0xFF181C24);
  static const Color surfaceRaisedDark = Color(0xFF222733); // Layer 2: Nested container / input
  static const Color borderDarkTheme = Color(0xFF2B3242);   // Clean hairline border
  static const Color textPrimaryDark = Color(0xFFF3F4F6);   // Soft crisp white
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Cool silver slate
  static const Color textMutedDark = Color(0xFF64748B);

  // Primary Accent: Vibrant Electric Blue in Light, Vibrant Sky/Cyan in Dark
  static const Color primary = Color(0xFF2563EB);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color electricBlueDark = Color(0xFF1D4ED8);
  static const Color electricBlueLight = Color(0xFFEFF6FF);

  // Modern Dark Primary Accent (Crisp Sky / Cyan - avoids harsh blue-on-black clash)
  static const Color primaryDarkAccent = Color(0xFF38BDF8);       // Sky 400
  static const Color primaryDarkAccentText = Color(0xFF7DD3FC);   // Sky 300
  static const Color primaryDarkAccentBg = Color(0x2438BDF8);     // 14% subtle glow

  // Benefit Badge & Driver Primary: Emerald in Light, Mint/Jade in Dark
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color emeraldLight = Color(0xFFD1FAE5);

  // Modern Dark Emerald Accent (Mint / Jade - glowing, ultra-clean)
  static const Color emeraldDarkAccent = Color(0xFF34D399);     // Mint 400
  static const Color emeraldDarkAccentText = Color(0xFF6EE7B7); // Mint 300
  static const Color emeraldDarkAccentBg = Color(0x2434D399);   // 14% subtle glow

  // Neutral Darks & Blocks
  static const Color darkBlock = Color(0xFF0F172A);
  static const Color darkBlockLight = Color(0xFF1E293B);
  static const Color darkBlockLighter = Color(0xFF334155);

  // Supporting Accent (Amber/Orange for alert/timer)
  static const Color orange = Color(0xFFF59E0B);
  static const Color orangeDark = Color(0xFFD97706);
  static const Color orangeLight = Color(0xFFFEF3C7);
  static const Color amberDarkAccent = Color(0xFFFBBF24);
  static const Color amberDarkAccentBg = Color(0x26F59E0B);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textTertiary = Color(0xFFCBD5E1);
  static const Color textOnDark = Colors.white;
  static const Color textOnDarkMuted = Color(0xFF94A3B8);

  // Border & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color borderDark = Color(0xFFCBD5E1);

  // Slot States in Truck Bay
  static const Color slotAvailable = Color(0xFFF8FAFC);
  static const Color slotOccupied = Color(0xFFE2E8F0);
  static const Color slotSelected = Color(0xFF2563EB);

  // Payment brand colors
  static const Color mbankBlue = Color(0xFF2563EB);
  static const Color elqrRed = Color(0xFFDC2626);

  // -------------------------------------------------------------
  // DYNAMIC THEME-AWARE HELPERS (Zero vibration, perfect contrast)
  // -------------------------------------------------------------

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? backgroundDark : background;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? surfaceDark : surface;

  static Color surfaceRaisedOf(BuildContext context) =>
      isDark(context) ? surfaceRaisedDark : background;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? borderDarkTheme : border;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? textPrimaryDark : textPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondaryDark : textSecondary;

  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? textMutedDark : textMuted;

  // Primary Accent (Light: Electric Blue, Dark: Crisp Sky Cyan)
  static Color primaryOf(BuildContext context) =>
      isDark(context) ? primaryDarkAccent : electricBlue;

  static Color primaryDarkOf(BuildContext context) =>
      isDark(context) ? primaryDarkAccentText : electricBlueDark;

  static Color primaryLightOf(BuildContext context) =>
      isDark(context) ? primaryDarkAccentBg : electricBlueLight;

  // Emerald / Driver Accent (Light: Emerald, Dark: Mint Jade)
  static Color emeraldOf(BuildContext context) =>
      isDark(context) ? emeraldDarkAccent : emerald;

  static Color emeraldDarkOf(BuildContext context) =>
      isDark(context) ? emeraldDarkAccentText : emeraldDark;

  static Color emeraldLightOf(BuildContext context) =>
      isDark(context) ? emeraldDarkAccentBg : emeraldLight;

  // Amber Accent
  static Color amberOf(BuildContext context) =>
      isDark(context) ? amberDarkAccent : orangeDark;

  static Color amberLightOf(BuildContext context) =>
      isDark(context) ? amberDarkAccentBg : orangeLight;
}
