// 课程与练习结果的数据模型。

/// 一次练习课程：若干行英文文本，逐行逐字练习。
class Lesson {
  final String title;
  final List<String> lines;

  /// 来源：builtin / ai / wiki / custom
  final String source;

  /// 难度标签，仅展示用。
  final String difficulty;

  Lesson({
    required this.title,
    required this.lines,
    this.source = 'builtin',
    this.difficulty = '入门',
  });

  List<String> get cleanLines =>
      lines.where((l) => l.trim().isNotEmpty).map((l) => l.trimRight()).toList();

  int get totalChars =>
      cleanLines.fold(0, (sum, l) => sum + l.length);
}

/// 一次练习的成绩。
class PracticeResult {
  final String lessonTitle;
  final int totalChars;
  final int errors;
  final double wpm;
  final double accuracy; // 0..1
  final Duration duration;
  final DateTime finishedAt;

  PracticeResult({
    required this.lessonTitle,
    required this.totalChars,
    required this.errors,
    required this.wpm,
    required this.accuracy,
    required this.duration,
    required this.finishedAt,
  });
}
