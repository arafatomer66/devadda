import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models/post.dart';
import 'feed_controller.dart';

class FeedPage extends StatelessWidget {
  FeedPage({super.key});
  final c = Get.put(FeedController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.brandGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppTheme.indigo.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 6)),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _composer(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.edit, color: Colors.white),
          label: const Text('Post',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ),
      body: Obx(() {
        if (c.loading.value && c.posts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.posts.isEmpty) {
          return const EmptyState(
              icon: Icons.forum_outlined, text: 'No posts yet — break the ice');
        }
        return RefreshIndicator(
          onRefresh: c.load,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            itemCount: c.posts.length,
            itemBuilder: (_, i) => _PostCard(post: c.posts[i], c: c),
          ),
        );
      }),
    );
  }

  void _composer(BuildContext context) {
    final ctl = TextEditingController();
    final type = 'UPDATE'.obs;
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppTheme.line,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Share with the community',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            TextField(
              controller: ctl,
              maxLines: 4,
              autofocus: true,
              decoration: const InputDecoration(
                  hintText:
                      "What's up? Looking for a collaborator? Show a project…"),
            ),
            const SizedBox(height: 14),
            Obx(() => Wrap(
                  spacing: 8,
                  children: const {
                    'UPDATE': '💬 Update',
                    'LOOKING_FOR': '🔍 Looking for',
                    'SHOWCASE': '🚀 Showcase',
                  }.entries.map((e) {
                    final selected = type.value == e.key;
                    return GestureDetector(
                      onTap: () => type.value = e.key,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          gradient:
                              selected ? AppTheme.brandGradient : null,
                          color: selected ? null : const Color(0xFFF1F2F9),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Text(e.value,
                            style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.slate,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ),
                    );
                  }).toList(),
                )),
            const SizedBox(height: 18),
            GradientButton(
              label: 'Publish',
              icon: Icons.send,
              onPressed: () => c.post(ctl.text, type.value),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard({required this.post, required this.c});
  final FeedPost post;
  final FeedController c;

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GradientAvatar(name: post.authorName, radius: 21),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.authorName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14.5)),
                    if (post.authorHeadline != null)
                      Text(post.authorHeadline!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.slate)),
                  ],
                ),
              ),
              if (post.type != 'UPDATE') _typeBadge(post.type),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.body,
              style: const TextStyle(fontSize: 14.5, height: 1.45)),
          const SizedBox(height: 12),
          Row(
            children: [
              _action(
                icon: post.likedByMe
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: post.likedByMe ? AppTheme.coral : AppTheme.slate,
                label: '${post.likeCount}',
                onTap: () => c.like(post),
              ),
              const SizedBox(width: 20),
              _action(
                icon: Icons.mode_comment_outlined,
                color: AppTheme.slate,
                label: '${post.commentCount}',
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ]),
      ),
    );
  }

  Widget _typeBadge(String type) {
    final (label, color) = switch (type) {
      'LOOKING_FOR' => ('Looking for', AppTheme.violet),
      'SHOWCASE' => ('Showcase', AppTheme.indigo),
      'EVENT' => ('Event', AppTheme.coral),
      _ => (type, AppTheme.slate),
    };
    return SoftChip(label, color: color);
  }
}
