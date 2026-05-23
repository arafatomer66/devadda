import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models/event.dart';
import 'events_controller.dart';

class EventsPage extends StatelessWidget {
  EventsPage({super.key});
  final c = Get.put(EventsController());

  static const _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.loading.value && c.events.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.events.isEmpty) {
        return const EmptyState(
            icon: Icons.event_busy, text: 'No upcoming events');
      }
      return RefreshIndicator(
        onRefresh: c.load,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: c.events.length,
          itemBuilder: (_, i) =>
              _EventCard(e: c.events[i], c: c, months: _months),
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
    return PremiumCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gradient date badge
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: AppTheme.brandGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.indigo.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              children: [
                Text('${e.startsAt.day}',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1)),
                Text(months[e.startsAt.month - 1],
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16, height: 1.2)),
                const SizedBox(height: 5),
                Row(children: [
                  Icon(e.isOnline ? Icons.videocam : Icons.location_on,
                      size: 14, color: AppTheme.indigo),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                        e.isOnline
                            ? 'Online event'
                            : '${e.venue ?? ''}, ${e.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppTheme.slate,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
                if (e.description != null) ...[
                  const SizedBox(height: 6),
                  Text(e.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.slate, height: 1.4)),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.people_outline,
                        size: 16, color: AppTheme.slate),
                    const SizedBox(width: 4),
                    Text('${e.goingCount} going',
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.slate,
                            fontWeight: FontWeight.w600)),
                    const Spacer(),
                    _rsvpButton(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rsvpButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => c.rsvp(e),
        borderRadius: BorderRadius.circular(11),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFEEF0FB),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            child: Text('RSVP',
                style: TextStyle(
                    color: AppTheme.indigo, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
