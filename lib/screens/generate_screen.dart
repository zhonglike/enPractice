import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../services/ai_service.dart';
import '../services/bing_service.dart';
import '../services/settings_store.dart';
import '../theme.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';

class GenerateScreen extends StatefulWidget {
  final SettingsStore store;
  final int initialTab;
  const GenerateScreen({super.key, required this.store, this.initialTab = 0});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _topicCtrl = TextEditingController();
  final _searchTopicCtrl = TextEditingController();
  String _difficulty = '进阶';
  int _sentenceTarget = 6;

  bool _busy = false;
  String _status = '';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  }

  @override
  void dispose() {
    _tab.dispose();
    _topicCtrl.dispose();
    _searchTopicCtrl.dispose();
    super.dispose();
  }

  Future<void> _generateWithAi() async {
    final topic = _topicCtrl.text.trim();
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '准备中…';
    });
    try {
      final cfg = widget.store.getConfig();
      final ai = AiService();
      final Lesson lesson;
      lesson = await ai.generateLesson(
        topic: topic,
        difficulty: _difficulty,
        config: cfg,
        onStatus: (s) => setState(() => _status = s),
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PracticeScreen(lesson: lesson)),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _status = '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('生成失败：$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _searchWeb() async {
    final topic = _searchTopicCtrl.text.trim();
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '准备联网…';
    });
    try {
      final bing = BingService();
      final lesson = await bing.lookupLesson(
        topic: topic,
        sentenceTarget: _sentenceTarget,
        onStatus: (s) => setState(() => _status = s),
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PracticeScreen(lesson: lesson)),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _status = '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('搜索失败：$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.store.getConfig();
    return Scaffold(
      appBar: AppBar(
        title: const Text('生成练习文本'),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primaryDark,
          unselectedLabelColor: AppColors.inkSoft,
          tabs: const [
            Tab(text: 'AI 生成'),
            Tab(text: '全网搜索'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tab,
          children: [
            _buildAiTab(cfg),
            _buildSearchTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildAiTab(AiConfig cfg) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SettingsScreen(store: widget.store)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: AppColors.primaryDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '当前：${cfg.provider.label}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '模型：${cfg.model.isEmpty ? '（未设置）' : cfg.model}',
                          style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  const Text('去设置', style: TextStyle(color: AppColors.primaryDark)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _FieldLabel('想练习什么主题？'),
        const SizedBox(height: 6),
        TextField(
          controller: _topicCtrl,
          decoration: const InputDecoration(
            hintText: '例如：人工智能 / coffee / 环保 / 电影…',
          ),
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 18),
        const _FieldLabel('难度'),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: '入门', label: Text('入门')),
            ButtonSegment(value: '进阶', label: Text('进阶')),
            ButtonSegment(value: '挑战', label: Text('挑战')),
          ],
          selected: {_difficulty},
          onSelectionChanged: (s) => setState(() => _difficulty = s.first),
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(height: 26),
        FilledButton.icon(
          onPressed: _busy ? null : _generateWithAi,
          icon: _busy
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(_busy ? '生成中…' : '生成并开始练习'),
        ),
        if (_status.isNotEmpty) ...[
          const SizedBox(height: 14),
          Center(
            child: Text(_status, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
          ),
        ],
      ],
    );
  }

  Widget _buildSearchTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: const [
                Icon(Icons.public, color: AppColors.primaryDark),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '全网搜索（必应 Bing）',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '国内可访问，免费、无需 Key，全网搜索主题并编译真实英文练习。',
                        style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const _FieldLabel('搜索主题'),
        const SizedBox(height: 6),
        TextField(
          controller: _searchTopicCtrl,
          decoration: const InputDecoration(
            hintText: '例如：coffee / Paris / music / AI…',
          ),
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 18),
        const _FieldLabel('句子数量'),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _sentenceTarget.toDouble(),
                min: 3,
                max: 10,
                divisions: 7,
                label: '$_sentenceTarget',
                onChanged: (v) => setState(() => _sentenceTarget = v.round()),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$_sentenceTarget',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _busy ? null : _searchWeb,
          icon: _busy
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.search),
          label: Text(_busy ? '搜索中…' : '全网搜索并开始练习'),
        ),
        if (_status.isNotEmpty) ...[
          const SizedBox(height: 14),
          Center(
            child: Text(_status, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
          ),
        ],
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
    );
  }
}
