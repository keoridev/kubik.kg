import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 1. New Clean Light Palette
  // Background & Surface
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);

  // Primary Accent: Vibrant Electric Blue (#2563EB)
  static const Color primary = Color(0xFF2563EB);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color electricBlueDark = Color(0xFF1D4ED8);
  static const Color electricBlueLight = Color(0xFFEFF6FF);

  // Benefit Badge & Status "Loaded": Emerald (#10B981)
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF047857);
  static const Color emeraldLight = Color(0xFFD1FAE5);

  // Neutral Darks & Blocks
  static const Color darkBlock = Color(0xFF0F172A);
  static const Color darkBlockLight = Color(0xFF1E293B);
  static const Color darkBlockLighter = Color(0xFF334155);

  // Supporting Accent (Amber/Orange for alert/timer)
  static const Color orange = Color(0xFFF59E0B);
  static const Color orangeDark = Color(0xFFD97706);
  static const Color orangeLight = Color(0xFFFEF3C7);

  // Text Colors (High contrast, modern typography)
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
}
