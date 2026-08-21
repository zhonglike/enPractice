import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/lesson.dart';
import '../theme.dart';
import '../typing/typing_engine.dart';
import 'result_screen.dart';

/// 练习主界面：逐行逐字打字 + 实时成绩。
class PracticeScreen extends StatefulWidget {
  final Lesson lesson;
  const PracticeScreen({super.key, required this.lesson});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late TypingEngine _engine;
  final FocusNode _focus = FocusNode();
  late final TextEditingController _mobileCtrl;
  String _mobilePrev = '';
  bool _finished = false;

  /// 记录当前按下的物理键，用于忽略系统自动重复。
  final Set<PhysicalKeyboardKey> _downKeys = {};

  bool get _isDesktop =>
      !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

  @override
  void initState() {
    super.initState();
    _engine = TypingEngine(widget.lesson.cleanLines);
    _mobileCtrl = TextEditingController();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _engine.dispose();
    _focus.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (_finished) return KeyEventResult.ignored;
    if (event is KeyUpEvent) {
      _downKeys.remove(event.physicalKey);
      return KeyEventResult.ignored;
    }
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (_downKeys.contains(event.physicalKey)) {
      return KeyEventResult.ignored; // 自动重复
    }
    _downKeys.add(event.physicalKey);
    final ch = event.character;
    if (ch == null || ch.isEmpty) {
      // 回车跳行
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        setState(() => _skipLine());
      }
      return KeyEventResult.handled;
    }
    final typed = ch.characters.first;
    _handleTyped(typed);
    return KeyEventResult.handled;
  }

  void _handleTyped(String typed) {
    if (typed.isEmpty) return;
    // 过滤不可见控制字符
    final code = typed.codeUnitAt(0);
    if (code < 32) return;
    final ev = _engine.handleChar(typed);
    if (ev == TypingEvent.lessonComplete) {
      _finish();
    }
    setState(() {});
  }

  void _skipLine() {
    if (_engine.finished) return;
    // 跳到下一行
    while (!_engine.finished &&
        _engine.charIndex < _engine.currentLine.length) {
      final ev = _engine.handleChar(_engine.currentTarget ?? ' ');
      if (ev == TypingEvent.lessonComplete) break;
    }
    if (_engine.finished) _finish();
    setState(() {});
  }

  void _reset() {
    setState(() {
      _engine = TypingEngine(widget.lesson.cleanLines);
      _mobileCtrl.clear();
      _mobilePrev = '';
      _finished = false;
      _focus.requestFocus();
    });
  }

  void _finish() {
    _finished = true;
    final result = _engine.buildResult(widget.lesson.title);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doneLines = _engine.lineIndex;
    final totalLines = _engine.lines.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: '重新开始',
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
          ),
          IconButton(
            tooltip: '跳过本行',
            icon: const Icon(Icons.fast_forward),
            onPressed: _finished ? null : _skipLine,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _statsBar(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: LinearProgressIndicator(
                value: totalLines == 0 ? 0 : doneLines / totalLines,
                backgroundColor: AppColors.divider,
                minHeight: 5,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _focus.requestFocus(),
                child: _isDesktop
                    ? Focus(
                        focusNode: _focus,
                        autofocus: true,
                        onKeyEvent: _onKey,
                        child: _typingArea(),
                      )
                    : _typingArea(),
              ),
            ),
            if (!_isDesktop) _mobileInputBar(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _typingArea() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TypingLineView(
              engine: _engine,
              lineIndex: _engine.lineIndex,
            ),
            const SizedBox(height: 24),
            Text(
              _isDesktop ? '请直接在键盘上打字' : '点击下方输入框后使用手机键盘打字',
              style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mobileInputBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _mobileCtrl,
        autofocus: true,
        autocorrect: false,
        enableSuggestions: false,
        style: const TextStyle(fontSize: 18, color: AppColors.ink, letterSpacing: 1),
        decoration: InputDecoration(
          hintText: '在这里打字…',
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
        ),
        onChanged: (value) {
          // 取出新增字符（忽略删除/退格）
          final added = value.length > _mobilePrev.length
              ? value.substring(_mobilePrev.length)
              : '';
          _mobilePrev = value;
          if (added.isEmpty) {
            setState(() {});
            return;
          }
          for (final ch in added.characters) {
            _handleTyped(ch);
            if (_finished) break;
          }
          // 输入已消费，清空以便下一次判定（避免误积累）
          if (_finished) return;
          _mobileCtrl.clear();
          _mobilePrev = '';
        },
      ),
    );
  }

  Widget _statsBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _stat('速度', '${_engine.wpm.round()} WPM'),
          _stat('正确率', '${(_engine.accuracy * 100).toStringAsFixed(1)}%'),
          _stat('错误', '${_engine.errorKeystrokes}'),
          _stat('进度', '${_engine.lineIndex}/${_engine.lines.length}'),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ],
    );
  }
}

/// 逐字渲染当前练习行：正确绿色、错误红色、当前字符高亮。
class TypingLineView extends StatelessWidget {
  final TypingEngine engine;
  final int lineIndex;
  const TypingLineView({super.key, required this.engine, required this.lineIndex});

  @override
  Widget build(BuildContext context) {
    if (lineIndex >= engine.lineStates.length) {
      return const SizedBox.shrink();
    }
    final line = engine.lineStates[lineIndex];
    final charIndex = lineIndex == engine.lineIndex ? engine.charIndex : line.text.length;

    final spans = <TextSpan>[];
    for (var i = 0; i < line.text.length; i++) {
      final ch = line.text[i];
      final state = line.states[i];
      Color color = AppColors.ink;
      FontWeight weight = FontWeight.w500;
      if (state == CharState.correct) {
        color = AppColors.correct;
        weight = FontWeight.w600;
      } else if (state == CharState.wrong) {
        color = AppColors.wrong;
        weight = FontWeight.w600;
      }
      final isCurrent = i == charIndex;
      spans.add(
        TextSpan(
          text: ch == ' ' ? '\u00A0' : ch,
          style: TextStyle(
            color: color,
            fontWeight: weight,
            backgroundColor: isCurrent ? AppColors.highlight : null,
            decoration: isCurrent ? TextDecoration.underline : TextDecoration.none,
            decorationColor: AppColors.primary,
            decorationThickness: 3,
          ),
        ),
      );
    }
    if (spans.isEmpty) {
      spans.add(const TextSpan(text: '（空行）', style: TextStyle(color: AppColors.inkSoft)));
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 30,
          height: 1.7,
          letterSpacing: 1,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
