import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/router.dart';
import 'app/strings.dart';
import 'app/theme.dart';

void main() {
  runApp(const ProviderScope(child: Share2App()));
}

class Share2App extends StatefulWidget {
  const Share2App({super.key});

  @override
  State<Share2App> createState() => _Share2AppState();
}

class _Share2AppState extends State<Share2App> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: S.appName,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    routerConfig: _router,
  );
}
