import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'presentation/providers/charger_provider.dart';
import 'presentation/screens/root_shell.dart';
import 'presentation/screens/splash_page.dart'; // 👈 add this

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CharzoApp());
}

class CharzoApp extends StatelessWidget {
  const CharzoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChargerProvider()..loadChargers()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Charzo EV Map',
        theme: AppTheme.light,
        // 👇 Show Splash first, then go to RootShell
        home: const _SplashGate(),
      ),
    );
  }
}

/// Small wrapper that shows the animated SplashPage,
/// then pushes the RootShell once finished.
class _SplashGate extends StatelessWidget {
  const _SplashGate();

  @override
  Widget build(BuildContext context) {
    return SplashPage(
      duration: const Duration(seconds: 2),
      logoAsset: 'assets/images/charzo_logo.jpeg', // your logo
      onFinished: () {
        // Replace splash with your app shell
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const RootShell()),
        );
      },
    );
  }
}
