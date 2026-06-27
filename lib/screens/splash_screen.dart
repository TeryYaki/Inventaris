import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  final Future<void> Function() onInit;
  final Widget nextScreen;

  const SplashScreen({
    super.key,
    required this.onInit,
    required this.nextScreen,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _dotsController;
  late AnimationController _progressController;
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<double> _progressAnim;

  String _statusText = 'Menginisialisasi sistem...';
  bool _ready = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _logoFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));
    _logoScale = Tween<double>(begin: 0.7, end: 1).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack));

    _progressController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500));
    _progressAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _progressController, curve: Curves.easeInOut));

    _dotsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);

    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    _progressController.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _statusText = 'Memuat database inventaris...');

    await widget.onInit();

    if (mounted) setState(() => _statusText = 'Selesai! Membuka aplikasi...');
    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() => _ready = true);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => widget.nextScreen,
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (context, anim, _, child) => FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _dotsController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff0f172a), Color(0xff020617)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _logoFade,
            child: ScaleTransition(
              scale: _logoScale,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── LOGO GLOWING ────────────────────────────────
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xff1e293b), Color(0xff0f172a)]),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xff0d9488).withValues(alpha: 0.5), width: 2),
                      boxShadow: [
                        BoxShadow(color: const Color(0xff0d9488).withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.car_repair_rounded, color: Color(0xff0d9488), size: 54),
                  ),
                  const SizedBox(height: 28),

                  const Text(
                    'BENGKEL ASIA MOTOR',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2.5),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Multiplatform POS & Stock Engine',
                    style: TextStyle(color: Color(0xff64748b), fontSize: 13, letterSpacing: 0.5),
                  ),

                  const SizedBox(height: 48),

                  // ── PROGRESS BAR ────────────────────────────────
                  SizedBox(
                    width: 260,
                    child: AnimatedBuilder(
                      animation: _progressAnim,
                      builder: (_, child) => Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: LinearProgressIndicator(
                              value: _progressAnim.value,
                              minHeight: 4,
                              backgroundColor: const Color(0xff1e293b),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xff0d9488)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          AnimatedBuilder(
                            animation: _dotsController,
                            builder: (_, child) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_statusText, style: const TextStyle(color: Color(0xff94a3b8), fontSize: 12)),
                                if (!_ready) ...[
                                  const SizedBox(width: 2),
                                  _buildDot(0),
                                  _buildDot(1),
                                  _buildDot(2),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  const Text('v2.0.0', style: TextStyle(color: Color(0xff334155), fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    final delay = index * 0.33;
    final value = ((_dotsController.value - delay).clamp(0.0, 1.0));
    return Opacity(
      opacity: 0.3 + value * 0.7,
      child: const Text('.', style: TextStyle(color: Color(0xff0d9488), fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
