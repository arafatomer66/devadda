class Skill {
  final String name;
  final String level;
  Skill(this.name, this.level);
  factory Skill.fromJson(Map<String, dynamic> j) =>
      Skill(j['name'] as String? ?? '', j['level'] as String? ?? '');
}

class Profile {
  final String userId;
  final String displayName;
  final String? headline;
  final String? bio;
  final String? city;
  final String? githubUrl;
  final List<String> intents;
  final List<Skill> skills;

  Profile({
    required this.userId,
    required this.displayName,
    this.headline,
    this.bio,
    this.city,
    this.githubUrl,
    this.intents = const [],
    this.skills = const [],
  });

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        userId: j['userId'] as String,
        displayName: j['displayName'] as String? ?? 'Developer',
        headline: j['headline'] as String?,
        bio: j['bio'] as String?,
        city: j['city'] as String?,
        githubUrl: j['githubUrl'] as String?,
        intents: (j['intents'] as List?)?.cast<String>() ?? const [],
        skills: (j['skills'] as List?)
                ?.map((s) => Skill.fromJson(s as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
