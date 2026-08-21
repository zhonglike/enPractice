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
              segments: [
                const ButtonSegment(value: AiProvider.ollama, label: Text('本地模型 (Ollama)')),
                const ButtonSegment(value: AiProvider.openai, label: Text('用户 API Key')),
              ],
              selected: {_provider},
              onSelectionChanged: (s) {
                setState(() {
                  _provider = s.first;
                  if (_provider == AiProvider.ollama && _base.text.trim().isEmpty) {
                    _base.text = 'http://127.0.0.1:11434';
                  } else if (_provider == AiProvider.openai && _base.text.trim().isEmpty) {
                    _base.text = 'https://api.openai.com/v1';
                  }
                  _markDirty();
                });
              },
            ),
            const SizedBox(height: 24),
            if (isOllama)
              _infoBox(
                '本地模型（Ollama）说明',
                '本机已安装 Ollama，可用 qwen2.5-7b / qwen3:1.7b 等模型，完全离线、无需 Key。'
                '请在联网状态先启动 Ollama（默认 http://127.0.0.1:11434）。',
              )
            else
              _infoBox(
                '用户 API Key 说明',
                '填写任意 OpenAI 兼容的接口（如 OpenAI、DeepSeek、OpenRouter 等）的 Base URL、'
                'API Key 与模型名。Key 仅保存在本机。',
              ),
            const SizedBox(height: 20),
            _label('接口地址 (Base URL)'),
            const SizedBox(height: 6),
            TextField(
              controller: _base,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                hintText: isOllama ? 'http://127.0.0.1:11434' : 'https://api.openai.com/v1',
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
                decoration: const InputDecoration(hintText: 'sk-...'),
              ),
              const SizedBox(height: 16),
            ],
            _label('模型名称'),
            const SizedBox(height: 6),
            TextField(
              controller: _model,
              onChanged: (_) => _markDirty(),
              decoration: InputDecoration(
                hintText: isOllama ? 'qwen2.5-7b / qwen3:1.7b' : 'gpt-4o-mini / deepseek-chat',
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
