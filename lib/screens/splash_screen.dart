import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../widgets/logo.dart';
import 'home_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
        ..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const HomeShell(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ));
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: _c, curve: Curves.easeOutBack);
    final fade = CurvedAnimation(parent: _c, curve: const Interval(0.4, 1, curve: Curves.easeOut));
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(scale: scale, child: const MediMindLogo(size: 112)),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: fade,
              child: Column(children: const [
                Text('MediMind',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                SizedBox(height: 8),
                Text('Smarter Medication. Better Living.',
                    style: TextStyle(color: C.text2, fontSize: 14)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
