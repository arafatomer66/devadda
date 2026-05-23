class FeedPost {
  final String id;
  final String body;
  final String type;
  final String authorName;
  final String? authorHeadline;
  final String? authorAvatar;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;

  FeedPost({
    required this.id,
    required this.body,
    required this.type,
    required this.authorName,
    this.authorHeadline,
    this.authorAvatar,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
  });

  factory FeedPost.fromJson(Map<String, dynamic> j) {
    final author = (j['author'] as Map?) ?? {};
    return FeedPost(
      id: j['id'] as String,
      body: j['body'] as String? ?? '',
      type: j['type'] as String? ?? 'UPDATE',
      authorName: author['displayName'] as String? ?? 'Developer',
      authorHeadline: author['headline'] as String?,
      authorAvatar: author['avatarUrl'] as String?,
      likeCount: j['likeCount'] as int? ?? 0,
      commentCount: j['commentCount'] as int? ?? 0,
      likedByMe: j['likedByMe'] as bool? ?? false,
    );
  }
}
