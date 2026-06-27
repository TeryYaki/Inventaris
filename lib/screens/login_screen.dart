import 'package:flutter/material.dart';
import 'dart:ui';
import '../config/global_state.dart';
import '../models/user_account.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _usernameCtrl = TextEditingController();
  String _pin = '';
  String? _errorMessage;
  bool _isShaking = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn));
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _appendPin(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _errorMessage = null;
    });
    if (_pin.length == 4) {
      Future.delayed(const Duration(milliseconds: 100), _doLogin);
    }
  }

  void _deletePin() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _doLogin() {
    final user = login(_usernameCtrl.text.trim(), _pin);
    if (user != null) {
      currentUser = user;
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => MainNavigationScreen(user: user),
            transitionDuration: const Duration(milliseconds: 600),
            transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
          ),
        );
      }
    } else {
      setState(() {
        _pin = '';
        _errorMessage = 'Username atau PIN salah. Coba lagi.';
        _isShaking = true;
      });
      _shakeController.forward(from: 0).then((_) {
        if (mounted) setState(() => _isShaking = false);
      });
    }
  }

  Widget _buildPinDot(int index) {
    final filled = index < _pin.length;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? const Color(0xff0d9488) : Colors.transparent,
        border: Border.all(color: filled ? const Color(0xff0d9488) : const Color(0xff475569), width: 2),
        boxShadow: filled ? [BoxShadow(color: const Color(0xff0d9488).withValues(alpha: 0.5), blurRadius: 10)] : [],
      ),
    );
  }

  Widget _buildNumpadButton(String label, {VoidCallback? onTap, IconData? icon}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: Colors.white.withValues(alpha: 0.05),
          child: InkWell(
            onTap: onTap,
            splashColor: const Color(0xff0d9488).withValues(alpha: 0.3),
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
              ),
              child: Center(
                child: icon != null
                    ? Icon(icon, color: Colors.white70, size: 24)
                    : Text(label, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w400)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: digits.map((d) => Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _buildNumpadButton(d, onTap: () => _appendPin(d)))).toList(),
    );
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── LOGO GLOWING ────────────────────────────────
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xff1e293b), Color(0xff0f172a)]),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xff0d9488).withValues(alpha: 0.5), width: 1.5),
                      boxShadow: [
                        BoxShadow(color: const Color(0xff0d9488).withValues(alpha: 0.25), blurRadius: 40, spreadRadius: 4),
                      ],
                    ),
                    child: const Icon(Icons.car_repair_rounded, color: Color(0xff0d9488), size: 42),
                  ),
                  const SizedBox(height: 24),
                  const Text('BENGKEL ASIA MOTOR', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const SizedBox(height: 6),
                  const Text('Masuk ke Dashboard Sistem', style: TextStyle(color: Color(0xff64748b), fontSize: 13, letterSpacing: 0.5)),
                  const SizedBox(height: 48),

                  // ── USERNAME INPUT ───────────────────────────────
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: TextField(
                        controller: _usernameCtrl,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (_) => setState(() => _errorMessage = null),
                        decoration: InputDecoration(
                          hintText: 'Username',
                          hintStyle: const TextStyle(color: Color(0xff64748b)),
                          prefixIcon: const Icon(Icons.person_outline, color: Color(0xff64748b)),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xff0d9488), width: 2)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── PIN DOTS ────────────────────────────────────
                  AnimatedBuilder(
                    animation: _shakeAnim,
                    builder: (_, child) {
                      final dx = _isShaking ? 10 * (0.5 - (_shakeAnim.value % 0.2) / 0.2).abs() : 0.0;
                      return Transform.translate(offset: Offset(dx, 0), child: child);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: _buildPinDot(i))),
                    ),
                  ),
                  
                  AnimatedOpacity(
                    opacity: _errorMessage != null ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(_errorMessage ?? '', style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                    ),
                  ),
                  SizedBox(height: _errorMessage != null ? 16 : 32),

                  // ── NUMPAD ──────────────────────────────────────
                  Column(
                    children: [
                      _buildRow(['1', '2', '3']),
                      const SizedBox(height: 16),
                      _buildRow(['4', '5', '6']),
                      const SizedBox(height: 16),
                      _buildRow(['7', '8', '9']),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(width: 72, height: 72), // spacer
                          const SizedBox(width: 24),
                          _buildNumpadButton('0', onTap: () => _appendPin('0')),
                          const SizedBox(width: 24),
                          _buildNumpadButton('', icon: Icons.backspace_outlined, onTap: _deletePin),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),

                  // ── HINT AKUN ───────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.02),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      children: [
                        const Text('Kredensial Default Sistem', style: TextStyle(color: Color(0xff64748b), fontSize: 11, letterSpacing: 0.5)),
                        const SizedBox(height: 12),
                        ...appAccounts.map((a) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(a.role.icon, style: const TextStyle(fontSize: 13)),
                              const SizedBox(width: 8),
                              Text('${a.username} • ${a.pin} • ${a.role.label}', style: const TextStyle(color: Color(0xff94a3b8), fontSize: 12, fontFamily: 'monospace')),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
