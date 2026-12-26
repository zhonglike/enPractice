# enPractice · 英文打字练习

[![No Claude](https://raw.githubusercontent.com/CyberJoy1995/no-claude/main/badge.svg)](https://github.com/CyberJoy1995/no-claude) [![No Claude](https://noclaude.spacepixel.cn/badge/s/3.svg)](https://noclaude.spacepixel.cn/s/3) · [拒绝 Anthropic 训练声明](https://github.com/CyberJoy1995/no-claude/blob/v0.1.0-preview.1/NO-CLAUDE.md)

![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)
![Platform: Windows](https://img.shields.io/badge/platform-Windows-blue.svg)
![Platform: Android](https://img.shields.io/badge/platform-Android-green.svg)
![Flutter](https://img.shields.io/badge/built%20with-Flutter-42a5f5.svg)

> 打字练习 / 英文打字 / 金山打字通 / typing tutor / typing practice / WPM / 英语学习 / Flutter / 逐字练习 / AI 生成课程 / 本地大模型 / Ollama / Wikipedia

一款仿「金山打字通」的英文打字练习软件，米黄/白色简洁风格。支持逐行逐字练习、真实键盘输入捕获、实时成绩（WPM / 正确率），并可通过**本地大模型（Ollama）**或**你自己的 API Key**按主题生成英文练习文本，也可联网从 **Wikipedia** 抓取真实英文正文编译成课程。

关键词：`打字练习` `英文练习` `打字通` `typing` `typing-practice` `WPM` `Flutter` `Ollama` `AI` `英语学习`

## 功能

- **逐行逐字练习**：显示英文文本，逐字比对真实键盘输入，正确绿色、错误红色、当前字符高亮。
- **真实键盘捕获**：
  - Windows 桌面：直接使用物理键盘打字，自动忽略按键重复。
  - Android 手机：使用手机软键盘打字。
- **实时成绩**：WPM（每分钟字数）、正确率、错误次数、行进度，完成页展示详细统计。
- **内置课程**：离线可用，含基础键位、字母分区、常用单词、短文等课程。
- **AI 生成练习**：接入你自己的 OpenAI 兼容 API Key，或本地 Ollama 模型，按主题与难度生成英文练习文本。
- **网络查找（Wikipedia）**：免费、无需 Key，按主题联网抓取真实英文正文，编译成练习文本。

## 构建（本机 E 盘，Windows 10/11）

前置：Flutter 3.29、Android SDK（E:\Android\sdk）、VS2022 生成工具、JDK 21。

```powershell
# Windows 桌面（Release）
flutter build windows --release
# 产物：build\windows\x64\runner\Release\enpractice.exe（绿色免安装）

# 用 InnoSetup 打安装包
& E:\InnoSetup\ISCC.exe installer\enPractice-installer.iss
# 产物：dist\enPractice-setup-1.0.0.exe

# Android APK
flutter build apk --release
# 产物：build\app\outputs\flutter-apk\app-release.apk
```

## AI 配置

1. 主界面右上角「设置」。
2. 选择提供方：
   - **本地模型（Ollama）**：默认 `http://127.0.0.1:11434`，模型如 `qwen2.5-7b`、`qwen3:1.7b`。需先启动 Ollama。
   - **用户 API Key**：填写任意 OpenAI 兼容接口的 Base URL、API Key、模型名（如 OpenAI、DeepSeek、OpenRouter）。
3. 在「AI 生成」页输入主题（中文/英文均可）、选择难度，点击生成。

## 目录

```
lib/
  main.dart            入口 + 主题装配
  theme.dart           米黄/白色主题
  models/lesson.dart   课程与成绩模型
  typing/typing_engine.dart  打字状态机
  services/
    ai_service.dart    OpenAI 兼容 + Ollama
    wiki_service.dart  Wikipedia 网络查找
    settings_store.dart 设置持久化
  screens/             首页/生成/练习/结果/设置
  data/builtin_lessons.dart  内置课程
  tool/make_icons.py   图标生成
  installer/           InnoSetup 脚本
```

## 许可证

[MIT License](LICENSE) · Copyright (c) 2026 zhonglike

## 下载发行版

Windows 安装包 / 便携版 / Android APK 见本仓库 **Releases** 页面。
