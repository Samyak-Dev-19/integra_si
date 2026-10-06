import 'package:flutter/material.dart';

class AppColors {
  // Background Colors
  static const Color bgDark = Color(0xFF090D16);
  static const Color bgSurface = Color(0xFF111726);
  static const Color bgSurfaceLight = Color(0xFF1A233A);
  
  // Glassmorphism
  static const Color glassBg = Color(0x1A2B395E);
  static const Color glassBorder = Color(0x26FFFFFF);
  static const Color glassPanel = Color(0x261E2942);
  
  // Brand Accents
  static const Color accentCyan = Color(0xFF00F2FE);
  static const Color accentBlue = Color(0xFF4FACFE);
  static const Color accentPurple = Color(0xFF7000FF);
  static const Color accentPink = Color(0xFFFF2A85);
  static const Color accentGold = Color(0xFFFFB800);
  static const Color accentEmerald = Color(0xFF10B981);
  
  // Provider Specific Colors
  static const Color groqOrange = Color(0xFFFF6B00);
  static const Color geminiBlue = Color(0xFF4285F4);
  static const Color openAITeal = Color(0xFF10A37F);
  static const Color claudeAmber = Color(0xFFD97706);
  static const Color deepseekBlue = Color(0xFF3B82F6);
  static const Color openRouterPurple = Color(0xFF8B5CF6);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7000FF), Color(0xFF00F2FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient imageGenGradient = LinearGradient(
    colors: [Color(0xFFFF2A85), Color(0xFFFFB800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient groqGradient = LinearGradient(
    colors: [Color(0xFFFF6B00), Color(0xFFFF9E00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient geminiGradient = LinearGradient(
    colors: [Color(0xFF4285F4), Color(0xFF00F2FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x332B395E), Color(0x1A111726)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
