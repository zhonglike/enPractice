import 'package:flutter/material.dart';
import '../data/builtin_lessons.dart';
import '../models/lesson.dart';
import '../services/settings_store.dart';
import '../theme.dart';
import 'practice_screen.dart';
import 'generate_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final SettingsStore store;
  const HomeScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final lessons = builtinLessons();
    return Scaffold(
      appBar: AppBar(
        title: const Text('enPractice'),
        actions: [
          IconButton(
            tooltip: '设置',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SettingsScreen(store: store)),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Header(),
            const SizedBox(height: 18),
            _ActionCard(
              icon: Icons.auto_awesome,
              title: 'AI 生成练习',
              subtitle: '接入你自己的 API Key 或本地模型，按主题生成英文练习',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GenerateScreen(store: store)),
              ),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.public,
              title: '网络查找（Wikipedia）',
              subtitle: '按主题联网抓取真实英文文章，编译成练习文本',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => GenerateScreen(store: store, initialTab: 1)),
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '内置课程',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...lessons.map(
              (l) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LessonCard(lesson: l, store: store),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            '英文打字练习',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          SizedBox(height: 6),
          Text(
            '逐行逐字练习 · 实时成绩 · 支持 AI 与网络取材',
            style: TextStyle(fontSize: 13, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primaryDark, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft, height: 1.3),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final SettingsStore store;
  const LessonCard({super.key, required this.lesson, required this.store});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PracticeScreen(lesson: lesson)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${lesson.lines.length} 行 · ${lesson.totalChars} 字符 · ${lesson.difficulty}',
                      style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill, color: AppColors.primary, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
