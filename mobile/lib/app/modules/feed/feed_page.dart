import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/post.dart';
import 'feed_controller.dart';

class FeedPage extends StatelessWidget {
  FeedPage({super.key});
  final c = Get.put(FeedController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _composer(context),
        icon: const Icon(Icons.edit),
        label: const Text('Post'),
      ),
      body: Obx(() {
        if (c.loading.value && c.posts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.posts.isEmpty) {
          return const Center(child: Text('No posts yet — break the ice 🧊'));
        }
        return RefreshIndicator(
          onRefresh: c.load,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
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
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Share with the community',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: ctl,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText:
                      "What's up? Looking for a collaborator? Show a project…"),
            ),
            const SizedBox(height: 12),
            Obx(() => Wrap(
                  spacing: 8,
                  children: const {
                    'UPDATE': 'Update',
                    'LOOKING_FOR': 'Looking for',
                    'SHOWCASE': 'Showcase',
                  }.entries.map((e) {
                    return ChoiceChip(
                      label: Text(e.value),
                      selected: type.value == e.key,
                      onSelected: (_) => type.value = e.key,
                    );
                  }).toList(),
                )),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => c.post(ctl.text, type.value),
              child: const Text('Publish'),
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
                  radius: 18,
                  backgroundColor: scheme.primaryContainer,
                  child: Text(
                    post.authorName.isNotEmpty
                        ? post.authorName[0].toUpperCase()
                        : '?',
                    style: TextStyle(color: scheme.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.authorName,
                          style:
                              const TextStyle(fontWeight: FontWeight.bold)),
                      if (post.authorHeadline != null)
                        Text(post.authorHeadline!,
                            style: TextStyle(
                                fontSize: 12, color: scheme.outline)),
                    ],
                  ),
                ),
                if (post.type != 'UPDATE')
                  Chip(
                    label: Text(_typeLabel(post.type),
                        style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.body),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  onPressed: () => c.like(post),
                  icon: Icon(
                    post.likedByMe
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: post.likedByMe ? Colors.redAccent : scheme.outline,
                    size: 20,
                  ),
                ),
                Text('${post.likeCount}'),
                const SizedBox(width: 16),
                Icon(Icons.mode_comment_outlined,
                    size: 18, color: scheme.outline),
                const SizedBox(width: 4),
                Text('${post.commentCount}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(String t) => switch (t) {
        'LOOKING_FOR' => 'Looking for',
        'SHOWCASE' => 'Showcase',
        'EVENT' => 'Event',
        _ => t,
      };
}
