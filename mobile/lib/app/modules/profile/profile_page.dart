import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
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
    return Obx(() {
      final p = c.profile.value;
      if (c.loading.value && p == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (p == null) return const EmptyState(icon: Icons.person_off, text: 'No profile');

      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Gradient header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              decoration: const BoxDecoration(gradient: AppTheme.brandGradient),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5), width: 2),
                    ),
                    child: GradientAvatar(name: p.displayName, radius: 44),
                  ),
                  const SizedBox(height: 14),
                  Text(p.displayName,
                      style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  if (p.headline != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(p.headline!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 13.5)),
                    ),
                  if (p.city != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on,
                                size: 14, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(p.city!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.intents.isNotEmpty) ...[
                    const SectionLabel('Open to'),
                    const SizedBox(height: 10),
                    PremiumCard(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: Column(
                        children: p.intents
                            .map((i) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(children: [
                                    Text(_intentLabel(i),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                  ]),
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (p.skills.isNotEmpty) ...[
                    const SectionLabel('Skills'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          p.skills.map((s) => SoftChip(s.name)).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (p.bio != null) ...[
                    const SectionLabel('About'),
                    const SizedBox(height: 8),
                    Text(p.bio!,
                        style: const TextStyle(height: 1.5, fontSize: 14.5)),
                    const SizedBox(height: 20),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: c.logout,
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.coral,
                          side: const BorderSide(color: AppTheme.line),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Log out'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
