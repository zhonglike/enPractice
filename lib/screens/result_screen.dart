import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../theme.dart';

/// 练习完成后的成绩展示。
class ResultScreen extends StatelessWidget {
  final PracticeResult result;
  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final acc = (result.accuracy * 100).toStringAsFixed(1);
    final minutes = result.duration.inSeconds / 60.0;
    final minStr = minutes >= 1
        ? '${result.duration.inMinutes} 分 ${result.duration.inSeconds % 60} 秒'
        : '${result.duration.inSeconds} 秒';

    return Scaffold(
      appBar: AppBar(
        title: const Text('练习完成'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            const Icon(Icons.emoji_events, color: AppColors.primary, size: 64),
            const SizedBox(height: 10),
            Center(
              child: Text(
                result.lessonTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                _metric('速度', '${result.wpm.round()}\nWPM'),
                _metric('正确率', '$acc\n%'),
                _metric('错误', '${result.errors}\n次'),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row('总字符', '${result.totalChars}'),
                    _row('用时', minStr),
                    _row('完成时间', _fmtTime(result.finishedAt)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('返回首页'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value) {
    final lines = value.split('\n');
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Text(
              lines[0],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
            ),
            if (lines.length > 1) Text(lines[1], style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(color: AppColors.inkSoft)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink)),
        ],
      ),
    );
  }

  String _fmtTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
  }
}
