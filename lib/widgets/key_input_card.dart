import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/ai_model.dart';
import '../theme/app_colors.dart';
import 'glass_card.dart';

class KeyInputCard extends StatefulWidget {
  final AIModel model;
  final String currentApiKey;
  final Function(String newKey) onSaveKey;
  final VoidCallback onClearKey;

  const KeyInputCard({
    super.key,
    required this.model,
    required this.currentApiKey,
    required this.onSaveKey,
    required this.onClearKey,
  });

  @override
  State<KeyInputCard> createState() => _KeyInputCardState();
}

class _KeyInputCardState extends State<KeyInputCard> {
  late TextEditingController _controller;
  bool _obscureText = true;
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentApiKey);
  }

  @override
  void didUpdateWidget(KeyInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentApiKey != widget.currentApiKey) {
      _controller.text = widget.currentApiKey;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _launchConsoleWebpage() async {
    final uri = Uri.parse(widget.model.consoleUrl);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch ${widget.model.consoleUrl}');
      }
    } catch (e) {
      // Fallback: Copy link if launcher fails
      Clipboard.setData(ClipboardData(text: widget.model.consoleUrl));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copied ${widget.model.provider} website link to clipboard!')),
        );
      }
    }
  }

  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    if (clipboardData != null && clipboardData.text != null && clipboardData.text!.isNotEmpty) {
      final pastedText = clipboardData.text!.trim();
      setState(() {
        _controller.text = pastedText;
      });
      _saveNewKey(pastedText);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clipboard is empty or contains non-text data.')),
        );
      }
    }
  }

  void _saveNewKey(String newKey) {
    widget.onSaveKey(newKey);
    setState(() {
      _isSaved = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.accentEmerald, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${widget.model.name} API Key updated! Old key replaced.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.bgSurfaceLight,
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isSaved = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = _controller.text.isNotEmpty;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      borderColor: hasKey ? widget.model.color.withOpacity(0.5) : AppColors.glassBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.model.color.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: widget.model.color.withValues(alpha: 0.3)),
                ),
                child: Icon(widget.model.icon, color: widget.model.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.model.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (widget.model.isFreeTier) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.accentEmerald.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'FREE TIER',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentEmerald,
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.model.tokenInfo,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (hasKey)
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                  tooltip: 'Remove Key',
                  onPressed: () {
                    _controller.clear();
                    widget.onClearKey();
                    setState(() {});
                  },
                ),
            ],
          ),
          const SizedBox(height: 14),

          // API Key Input Field + One-Tap Paste
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  obscureText: _obscureText,
                  style: const TextStyle(fontSize: 13, fontFamily: 'Monospace'),
                  decoration: InputDecoration(
                    hintText: 'Paste ${widget.model.provider} API key here...',
                    prefixIcon: const Icon(Icons.vpn_key_rounded, size: 18, color: AppColors.textMuted),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () => setState(() => _obscureText = !_obscureText),
                    ),
                  ),
                  onChanged: (val) => setState(() {}),
                  onSubmitted: (val) => _saveNewKey(val),
                ),
              ),
              const SizedBox(width: 8),
              
              // One-Tap Paste Button
              ElevatedButton.icon(
                onPressed: _pasteFromClipboard,
                icon: const Icon(Icons.content_paste_rounded, size: 16),
                label: const Text('Paste'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.model.color.withOpacity(0.2),
                  foregroundColor: widget.model.color,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: widget.model.color.withOpacity(0.4)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Bottom Action Row: Direct Open Platform Web Page + Save Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Open Web Console Button
              InkWell(
                onTap: _launchConsoleWebpage,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.open_in_browser_rounded, size: 16, color: AppColors.accentCyan),
                      const SizedBox(width: 6),
                      Text(
                        'Open ${widget.model.provider} Key Website',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accentCyan,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Save & Replace Button
              TextButton.icon(
                onPressed: () => _saveNewKey(_controller.text),
                icon: Icon(
                  _isSaved ? Icons.check_rounded : Icons.save_rounded,
                  size: 16,
                  color: _isSaved ? AppColors.accentEmerald : AppColors.textPrimary,
                ),
                label: Text(
                  _isSaved ? 'Saved!' : 'Save & Replace',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _isSaved ? AppColors.accentEmerald : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
