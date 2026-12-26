import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const MeditaSonoraApp());
}

class MeditaSonoraApp extends StatelessWidget {
  const MeditaSonoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medita Sonora',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: const HomeShell(),
    );
  }
}
