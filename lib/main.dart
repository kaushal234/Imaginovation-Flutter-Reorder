import 'package:flutter/material.dart';

import 'api.dart';
import 'home_screen.dart';
import 'login_screen.dart';

void main() => runApp(const ReorderDemoApp());

class ReorderDemoApp extends StatefulWidget {
  const ReorderDemoApp({super.key});

  @override
  State<ReorderDemoApp> createState() => _ReorderDemoAppState();
}

class _ReorderDemoAppState extends State<ReorderDemoApp> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reorder Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: Api.instance.isLoggedIn
          ? HomeScreen(onLogout: _refresh)
          : LoginScreen(onLoggedIn: _refresh),
    );
  }
}
