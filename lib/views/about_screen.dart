import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('About IntegraAI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Logo & Version Header
          Center(
            child: Column(
              children: [
                Hero(
                  tag: 'integra-ai-logo',
                  child: Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentCyan.withValues(alpha: 0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 40),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'IntegraAI',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accentCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'v1.0.0 Production Release',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.accentCyan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Overview Card
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Multi-Model AI Ecosystem',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
                ),
                SizedBox(height: 8),
                Text(
                  'IntegraAI combines state-of-the-art AI engines (Groq, Gemini, OpenAI, Claude, DeepSeek, OpenRouter) into a unified, high-efficiency interface. Designed for rapid context switching, encrypted storage, and token efficiency.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tech Specs Grid
          const Text(
            'KEY ARCHITECTURE',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1.0),
          ),
          const SizedBox(height: 10),

          GlassCard(
            padding: const EdgeInsets.all(16),
            child: const Column(
              children: [
                _TechSpecRow(icon: Icons.code_rounded, label: 'Framework', value: 'Flutter & Dart'),
                Divider(color: AppColors.glassBorder, height: 16),
                _TechSpecRow(icon: Icons.bolt_rounded, label: 'Fastest Model', value: 'Groq Llama 3.1 8B'),
                Divider(color: AppColors.glassBorder, height: 16),
                _TechSpecRow(icon: Icons.security_rounded, label: 'API Key Storage', value: 'Android EncryptedSharedPreferences'),
                Divider(color: AppColors.glassBorder, height: 16),
                _TechSpecRow(icon: Icons.palette_rounded, label: 'UI Style', value: 'Glassmorphism M3'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Credits Footer
          const Center(
            child: Text(
              'Designed & Developed for IntegraAI Ecosystem\n© 2025 All Rights Reserved.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechSpecRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TechSpecRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.accentCyan),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }
}
