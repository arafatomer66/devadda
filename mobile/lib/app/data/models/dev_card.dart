/// A developer as shown in Discover / connection lists.
class DevCard {
  final String userId;
  final String displayName;
  final String? headline;
  final String? avatarUrl;
  final String? city;
  final List<String> intents;
  final List<String> skills;

  DevCard({
    required this.userId,
    required this.displayName,
    this.headline,
    this.avatarUrl,
    this.city,
    this.intents = const [],
    this.skills = const [],
  });

  factory DevCard.fromJson(Map<String, dynamic> j) => DevCard(
        userId: j['userId'] as String,
        displayName: j['displayName'] as String? ?? 'Developer',
        headline: j['headline'] as String?,
        avatarUrl: j['avatarUrl'] as String?,
        city: j['city'] as String?,
        intents: (j['intents'] as List?)?.cast<String>() ?? const [],
        skills: (j['skills'] as List?)?.cast<String>() ?? const [],
      );
}
