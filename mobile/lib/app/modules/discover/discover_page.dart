import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models/dev_card.dart';
import 'discover_controller.dart';

class DiscoverPage extends StatelessWidget {
  DiscoverPage({super.key});
  final c = Get.put(DiscoverController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Intent filter chips
        SizedBox(
          height: 52,
          child: Obx(() => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: DiscoverController.intents.map((i) {
                  final selected = c.intent.value == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => c.toggleIntent(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        alignment: Alignment.center,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: selected ? AppTheme.brandGradient : null,
                          color: selected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : AppTheme.line),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.indigo
                                        .withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          _label(i),
                          style: TextStyle(
                            color:
                                selected ? Colors.white : AppTheme.slate,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )),
        ),
        Expanded(
          child: Obx(() {
            if (c.loading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (c.devs.isEmpty) {
              return const EmptyState(
                  icon: Icons.search_off, text: 'No developers match yet');
            }
            return RefreshIndicator(
              onRefresh: c.load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: c.devs.length,
                itemBuilder: (_, i) => _DevCard(dev: c.devs[i], c: c),
              ),
            );
          }),
        ),
      ],
    );
  }

  static String _label(String intent) => switch (intent) {
        'COLLABORATE' => '🤝 Collaborate',
        'COFOUND' => '🚀 Co-founder',
        'MENTOR' => '🧑‍🏫 Mentor',
        'BE_MENTORED' => '🌱 Find mentor',
        'PAIR' => '👯 Pair',
        'HIRE' => '💼 Hiring',
        'JOB' => '🔎 Open to work',
        _ => intent,
      };
}

class _DevCard extends StatelessWidget {
  const _DevCard({required this.dev, required this.c});
  final DevCard dev;
  final DiscoverController c;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientAvatar(name: dev.displayName, radius: 27),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dev.displayName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16.5)),
                    if (dev.headline != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(dev.headline!,
                            style: const TextStyle(
                                color: AppTheme.slate, fontSize: 13)),
                      ),
                    if (dev.city != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(children: [
                          const Icon(Icons.location_on,
                              size: 13, color: AppTheme.indigo),
                          const SizedBox(width: 3),
                          Text(dev.city!,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.slate,
                                  fontWeight: FontWeight.w600)),
                        ]),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (dev.skills.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children:
                  dev.skills.take(6).map((s) => SoftChip(s)).toList(),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => c.connect(dev),
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('Connect'),
            ),
          ),
        ],
      ),
    );
  }
}
