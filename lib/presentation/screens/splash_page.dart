import 'dart:async';
import 'package:flutter/material.dart';

/// Simple animated splash screen that shows your Charzo logo.
/// - It fades & scales the logo in.
/// - After [duration], it calls [onFinished] if provided (so you can navigate).
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.duration = const Duration(seconds: 2),
    this.onFinished,
    this.backgroundColor = Colors.white,
    this.logoAsset = 'assets/images/charzo_logo2.jpeg', // your existing asset
  });

  /// How long the splash stays before triggering [onFinished].
  final Duration duration;

  /// Optional callback to let the parent decide where to go (login/home).
  final VoidCallback? onFinished;

  /// Background color of the splash screen.
  final Color backgroundColor;

  /// Path to your logo asset.
  final String logoAsset;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.92, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    // Start the timer; when done, notify parent (if provided).
    _timer = Timer(widget.duration, () {
      if (mounted && widget.onFinished != null) widget.onFinished!();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: SizedBox(
              width: 350,
              child: Image.asset(
                widget.logoAsset,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
