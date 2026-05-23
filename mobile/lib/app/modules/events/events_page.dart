import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/event.dart';
import 'events_controller.dart';

class EventsPage extends StatelessWidget {
  EventsPage({super.key});
  final c = Get.put(EventsController());

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.loading.value && c.events.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.events.isEmpty) {
        return const Center(child: Text('No upcoming events'));
      }
      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: c.events.length,
          itemBuilder: (_, i) => _EventCard(e: c.events[i], c: c, months: _months),
        ),
      );
    });
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.e, required this.c, required this.months});
  final DevEvent e;
  final EventsController c;
  final List<String> months;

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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text('${e.startsAt.day}',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: scheme.onPrimaryContainer)),
                  Text(months[e.startsAt.month - 1],
                      style: TextStyle(color: scheme.onPrimaryContainer)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 2),
                  Row(children: [
                    Icon(e.isOnline ? Icons.videocam : Icons.location_on,
                        size: 14, color: scheme.outline),
                    const SizedBox(width: 4),
                    Text(e.isOnline ? 'Online' : '${e.venue ?? ''}, ${e.city}',
                        style: TextStyle(color: scheme.outline, fontSize: 13)),
                  ]),
                  if (e.description != null) ...[
                    const SizedBox(height: 6),
                    Text(e.description!,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('${e.goingCount} going',
                          style: TextStyle(
                              fontSize: 12, color: scheme.outline)),
                      const Spacer(),
                      FilledButton.tonal(
                        onPressed: () => c.rsvp(e),
                        child: const Text('RSVP'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
