import 'package:shared_preferences/shared_preferences.dart';

/// AI 提供方。
enum AiProvider { ollama, deepseek, openai }

extension AiProviderX on AiProvider {
  String get id => switch (this) {
        AiProvider.ollama => 'ollama',
        AiProvider.deepseek => 'deepseek',
        AiProvider.openai => 'openai',
      };
  String get label => switch (this) {
        AiProvider.ollama => '本地模型（Ollama）',
        AiProvider.deepseek => 'DeepSeek API',
        AiProvider.openai => '用户 API Key（OpenAI 兼容）',
      };
}

/// 预设的 Base URL 与模型名。
extension AiProviderPreset on AiProvider {
  String get defaultBaseUrl => switch (this) {
        AiProvider.ollama => 'http://127.0.0.1:11434',
        AiProvider.deepseek => 'https://api.deepseek.com/v1',
        AiProvider.openai => 'https://api.openai.com/v1',
      };
  String get defaultModel => switch (this) {
        AiProvider.ollama => 'qwen2.5-7b',
        AiProvider.deepseek => 'deepseek-chat',
        AiProvider.openai => 'gpt-4o-mini',
      };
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
    final provider = switch (_prefs.getString(_kProvider)) {
      'openai' => AiProvider.openai,
      'deepseek' => AiProvider.deepseek,
      _ => AiProvider.ollama,
    };
    return AiConfig(
      provider: provider,
      baseUrl: _prefs.getString(_kBaseUrl) ?? '',
      apiKey: _prefs.getString(_kApiKey) ?? '',
      model: _prefs.getString(_kModel) ?? provider.defaultModel,
    );
  }

  Future<void> saveConfig(AiConfig cfg) async {
    await _prefs.setString(_kProvider, cfg.provider.id);
    await _prefs.setString(_kBaseUrl, cfg.baseUrl);
    await _prefs.setString(_kApiKey, cfg.apiKey);
    await _prefs.setString(_kModel, cfg.model);
  }
}
