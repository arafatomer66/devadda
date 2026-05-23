class DevEvent {
  final String id;
  final String title;
  final String? description;
  final String city;
  final String? venue;
  final DateTime startsAt;
  final bool isOnline;
  final int goingCount;

  DevEvent({
    required this.id,
    required this.title,
    this.description,
    required this.city,
    this.venue,
    required this.startsAt,
    this.isOnline = false,
    this.goingCount = 0,
  });

  factory DevEvent.fromJson(Map<String, dynamic> j) => DevEvent(
        id: j['id'] as String,
        title: j['title'] as String? ?? 'Event',
        description: j['description'] as String?,
        city: j['city'] as String? ?? '',
        venue: j['venue'] as String?,
        startsAt:
            DateTime.tryParse(j['startsAt'] as String? ?? '') ?? DateTime.now(),
        isOnline: j['isOnline'] as bool? ?? false,
        goingCount: j['goingCount'] as int? ?? 0,
      );
}
