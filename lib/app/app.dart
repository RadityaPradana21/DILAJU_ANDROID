import 'package:flutter/material.dart';

import 'controller.dart';
import 'theme.dart';
import 'ui/splash_gate.dart';


class DualAppRoot extends StatefulWidget {
  const DualAppRoot({super.key, this.forcedRole});
  final AppRole? forcedRole;

  @override
  State<DualAppRoot> createState() => _DualAppRootState();
}

class _DualAppRootState extends State<DualAppRoot> {
  final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    _controller.bootstrap(widget.forcedRole);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return InheritedController(
          controller: _controller,
          child: MaterialApp(
            title: 'DILAJU',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.darkMode ? ThemeMode.dark : ThemeMode.light,
            theme: buildTheme(dark: false),
            darkTheme: buildTheme(dark: true),
            home: const SplashGate(),
          ),
        );
      },
    );
  }
}

