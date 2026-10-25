import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/claim.dart';
import '../models/post.dart';
import '../providers/claim_providers.dart';
import '../providers/post_providers.dart';
import '../widgets/common.dart';
import 'post_detail_screen.dart';

/// My posts tab: everything I reported, with how many claims each has.
class MyPostsScreen extends ConsumerWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(myPostsProvider);

    return postsAsync.when(
      data: (posts) {
        if (posts.isEmpty) {
          return const EmptyState(
            icon: Icons.inventory_2_outlined,
            message: 'You have not reported anything yet.\nTap "Report item" to add one.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 88),
          itemCount: posts.length,
          itemBuilder: (context, i) => _MyPostTile(post: posts[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load your posts.\n$e',
      ),
    );
  }
}

class _MyPostTile extends ConsumerWidget {
  const _MyPostTile({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claims = ref.watch(claimsForPostProvider(post.id)).maybeWhen(
          data: (c) => c,
          orElse: () => <Claim>[],
        );
    final pending = claims.where((c) => c.isPending).length;
    final theme = Theme.of(context);

    return PostCard(
      post: post,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PostDetailScreen(postId: post.id)),
      ),
      footer: Row(
        children: [
          Icon(Icons.inbox_outlined, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            claims.isEmpty
                ? 'No claims yet'
                : '${claims.length} claim${claims.length == 1 ? '' : 's'}, $pending pending',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
