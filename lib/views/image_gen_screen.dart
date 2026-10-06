import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';

class ImageGenScreen extends StatefulWidget {
  const ImageGenScreen({super.key});

  @override
  State<ImageGenScreen> createState() => _ImageGenScreenState();
}

class _ImageGenScreenState extends State<ImageGenScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _isGenerating = false;
  String? _generatedImageUrl;
  String _selectedRatio = '1:1';
  String _selectedStyle = 'Cyberpunk';

  final List<String> _ratios = ['1:1', '16:9', '9:16'];
  final List<String> _styles = ['Cyberpunk', 'Cinematic', 'Realistic', 'Anime', 'Synthwave', '3D Render'];
  final List<String> _examplePrompts = [
    'Futuristic glowing cyberpunk city skyline with floating neon cars',
    'A cute 3D hologram robot assistant sitting on a glass desk',
    'Hyper-realistic futuristic space station overlooking Earth',
    'Abstract neon geometric AI neural network lines in deep space',
  ];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _generateImage() {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an image description!')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _generatedImageUrl = null;
    });

    // Simulate AI Image Generation call
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          // High quality placeholder image based on query
          _generatedImageUrl = 'https://picsum.photos/800/800?seed=${Uri.encodeComponent(prompt)}';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('AI Image Generator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Hero Banner Card
          Hero(
            tag: 'image-gen-card',
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.imageGenGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentPink.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.palette_rounded, color: Colors.white, size: 32),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Text to Image Studio',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Transform ideas into stunning digital artwork',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Prompt Input Field
          const Text('PROMPT DESCRIPTION', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 1.0)),
          const SizedBox(height: 8),

          GlassCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _promptController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'Describe what you want to create in vivid detail...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    fillColor: Colors.transparent,
                  ),
                ),
                const Divider(color: AppColors.glassBorder),
                
                // Quick Example Chips
                const Text('QUICK PROMPTS:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _examplePrompts.map((p) {
                    return InkWell(
                      onTap: () => setState(() => _promptController.text = p),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.bgSurfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Text(
                          p,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Aspect Ratio & Style Selectors
          Row(
            children: [
              // Ratio Selector
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ASPECT RATIO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                    const SizedBox(height: 6),
                    Row(
                      children: _ratios.map((r) {
                        final isSel = r == _selectedRatio;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedRatio = r),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? AppColors.accentPink.withValues(alpha: 0.2) : AppColors.glassBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isSel ? AppColors.accentPink : AppColors.glassBorder),
                              ),
                              child: Center(
                                child: Text(
                                  r,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                    color: isSel ? AppColors.accentPink : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Style Chips
          const Text('ART STYLE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _styles.map((s) {
                final isSel = s == _selectedStyle;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(s),
                    selected: isSel,
                    onSelected: (selected) => setState(() => _selectedStyle = s),
                    backgroundColor: AppColors.glassBg,
                    selectedColor: AppColors.accentGold.withValues(alpha: 0.25),
                    checkmarkColor: AppColors.accentGold,
                    labelStyle: TextStyle(
                      color: isSel ? AppColors.accentGold : AppColors.textSecondary,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: isSel ? AppColors.accentGold : AppColors.glassBorder),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // Generate Action Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generateImage,
              icon: _isGenerating
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_awesome_rounded, color: Colors.white),
              label: Text(
                _isGenerating ? 'Generating Concept...' : 'Generate AI Image',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ).copyWith(
                backgroundColor: WidgetStateProperty.resolveWith((states) => null),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Image Preview Container
          if (_isGenerating)
            GlassCard(
              padding: const EdgeInsets.all(40),
              child: const Column(
                children: [
                  CircularProgressIndicator(color: AppColors.accentPink),
                  SizedBox(height: 16),
                  Text('Synthesizing pixels using AI model...', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),

          if (_generatedImageUrl != null && !_isGenerating)
            GlassCard(
              padding: const EdgeInsets.all(12),
              borderColor: AppColors.accentPink.withOpacity(0.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      _generatedImageUrl!,
                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          height: 300,
                          child: Center(child: CircularProgressIndicator(color: AppColors.accentPink)),
                        );
                      },
                      errorBuilder: (ctx, err, stack) => Container(
                        height: 200,
                        color: AppColors.bgSurfaceLight,
                        child: const Center(child: Icon(Icons.broken_image_rounded, color: Colors.white38, size: 48)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Style: $_selectedStyle • $_selectedRatio',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded, color: AppColors.textPrimary, size: 20),
                        tooltip: 'Copy Prompt',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _promptController.text));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prompt copied to clipboard!')));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
