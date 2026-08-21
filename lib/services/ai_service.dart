import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lesson.dart';
import 'settings_store.dart';

/// 调用 LLM 生成 / 编译英文练习文本。
class AiService {
  final http.Client _client;

  AiService({http.Client? client}) : _client = client ?? http.Client();

  /// 根据主题与难度生成英文练习课程。
  /// [config] 指定提供方；[onStatus] 用于回显进度。
  Future<Lesson> generateLesson({
    required String topic,
    required String difficulty,
    required AiConfig config,
    void Function(String)? onStatus,
  }) async {
    onStatus?.call('正在准备英文文本…');
    final prompt = _buildPrompt(topic, difficulty);
    final content = config.provider == AiProvider.ollama
        ? await _callOllama(config, prompt, onStatus: onStatus)
        : await _callOpenAI(config, prompt, onStatus: onStatus);

    final lines = _parseLines(content);
    if (lines.isEmpty) {
      throw Exception('模型没有返回可用文本，请检查配置后重试。');
    }
    return Lesson(
      title: topic.trim().isEmpty ? 'AI 练习' : topic.trim(),
      lines: lines,
      source: 'ai',
      difficulty: difficulty,
    );
  }

  String _buildPrompt(String topic, String difficulty) {
    final level = switch (difficulty) {
      '入门' => '用很简短、高频的单词和短句',
      '进阶' => '用中等长度的句子',
      _ => '用较丰富的词汇和较长句子',
    };
    final t = topic.trim().isEmpty ? '日常英语' : topic.trim();
    return '''
你是一名英语打字练习材料编辑。请围绕主题「$t」$level，编写 5~8 句纯英文文本，供初学者逐字打字练习。

要求：
- 只输出英文正文，不要任何解释、编号、Markdown 或多余符号。
- 每句单独占一行；句子之间用换行分隔。
- 只使用大小写字母、空格、逗号、句号、问号、撇号等基础字符，避免冷僻符号。
- 控制在 40~70 个词之间，适合分若干行练习。
''';
  }

  Future<String> _callOpenAI(
    AiConfig config,
    String prompt, {
    void Function(String)? onStatus,
  }) async {
    final url = _chatCompletionsUrl(config.baseUrl);

    onStatus?.call('正在请求云端模型 ${config.model}…');
    late http.Response resp;
    try {
      resp = await _client
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${config.apiKey}',
            },
            body: jsonEncode({
              'model': config.model,
              'messages': [
                {'role': 'user', 'content': prompt},
              ],
              'temperature': 0.7,
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 120));
    } on TimeoutException {
      throw Exception('请求云端超时，请检查网络后重试。');
    }

    if (resp.statusCode != 200) {
      final hint = switch (resp.statusCode) {
        401 => '（API Key 无效或缺失，请检查设置里的 Key）',
        404 => '（接口地址或模型名有误，请检查 Base URL 与模型名）',
        429 => '（请求太频繁或额度/余额不足）',
        _ => '',
      };
      throw Exception('云端接口返回 ${resp.statusCode}$hint：${_short(resp.body)}');
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final choices = data['choices'] as List?;
    final content = (choices != null && choices.isNotEmpty) ? choices.first : null;
    final msg = content is Map ? content['message'] : null;
    final text = msg is Map ? msg['content'] : null;
    if (text is! String) {
      throw Exception('云端返回格式无法解析。');
    }
    return text;
  }

  /// 构造 OpenAI 兼容的 /chat/completions 地址，兼容 Base URL 是否带 /v1 或已含完整路径。
  String _chatCompletionsUrl(String baseRaw) {
    var b = baseRaw.trim();
    if (b.isEmpty) b = 'https://api.openai.com/v1';
    while (b.endsWith('/')) {
      b = b.substring(0, b.length - 1);
    }
    if (b.toLowerCase().endsWith('/chat/completions')) return b;
    return '$b/chat/completions';
  }

  Future<String> _callOllama(
    AiConfig config,
    String prompt, {
    void Function(String)? onStatus,
  }) async {
    var base = config.baseUrl.trim();
    if (base.isEmpty) base = 'http://127.0.0.1:11434';
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    final url = '$base/api/chat';

    onStatus?.call('正在请求本地模型 ${config.model}…');
    final resp = await _client
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'model': config.model,
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
            'stream': false,
          }),
        )
        .timeout(const Duration(seconds: 180));

    if (resp.statusCode != 200) {
      throw Exception('本地模型返回 ${resp.statusCode}：${_short(resp.body)}');
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final msg = data['message'];
    final text = msg is Map ? msg['content'] : null;
    if (text is! String) {
      throw Exception('本地模型返回无法解析，请确认 Ollama 已启动。');
    }
    return text;
  }

  /// 把模型输出清洗成若干行英文练习文本。
  List<String> _parseLines(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'^```[a-zA-Z]*\s*$', multiLine: true), '')
        .replaceAll('```', '');
    final parts = cleaned.split(RegExp(r'\r?\n+'));
    final lines = <String>[];
    for (var p in parts) {
      final s = p.trim();
      if (s.isEmpty) continue;
      // 丢弃以编号开头的行（如果模型带了编号）
      final cleanedLine = s.replaceFirst(RegExp(r'^\s*\d+[\.\)、]\s*'), '');
      if (cleanedLine.isNotEmpty &&
          cleanedLine.split(' ').length >= 2 &&
          _isPlainAscii(cleanedLine)) {
        lines.add(cleanedLine);
      }
    }
    return lines;
  }

  String _short(String s) {
    final t = s.trim();
    return t.length > 200 ? t.substring(0, 200) : t;
  }

  /// 仅含可打印 ASCII（含空格）的纯文本，用于过滤模型输出中的非英文内容。
  bool _isPlainAscii(String s) {
    for (final code in s.codeUnits) {
      if (code < 32 || code > 126) return false;
    }
    return true;
  }
}
