import 'package:flutter/material.dart';
import '../services/settings_store.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AiProvider _provider;
  late TextEditingController _base;
  late TextEditingController _key;
  late TextEditingController _model;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cfg = widget.store.getConfig();
    _provider = cfg.provider;
    _base = TextEditingController(text: cfg.baseUrl);
    _key = TextEditingController(text: cfg.apiKey);
    _model = TextEditingController(text: cfg.model);
  }

  @override
  void dispose() {
    _base.dispose();
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  void _markDirty() {
    setState(() => _dirty = true);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await widget.store.saveConfig(AiConfig(
      provider: _provider,
      baseUrl: _base.text.trim(),
      apiKey: _key.text.trim(),
      model: _model.text.trim(),
    ));
    if (!mounted) return;
    setState(() {
      _dirty = false;
      _saving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('设置已保存')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOllama = _provider == AiProvider.ollama;
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置 · AI'),
        actions: [
          TextButton(
            onPressed: _dirty && !_saving ? _save : null,
            child: _saving
                ? const SizedBox(
                    width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '选择 AI 提供方',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink),
            ),
            const SizedBox(height: 8),
            SegmentedButton<AiProvider>(
              segments: const [
                ButtonSegment(value: AiProvider.ollama, label: Text('本地模型')),
                ButtonSegment(value: AiProvider.deepseek, label: Text('DeepSeek API')),
                ButtonSegment(value: AiProvider.openai, label: Text('OpenAI 兼容')),
              ],
              selected: {_provider},
              onSelectionChanged: (s) {
                setState(() {
                  final next = s.first;
                  if (next != _provider) {
                    // 切换时按预设自动填充 Base URL 与模型名
                    _provider = next;
                    _base.text = next.defaultBaseUrl;
                    _model.text = next.defaultModel;
                  }
                  _markDirty();
                });
              },
            ),
            const SizedBox(height: 24),
            switch (_provider) {
              AiProvider.ollama => _infoBox(
                  '本地模型（Ollama）说明',
                  '本机已安装 Ollama，可用 qwen2.5-7b / qwen3:1.7b 等模型，完全离线、无需 Key。'
                  '请先启动 Ollama（默认 http://127.0.0.1:11434）。',
                ),
              AiProvider.deepseek => _infoBox(
                  'DeepSeek API',
                  '选择后已自动填好接口 https://api.deepseek.com/v1 与模型 deepseek-chat。'
                  '只需在下方填入你自己的 DeepSeek API Key，即可联网生成练习。',
                ),
              AiProvider.openai => _infoBox(
                  '用户 API Key（OpenAI 兼容）说明',
                  '填写任意 OpenAI 兼容接口（如 OpenAI、OpenRouter 等）的 Base URL、'
                  'API Key 与模型名。Key 仅保存在本机。',
                ),
            },
            const SizedBox(height: 20),
            _label('接口地址 (Base URL)'),
            const SizedBox(height: 6),
            TextField(
              controller: _base,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                hintText: _provider.defaultBaseUrl,
              ),
            ),
            const SizedBox(height: 16),
            if (!isOllama) ...[
              _label('API Key'),
              const SizedBox(height: 6),
              TextField(
                controller: _key,
                onChanged: (_) => _markDirty(),
                obscureText: true,
                decoration: InputDecoration(
                  hintText: _provider == AiProvider.deepseek ? 'sk-...(DeepSeek)' : 'sk-...',
                ),
              ),
              const SizedBox(height: 16),
            ],
            _label('模型名称'),
            const SizedBox(height: 6),
            TextField(
              controller: _model,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                hintText: _provider.defaultModel,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _dirty && !_saving ? _save : null,
              child: const Text('保存设置'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String s) => Text(
        s,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink),
      );

  Widget _infoBox(String title, String body) {
    return Card(
      color: AppColors.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
            ),
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(fontSize: 12.5, color: AppColors.ink, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
