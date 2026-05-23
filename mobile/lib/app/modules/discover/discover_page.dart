import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
          height: 48,
          child: Obx(() => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: DiscoverController.intents.map((i) {
                  final selected = c.intent.value == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_label(i)),
                      selected: selected,
                      onSelected: (_) => c.toggleIntent(i),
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
              return const _Empty(
                  icon: Icons.search_off, text: 'No developers match yet');
            }
            return RefreshIndicator(
              onRefresh: c.load,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: c.devs.length,
                itemBuilder: (_, i) => _DevTile(dev: c.devs[i], c: c),
              ),
            );
          }),
        ),
      ],
    );
  }

  static String _label(String intent) => switch (intent) {
        'COLLABORATE' => 'Collaborate',
        'COFOUND' => 'Co-founder',
        'MENTOR' => 'Mentor',
        'BE_MENTORED' => 'Find mentor',
        'PAIR' => 'Pair',
        'HIRE' => 'Hiring',
        'JOB' => 'Open to work',
        _ => intent,
      };
}

class _DevTile extends StatelessWidget {
  const _DevTile({required this.dev, required this.c});
  final DevCard dev;
  final DiscoverController c;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    dev.displayName.isNotEmpty
                        ? dev.displayName[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dev.displayName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      if (dev.headline != null)
                        Text(dev.headline!,
                            style: TextStyle(color: scheme.outline)),
                      if (dev.city != null)
                        Row(children: [
                          Icon(Icons.location_on_outlined,
                              size: 14, color: scheme.outline),
                          Text(dev.city!,
                              style: TextStyle(
                                  fontSize: 12, color: scheme.outline)),
                        ]),
                    ],
                  ),
                ),
              ],
            ),
            if (dev.skills.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: dev.skills
                    .take(6)
                    .map((s) => Chip(
                          label: Text(s),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => c.connect(dev),
                icon: const Icon(Icons.person_add_alt_1, size: 18),
                label: const Text('Connect'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: scheme.outline),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: scheme.outline)),
        ],
      ),
    );
  }
}
