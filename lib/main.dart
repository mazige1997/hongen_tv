import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/screens/splash_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TV: 固定横屏
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const HongenTvApp());
}

class HongenTvApp extends StatelessWidget {
  const HongenTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '洪恩识字TV',
      debugShowCheckedModeBanner: false,
      theme: buildTvTheme(),
      home: const SplashScreen(),
    );
  }
}
