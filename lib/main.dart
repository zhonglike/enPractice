import 'package:flutter/material.dart';
import 'services/settings_store.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = SettingsStore();
  await store.init();
  runApp(EnPracticeApp(store: store));
}

class EnPracticeApp extends StatelessWidget {
  final SettingsStore store;
  const EnPracticeApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'enPractice · 英文打字练习',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomeScreen(store: store),
    );
  }
}
