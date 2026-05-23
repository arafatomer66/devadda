import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'profile_controller.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});
  final c = Get.put(ProfileController());

  static String _intentLabel(String i) => switch (i) {
        'COLLABORATE' => '🤝 Open to collaborate',
        'COFOUND' => '🚀 Looking for a co-founder',
        'MENTOR' => '🧑‍🏫 Willing to mentor',
        'BE_MENTORED' => '🌱 Looking for a mentor',
        'PAIR' => '👯 Up for pairing',
        'HIRE' => '💼 Hiring',
        'JOB' => '🔎 Open to work',
        _ => i,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Obx(() {
      final p = c.profile.value;
      if (c.loading.value && p == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (p == null) {
        return const Center(child: Text('No profile'));
      }
      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      p.displayName.isNotEmpty
                          ? p.displayName[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(p.displayName,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  if (p.headline != null)
                    Text(p.headline!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.outline)),
                  if (p.city != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 16, color: scheme.outline),
                          Text(p.city!,
                              style: TextStyle(color: scheme.outline)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (p.intents.isNotEmpty) ...[
              _SectionTitle('Open to'),
              ...p.intents.map((i) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_intentLabel(i)),
                  )),
              const SizedBox(height: 12),
            ],
            if (p.skills.isNotEmpty) ...[
              _SectionTitle('Skills'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: p.skills
                    .map((s) => Chip(label: Text(s.name)))
                    .toList(),
              ),
              const SizedBox(height: 12),
            ],
            if (p.bio != null) ...[
              _SectionTitle('About'),
              const SizedBox(height: 4),
              Text(p.bio!),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: c.logout,
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      );
    });
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      );
}
