import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lesson.dart';

/// 通过 Wikipedia 开放接口按主题抓取真实英文文本，编译为练习课程。
/// 免费、无需 API Key，仅需联网。
class WikiService {
  static const _api = 'https://en.wikipedia.org/w/api.php';
  final http.Client _client;

  WikiService({http.Client? client}) : _client = client ?? http.Client();

  /// 按主题查找英文文章并抽取若干句子作为练习文本。
  /// [sentenceTarget] 希望抽取的句子数量。
  Future<Lesson> lookupLesson({
    required String topic,
    int sentenceTarget = 6,
    void Function(String)? onStatus,
  }) async {
    final t = topic.trim();
    if (t.isEmpty) {
      throw Exception('请先输入一个主题。');
    }
    onStatus?.call('正在网络查找「$t」…');

    final summary = await _fetchSummary(t);
    if (summary.isEmpty) {
      throw Exception('没有找到关于「$t」的英文文章，换个主题试试。');
    }

    final sentences = _extractSentences(summary, sentenceTarget);
    if (sentences.isEmpty) {
      throw Exception('找到的文章没有可用英文句子。');
    }

    return Lesson(
      title: '网络查找 · $t',
      lines: sentences,
      source: 'wiki',
      difficulty: '进阶',
    );
  }

  Future<String> _fetchSummary(String topic) async {
    final uri = Uri.parse(_api).replace(queryParameters: {
      'action': 'query',
      'prop': 'extracts',
      'explaintext': '1',
      'redirects': '1',
      'exintro': '1',
      'format': 'json',
      'utf8': '1',
      'titles': topic,
    });
    final resp = await _client
        .get(uri, headers: {'User-Agent': 'enPractice/1.0 (typing practice)'})
        .timeout(const Duration(seconds: 30));
    if (resp.statusCode != 200) {
      throw Exception('网络查找失败（${resp.statusCode}）。');
    }
    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final pages = (data['query'] as Map?)?['pages'] as Map?;
    if (pages == null) return '';
    if (pages.isEmpty) return '';
    final page = pages.values.cast<Map>().first;
    final extract = page['extract'];
    return extract is String ? extract : '';
  }

  /// 从正文中抽取英文句子。
  List<String> _extractSentences(String text, int target) {
    // 移除引用标记 [1]、[[链接]] 等。
    final clean = text
        .replaceAll(RegExp(r'\[\d+\]'), '')
        .replaceAll(RegExp(r'\[\[(?:[^|\]]*\|)?([^\]]*)\]\]'), r'$1')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll(RegExp(r'\s+'), ' ');

    final parts = clean.split(RegExp(r'(?<=[.!?])\s+'));
    final sentences = <String>[];
    final buffer = StringBuffer();
    for (final p in parts) {
      final s = p.trim();
      if (s.isEmpty) continue;
      if (!_isPlainAscii(s) || s.split(' ').length < 4) {
        continue;
      }
      buffer.write(' ');
      buffer.write(s);
      if (sentences.length + 1 < target && buffer.length < 200) {
        continue; // 攒成稍长的行，更适合分行走字
      }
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
