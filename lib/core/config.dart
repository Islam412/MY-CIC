import 'package:flutter/material.dart';

import 'enums.dart';
import 'locale_controller.dart';

class AppConfig {
  static const String appName = 'My CIC';
  static const String appVersion = '1.8.0+12';
  static const String appNameEn = 'Canadian Institute Egypt';
  static const String tagline = 'منصة واحدة لكل أفراد المعهد';

  static const bool demoMode = true;

  static const String geminiApiKey = '';
  static const String defaultAiProvider = 'free';

  /// Keyless OpenAI-compatible endpoints used by the built-in free AI mode.
  /// They are tried in order; if all fail Ki falls back to the local replies.
  static const List<Map<String, String>> freeAiEndpoints = [
    {
      'label': 'Wikimedia Qwen',
      'baseUrl': 'https://api.wikimedia.org/service/lw/inference/v1/models/llm-qwen3-14b/openai/v1',
      'model': 'llm-qwen3-14b',
    },
    {
      'label': 'Free AI',
      'baseUrl': 'https://api.apiaifree.com/v1',
      'model': 'free-ai',
    },
    {
      'label': 'FLM',
      'baseUrl': 'https://flm.stonech.at/v1',
      'model': 'auto',
    },
    {
      'label': 'Pollinations',
      'baseUrl': 'https://text.pollinations.ai/openai',
      'chatUrl': 'https://text.pollinations.ai/openai',
      'model': 'openai',
    },
  ];

  static const Map<String, Map<String, String>> aiProviders = {
    'free': {
      'label': 'ذكاء اصطناعي مجاني فوري (بدون مفتاح)',
      'baseUrl': 'https://api.wikimedia.org/service/lw/inference/v1/models/llm-qwen3-14b/openai/v1',
      'model': 'llm-qwen3-14b',
    },
    'local': {
      'label': 'محلي فقط (بدون إنترنت)',
      'baseUrl': '',
      'model': '',
    },
    'gemini': {
      'label': 'Google Gemini',
      'baseUrl': 'https://generativelanguage.googleapis.com/v1beta',
      'model': 'gemini-3.5-flash-lite',
    },
    'groq': {
      'label': 'Groq',
      'baseUrl': 'https://api.groq.com/openai/v1',
      'model': 'llama-3.3-70b-versatile',
    },
    'openrouter': {
      'label': 'OpenRouter',
      'baseUrl': 'https://openrouter.ai/api/v1',
      'model': 'meta-llama/llama-3.3-70b-instruct:free',
    },
    'huggingface': {
      'label': 'Hugging Face',
      'baseUrl': 'https://router.huggingface.co/v1',
      'model': 'meta-llama/Llama-3.3-70B-Instruct',
    },
    'custom': {
      'label': 'مخصص / أي API متوافق',
      'baseUrl': '',
      'model': '',
    },
  };
  static const String geminiModel = 'gemini-3.5-flash-lite';
  static const List<String> geminiModels = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
    'gemini-flash-latest',
    'gemini-2.5-flash-lite',
  ];
  static const String firebaseApiKey = '';
  static const String firebaseProjectId = '';

  static bool get aiOnlineAvailable => geminiApiKey.trim().isNotEmpty;
  static bool get firebaseAvailable =>
      firebaseApiKey.trim().isNotEmpty && firebaseProjectId.trim().isNotEmpty;

  static const Map<AppRole, String> demoPasswords = {
    AppRole.student: '123456',
    AppRole.doctor: '123456',
    AppRole.admin: '123456',
    AppRole.finance: '123456',
    AppRole.technical: '123456',
  };

  static String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  static String time(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static String get currency => appLocale.value.languageCode == 'en' ? 'EGP' : 'ج.م';

  static String money(double value) => '${value.toStringAsFixed(0)} $currency';
}
