import 'package:flutter/foundation.dart';
import '../models/lesson.dart';

/// 单个字符的判定状态。
enum CharState { pending, correct, wrong }

/// 一行的逐字状态。
class LineState {
  final String text;
  final List<CharState> states;
  LineState(this.text) : states = List.filled(text.length, CharState.pending);
}

/// 一次按键产生的事件。
enum TypingEvent {
  correct, // 打对了，前进
  wrong, // 打错了，不前进，需重打正确
  lineComplete, // 本行完成，前进到下一行
  lessonComplete, // 全部完成
}

/// 打字练习状态机：给定若干行文本，逐字比对用户按键。
class TypingEngine extends ChangeNotifier {
  final List<String> _lines;
  late final List<LineState> _lineStates;
  int _lineIndex = 0;
  int _charIndex = 0;

  int _totalKeystrokes = 0;
  int _correctKeystrokes = 0;
  int _errorKeystrokes = 0;
  final DateTime _started = DateTime.now();
  bool _finished = false;

  TypingEngine(List<String> lines)
      : assert(lines.isNotEmpty, '课程至少需要一行文本'),
        _lines = lines
            .where((l) => l.trim().isNotEmpty)
            .map((l) => l.trimRight().replaceAll('_', '.'))
            .toList() {
    _lineStates = _lines.map((l) => LineState(l)).toList();
  }

  List<String> get lines => _lines;
  List<LineState> get lineStates => _lineStates;
  int get lineIndex => _lineIndex;
  int get charIndex => _charIndex;
  bool get finished => _finished;

  String get currentLine => _lines[_lineIndex];

  String? get currentTarget {
    if (_charIndex >= currentLine.length) return null;
    return currentLine[_charIndex];
  }

  int get correctKeystrokes => _correctKeystrokes;
  int get errorKeystrokes => _errorKeystrokes;
  int get totalKeystrokes => _totalKeystrokes;

  double get elapsedSeconds => DateTime.now().difference(_started).inMilliseconds / 1000.0;

  /// 每分钟字数：以 5 个字符为一“词”。
  double get wpm {
    final minutes = elapsedSeconds / 60.0;
    if (minutes <= 0) return 0;
    return (_correctKeystrokes / 5.0) / minutes;
  }

  /// 正确率 0..1。
  double get accuracy {
    final total = _correctKeystrokes + _errorKeystrokes;
    if (total == 0) return 1.0;
    return _correctKeystrokes / total;
  }

  int get totalTargetChars => _lines.fold(0, (s, l) => s + l.length);

  /// 处理一次输入字符，返回发生的事件。已结束或空输入返回 null。
  TypingEvent? handleChar(String ch) {
    if (_finished || ch.isEmpty) return null;
    _totalKeystrokes++;
    final target = currentTarget;
    if (target == null) return _advance();

    if (ch == target) {
      _correctKeystrokes++;
      _lineStates[_lineIndex].states[_charIndex] = CharState.correct;
      _charIndex++;
      if (_charIndex >= _lines[_lineIndex].length) {
        return _advance();
      }
      notifyListeners();
      return TypingEvent.correct;
    } else {
      _errorKeystrokes++;
      final st = _lineStates[_lineIndex].states[_charIndex];
      if (st != CharState.correct) {
        _lineStates[_lineIndex].states[_charIndex] = CharState.wrong;
      }
      notifyListeners();
      return TypingEvent.wrong;
    }
  }

  TypingEvent _advance() {
    _lineIndex++;
    _charIndex = 0;
    if (_lineIndex >= _lines.length) {
      _finished = true;
      notifyListeners();
      return TypingEvent.lessonComplete;
    }
    notifyListeners();
    return TypingEvent.lineComplete;
  }

  PracticeResult buildResult(String lessonTitle) {
    final minutes = elapsedSeconds / 60.0;
    final w = minutes > 0 ? (_correctKeystrokes / 5.0) / minutes : 0.0;
    return PracticeResult(
      lessonTitle: lessonTitle,
      totalChars: totalTargetChars,
      errors: _errorKeystrokes,
      wpm: w,
      accuracy: accuracy,
      duration: DateTime.now().difference(_started),
      finishedAt: DateTime.now(),
    );
  }
}
