import 'package:shared_preferences/shared_preferences.dart';

/// AI 提供方。
enum AiProvider { openai, ollama }

extension AiProviderX on AiProvider {
  String get id => this == AiProvider.openai ? 'openai' : 'ollama';
  String get label => this == AiProvider.openai ? '用户 API Key（OpenAI 兼容）' : '本地模型（Ollama）';
}

/// AI 相关配置。
class AiConfig {
  final AiProvider provider;
  final String baseUrl; // OpenAI 兼容接口的 Base URL，或 Ollama 地址
  final String apiKey; // 仅 OpenAI 兼容接口需要
  final String model;

  const AiConfig({
    this.provider = AiProvider.ollama,
    this.baseUrl = '',
    this.apiKey = '',
    this.model = 'qwen2.5-7b',
  });

  AiConfig copyWith({
    AiProvider? provider,
    String? baseUrl,
    String? apiKey,
    String? model,
  }) {
    return AiConfig(
      provider: provider ?? this.provider,
      baseUrl: baseUrl ?? this.baseUrl,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
    );
  }
}

/// 应用设置持久化。
class SettingsStore {
  static const _kProvider = 'ai.provider';
  static const _kBaseUrl = 'ai.baseUrl';
  static const _kApiKey = 'ai.apiKey';
  static const _kModel = 'ai.model';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  AiConfig getConfig() {
    final provider =
        _prefs.getString(_kProvider) == 'openai' ? AiProvider.openai : AiProvider.ollama;
    return AiConfig(
      provider: provider,
      baseUrl: _prefs.getString(_kBaseUrl) ?? '',
      apiKey: _prefs.getString(_kApiKey) ?? '',
      model: _prefs.getString(_kModel) ?? (provider == AiProvider.openai ? 'gpt-4o-mini' : 'qwen2.5-7b'),
    );
  }

  Future<void> saveConfig(AiConfig cfg) async {
    await _prefs.setString(_kProvider, cfg.provider.id);
    await _prefs.setString(_kBaseUrl, cfg.baseUrl);
    await _prefs.setString(_kApiKey, cfg.apiKey);
    await _prefs.setString(_kModel, cfg.model);
  }
}
