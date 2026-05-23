import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'auth_controller.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final c = Get.put(AuthController());
  final emailCtl = TextEditingController(text: 'arafat@devadda.app');
  final passCtl = TextEditingController(text: 'password123');
  final nameCtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Brand gradient hero backdrop
          Container(
            height: MediaQuery.of(context).size.height * 0.46,
            decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
          ),
          // Decorative blurred orbs
          Positioned(
            top: -40,
            right: -30,
            child: _orb(160, Colors.white.withValues(alpha: 0.12)),
          ),
          Positioned(
            top: 120,
            left: -50,
            child: _orb(180, Colors.white.withValues(alpha: 0.08)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      // Brand mark
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.diversity_3,
                            size: 44, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      Text('DevAdda',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: Colors.white, fontSize: 34)),
                      const SizedBox(height: 6),
                      Text('Where the dev community hangs out',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 15)),
                      const SizedBox(height: 28),
                      // Auth card
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: Obx(() => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  c.isRegister.value
                                      ? 'Create your account'
                                      : 'Welcome back',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  c.isRegister.value
                                      ? 'Join the adda in seconds'
                                      : 'Log in to continue',
                                  style: const TextStyle(
                                      color: AppTheme.slate, fontSize: 13),
                                ),
                                const SizedBox(height: 20),
                                if (c.isRegister.value) ...[
                                  _field(nameCtl, 'Display name',
                                      Icons.person_outline),
                                  const SizedBox(height: 12),
                                ],
                                _field(emailCtl, 'Email',
                                    Icons.alternate_email,
                                    keyboard: TextInputType.emailAddress),
                                const SizedBox(height: 12),
                                _field(passCtl, 'Password',
                                    Icons.lock_outline,
                                    obscure: true),
                                const SizedBox(height: 22),
                                GradientButton(
                                  label: c.isRegister.value
                                      ? 'Create account'
                                      : 'Log in',
                                  loading: c.loading.value,
                                  onPressed: () => c.submit(emailCtl.text,
                                      passCtl.text, nameCtl.text),
                                ),
                                const SizedBox(height: 6),
                                TextButton(
                                  onPressed: () => c.isRegister.value =
                                      !c.isRegister.value,
                                  child: Text(
                                    c.isRegister.value
                                        ? 'Have an account? Log in'
                                        : "New here? Create an account",
                                    style: const TextStyle(
                                        color: AppTheme.indigo,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            )),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController ctl, String label, IconData icon,
      {bool obscure = false, TextInputType? keyboard}) {
    return TextField(
      controller: ctl,
      obscureText: obscure,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.slate, size: 20),
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
