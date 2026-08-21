import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lesson.dart';

/// 全网搜索（必应 Bing，国内可访问）：按主题搜索网页，从结果摘要中编译英文练习文本。
/// 免费、无需 API Key，替代国内访问不了的维基百科。
class BingService {
  static const _search = 'https://cn.bing.com/search';
  final http.Client _client;

  BingService({http.Client? client}) : _client = client ?? http.Client();

  /// 全网搜索主题并编译英文练习课程。
  Future<Lesson> lookupLesson({
    required String topic,
    int sentenceTarget = 6,
    void Function(String)? onStatus,
  }) async {
    final t = topic.trim();
    if (t.isEmpty) {
      throw Exception('请先输入一个主题。');
    }
    onStatus?.call('正在全网搜索「$t」…');
    final texts = await _fetchResultTexts(t);
    if (texts.isEmpty) {
      throw Exception('没有搜到关于「$t」的内容，换个关键词试试。');
    }

    final sentences = _extractSentences(texts.join(' '), sentenceTarget);
    if (sentences.isEmpty) {
      throw Exception('搜索到内容，但未能提取出足够的英文句子。');
    }

    return Lesson(
      title: '全网搜索 · $t',
      lines: sentences,
      source: 'bing',
      difficulty: '进阶',
    );
  }

  /// 抓取必应搜索结果（RSS 格式），返回每条结果的标题与摘要纯文本。
  Future<List<String>> _fetchResultTexts(String topic) async {
    final uri = Uri.parse(_search).replace(queryParameters: {
      'format': 'rss',
      'count': '20',
      'mkt': 'en-US',
      'setlang': 'en',
      'q': topic,
    });
    final resp = await _client
        .get(uri, headers: {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
        .timeout(const Duration(seconds: 30));
    if (resp.statusCode != 200) {
      throw Exception('搜索失败（${resp.statusCode}），请检查网络后重试。');
    }
    final body = utf8.decode(resp.bodyBytes);
    final items = <String>[];
    // 提取 <title> 与 <description>（Bing RSS 中即搜索结果标题与摘要）
    for (final tag in ['title', 'description']) {
      final re = RegExp('<$tag>(.*?)</$tag>', dotAll: true);
      for (final m in re.allMatches(body)) {
        final clean = _clean(m.group(1) ?? '');
        if (clean.isNotEmpty) items.add(clean);
      }
    }
    return items;
  }

  /// 清理 HTML 实体与标签，返回纯文本。
  String _clean(String raw) {
    var s = raw.replaceAll('<![CDATA[', '').replaceAll(']]>', '');
    s = s.replaceAll(RegExp(r'<[^>]+>'), ' ');
    s = s
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'&#\d+;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return s;
  }

  /// 从文本中抽取英文句子（攒成稍长的行，更适合分行走字）。
  List<String> _extractSentences(String text, int target) {
    final parts = text.split(RegExp(r'(?<=[.!?])\s+'));
    final sentences = <String>[];
    final buffer = StringBuffer();
    for (final p in parts) {
      final s = p.trim();
      if (s.isEmpty) continue;
      if (!_isPlainAscii(s) || s.split(' ').length < 3) continue;
      buffer.write(' ');
      buffer.write(s);
      if (sentences.length + 1 < target && buffer.length < 180) continue;
      final line = buffer.toString().trim();
      if (line.isNotEmpty) sentences.add(line);
      buffer.clear();
      if (sentences.length >= target) break;
    }
    final last = buffer.toString().trim();
    if (last.isNotEmpty) sentences.add(last);
    return sentences.take(target).toList();
  }

  /// 仅含可打印 ASCII（含空格）。
  bool _isPlainAscii(String s) {
    for (final code in s.codeUnits) {
      if (code < 32 || code > 126) return false;
    }
    return true;
  }
}
