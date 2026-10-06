import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/chat_session.dart';

class StorageService {
  static StorageService? _instance;
  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  StorageService._();

  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._();
      _prefs = await SharedPreferences.getInstance();
      await _instance!._migrateKeysToSecureStorage();
    }
    return _instance!;
  }

  /// One-time migration to move any plain text API keys from SharedPreferences to FlutterSecureStorage
  Future<void> _migrateKeysToSecureStorage() async {
    final providerKeys = [
      'groq_api_key',
      'gemini_api_key',
      'openai_api_key',
      'claude_api_key',
      'openrouter_api_key',
      'deepseek_api_key',
    ];
    for (final key in providerKeys) {
      final oldVal = _prefs?.getString(key);
      if (oldVal != null && oldVal.isNotEmpty) {
        await _secureStorage.write(key: key, value: oldVal.trim());
        await _prefs?.remove(key);
      }
    }
  }

  // --- API KEY STORAGE & OVERWRITE LOGIC ---

  /// Saves or replaces the API key for a specific provider securely.
  Future<bool> saveApiKey(String storageKey, String newApiKey) async {
    final keyToSave = newApiKey.trim();
    if (keyToSave.isEmpty) {
      await _secureStorage.delete(key: storageKey);
      return true;
    }
    await _secureStorage.write(key: storageKey, value: keyToSave);
    return true;
  }

  /// Retrieves stored API key for a model key securely
  Future<String> getApiKey(String storageKey) async {
    return await _secureStorage.read(key: storageKey) ?? '';
  }

  /// Clears key for specific provider securely
  Future<bool> clearApiKey(String storageKey) async {
    await _secureStorage.delete(key: storageKey);
    return true;
  }

  // --- ACTIVE MODEL SELECTION ---

  Future<void> saveActiveModelId(String modelId) async {
    await _prefs?.setString('active_model_id', modelId);
  }

  String getActiveModelId() {
    return _prefs?.getString('active_model_id') ?? 'groq';
  }

  // --- ENABLED AI MODELS FOR MULTI-BROADCAST ---

  Future<void> saveEnabledModelIds(List<String> modelIds) async {
    await _prefs?.setStringList('enabled_model_ids', modelIds);
  }

  List<String> getEnabledModelIds() {
    return _prefs?.getStringList('enabled_model_ids') ?? ['groq', 'gemini', 'openai', 'claude'];
  }

  // --- CHAT SESSIONS & HISTORY ---

  Future<void> saveSessions(List<ChatSession> sessions) async {
    final jsonList = sessions.map((s) => jsonEncode(s.toJson())).toList();
    await _prefs?.setStringList('chat_sessions', jsonList);
  }

  List<ChatSession> getSessions() {
    final jsonList = _prefs?.getStringList('chat_sessions');
    if (jsonList == null || jsonList.isEmpty) {
      return [];
    }
    try {
      return jsonList
          .map((s) => ChatSession.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> clearAllHistory() async {
    await _prefs?.remove('chat_sessions');
  }

  // --- USER PROFILE ---

  Future<void> saveUserProfile(String name, String email) async {
    await _prefs?.setString('user_name', name);
    await _prefs?.setString('user_email', email);
  }

  Map<String, String> getUserProfile() {
    return {
      'name': _prefs?.getString('user_name') ?? 'Samya Pro',
      'email': _prefs?.getString('user_email') ?? 'samya.ai@integra.io',
    };
  }

  // --- APP LOCK SETTINGS ---

  Future<void> setAppLockEnabled(bool enabled) async {
    await _prefs?.setBool('app_lock_enabled', enabled);
  }

  bool isAppLockEnabled() {
    return _prefs?.getBool('app_lock_enabled') ?? false;
  }
}
