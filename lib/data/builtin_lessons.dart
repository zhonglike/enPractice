import '../models/lesson.dart';

/// 内置课程，无需联网或 AI 即可练习。
List<Lesson> builtinLessons() {
  return [
    Lesson(
      title: '基础键位 · 字母入门',
      difficulty: '入门',
      source: 'builtin',
      lines: [
        'asdf jkl;',
        'a s d f j k l ;',
        'asdf asdf jkl; jkl;',
        'dad ask all fall',
        'add sad flask salad',
      ],
    ),
    Lesson(
      title: '手指定位 · 中间行',
      difficulty: '入门',
      source: 'builtin',
      lines: [
        'asdf jkl; asdf jkl;',
        'fj fj fj fj dk dk dk',
        'flask salad dad add',
        'a d a d s f s f j k j k',
        'all fall gall lass lad',
      ],
    ),
    Lesson(
      title: '上排字母 · 练习',
      difficulty: '入门',
      source: 'builtin',
      lines: [
        'qwer tyui op',
        'q w e r t y u i o p',
        'what time is it',
        'quiet truly report',
        'typewriter power',
      ],
    ),
    Lesson(
      title: '下排字母 · 练习',
      difficulty: '入门',
      source: 'builtin',
      lines: [
        'zxcv bnm',
        'z x c v b n m',
        'banana corn cob',
        'zero zebra zebra',
        'moon noon soon',
      ],
    ),
    Lesson(
      title: '常用单词',
      difficulty: '进阶',
      source: 'builtin',
      lines: [
        'The quick brown fox jumps over the lazy dog.',
        'Practice makes perfect, so keep going every day.',
        'Learning to type well saves you a lot of time.',
        'Focus on the keys and let your fingers remember.',
        'A good typist looks at the screen, not the keyboard.',
      ],
    ),
    Lesson(
      title: '一段小短文',
      difficulty: '进阶',
      source: 'builtin',
      lines: [
        'Typing is a useful skill that anyone can learn with patience.',
        'Start slowly and aim for accuracy before you try to be fast.',
        'Once your fingers know where the keys are, speed will follow.',
        'Remember to sit up straight and keep your wrists relaxed.',
        'With a little practice every day, you will improve quickly.',
      ],
    ),
  ];
}
