import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'auth_controller.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final c = Get.put(AuthController());
  final emailCtl = TextEditingController(text: 'arafat@devadda.app');
  final passCtl = TextEditingController(text: 'password123');
  final nameCtl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.diversity_3, size: 56, color: scheme.primary),
                  const SizedBox(height: 12),
                  Text('DevAdda',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Where the dev community hangs out',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: scheme.outline)),
                  const SizedBox(height: 32),
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (c.isRegister.value) ...[
                            TextField(
                              controller: nameCtl,
                              decoration: const InputDecoration(
                                  labelText: 'Display name'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextField(
                            controller: emailCtl,
                            keyboardType: TextInputType.emailAddress,
                            decoration:
                                const InputDecoration(labelText: 'Email'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: passCtl,
                            obscureText: true,
                            decoration:
                                const InputDecoration(labelText: 'Password'),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: c.loading.value
                                ? null
                                : () => c.submit(emailCtl.text, passCtl.text,
                                    nameCtl.text),
                            style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16)),
                            child: c.loading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : Text(c.isRegister.value
                                    ? 'Create account'
                                    : 'Log in'),
                          ),
                          TextButton(
                            onPressed: () =>
                                c.isRegister.value = !c.isRegister.value,
                            child: Text(c.isRegister.value
                                ? 'Have an account? Log in'
                                : "New here? Create an account"),
                          ),
                        ],
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
