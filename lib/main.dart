import 'package:flutter/material.dart';

import 'features/auth/presentation/pages/splash_page.dart';

void main() {
  runApp(const MyJodohApp());
}

class MyJodohApp extends StatelessWidget {
  const MyJodohApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyJodoh',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF4D6D)),
        fontFamily: 'Quicksand',
        useMaterial3: true,
      ),
      home: const SplashPage(),
    );
  }
}
