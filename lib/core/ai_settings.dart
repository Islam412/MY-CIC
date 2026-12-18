import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../services/local_store.dart';

String _preset(String provider, String field) => AppConfig.aiProviders[provider]?[field] ?? '';

final aiProviderProvider = StateProvider<String>((ref) => LocalStore.read('ai.provider') ?? AppConfig.defaultAiProvider);
final aiKeyProvider = StateProvider<String>((ref) => LocalStore.read('ai.key') ?? LocalStore.read('ai.gemini_key') ?? '');
final aiBaseUrlProvider = StateProvider<String>((ref) {
  final provider = ref.read(aiProviderProvider);
  final stored = LocalStore.read('ai.base_url');
  if (stored != null && stored.isNotEmpty) return stored;
  return _preset(provider, 'baseUrl');
});
final aiModelProvider = StateProvider<String>((ref) {
  final provider = ref.read(aiProviderProvider);
  final stored = LocalStore.read('ai.model');
  if (stored != null && stored.isNotEmpty) return stored;
  final preset = _preset(provider, 'model');
  return preset.isEmpty ? AppConfig.geminiModel : preset;
});

final geminiKeyProvider = aiKeyProvider;
final geminiModelProvider = aiModelProvider;

void setAiProvider(WidgetRef ref, String value) {
  final provider = AppConfig.aiProviders.containsKey(value) ? value : AppConfig.defaultAiProvider;
  ref.read(aiProviderProvider.notifier).state = provider;
  LocalStore.write('ai.provider', provider);
  setAiBaseUrl(ref, _preset(provider, 'baseUrl'));
  setAiModel(ref, _preset(provider, 'model').isEmpty ? AppConfig.geminiModel : _preset(provider, 'model'));
}

void setAiKey(WidgetRef ref, String value) {
  final key = value.trim();
  ref.read(aiKeyProvider.notifier).state = key;
  LocalStore.write('ai.key', key);
}

void setAiBaseUrl(WidgetRef ref, String value) {
  final baseUrl = value.trim();
  ref.read(aiBaseUrlProvider.notifier).state = baseUrl;
  LocalStore.write('ai.base_url', baseUrl);
}

void setAiModel(WidgetRef ref, String value) {
  final model = value.trim();
  ref.read(aiModelProvider.notifier).state = model;
  LocalStore.write('ai.model', model);
}

void setGeminiKey(WidgetRef ref, String value) => setAiKey(ref, value);
void setGeminiModel(WidgetRef ref, String value) => setAiModel(ref, value);
