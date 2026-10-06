import 'package:flutter/material.dart';
import '../models/ai_model.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/key_input_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  StorageService? _storage;
  bool _isLoading = true;
  bool _appLockEnabled = false;
  final Map<String, String> _apiKeys = {};

  @override
  void initState() {
    super.initState();
    _loadKeys();
  }

  Future<void> _loadKeys() async {
    _storage = await StorageService.getInstance();
    _appLockEnabled = _storage!.isAppLockEnabled();
    for (var model in AIModel.availableModels) {
      _apiKeys[model.apiKeyStorageKey] = await _storage!.getApiKey(model.apiKeyStorageKey);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveKey(String storageKey, String newKey) async {
    if (_storage != null) {
      await _storage!.saveApiKey(storageKey, newKey);
      setState(() {
        _apiKeys[storageKey] = newKey;
      });
    }
  }

  Future<void> _clearKey(String storageKey) async {
    if (_storage != null) {
      await _storage!.clearApiKey(storageKey);
      setState(() {
        _apiKeys[storageKey] = '';
      });
    }
  }

  Future<void> _toggleAppLock(bool value) async {
    if (_storage != null) {
      await _storage!.setAppLockEnabled(value);
      setState(() {
        _appLockEnabled = value;
      });
    }
  }

  Future<void> _clearChatHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Chat History?'),
        content: const Text('This will delete all saved chat sessions locally.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete All', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && _storage != null) {
      await _storage!.clearAllHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All chat history cleared!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text(
          'API Settings',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentCyan))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Info Banner
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 20),
                  borderColor: AppColors.accentCyan.withValues(alpha: 0.4),
                  backgroundColor: AppColors.accentCyan.withValues(alpha: 0.08),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_rounded, color: AppColors.accentCyan, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Safe Encrypted API Storage',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Keys are stored using Android EncryptedSharedPreferences. Updating replaces old keys securely.',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Text(
                  'MODEL API KEYS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                // List of API Key Fields
                ...AIModel.availableModels.map(
                  (model) => KeyInputCard(
                    model: model,
                    currentApiKey: _apiKeys[model.apiKeyStorageKey] ?? '',
                    onSaveKey: (newKey) => _saveKey(model.apiKeyStorageKey, newKey),
                    onClearKey: () => _clearKey(model.apiKeyStorageKey),
                  ),
                ),

                const SizedBox(height: 12),

                // Security & Lock
                const Text(
                  'SECURITY & LOCK',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentCyan.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.fingerprint_rounded, color: AppColors.accentCyan, size: 20),
                    ),
                    title: const Text('Biometric App Lock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Require fingerprint/PIN to unlock app.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    value: _appLockEnabled,
                    activeThumbColor: AppColors.accentCyan,
                    onChanged: _toggleAppLock,
                  ),
                ),

                const SizedBox(height: 16),

                // Storage & Reset Card
                const Text(
                  'DATA & PRIVACY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 12),

                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 20),
                        ),
                        title: const Text('Clear Local Chat History', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        subtitle: const Text('Removes all session logs permanently.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        onTap: _clearChatHistory,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}
