import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/claim.dart';
import '../models/post.dart';
import '../providers/auth_providers.dart';
import '../providers/claim_providers.dart';
import '../providers/post_providers.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'post_form_screen.dart';

/// Shows one post. Visitors can send a claim; the owner can edit, resolve,
/// delete, and review the claims received.
class PostDetailScreen extends ConsumerWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postByIdProvider(postId));

    return postAsync.when(
      data: (post) {
        if (post == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Item details')),
            body: const EmptyState(
              icon: Icons.search_off,
              message: 'This post no longer exists.',
            ),
          );
        }
        return _DetailView(post: post);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Item details')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Item details')),
        body: EmptyState(
          icon: Icons.error_outline,
          message: 'Could not load this post.\n$e',
        ),
      ),
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.post});

  final Post post;

  Future<void> _onMenu(BuildContext context, WidgetRef ref, String value) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    switch (value) {
      case 'edit':
        navigator.push(
          MaterialPageRoute(builder: (_) => PostFormScreen(existing: post)),
        );
        break;
      case 'resolve':
        await ref.read(postActionsProvider).markResolved(post.id);
        messenger.showSnackBar(
          const SnackBar(content: Text('Marked as resolved')),
        );
        break;
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: 'Delete this post?',
          message: 'It will be removed from the feed. This cannot be undone.',
          confirmLabel: 'Delete',
        );
        if (!ok) return;
        await ref.read(postActionsProvider).delete(post.id);
        navigator.pop();
        messenger.showSnackBar(const SnackBar(content: Text('Post deleted')));
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isOwner = user != null && user.uid == post.ownerId;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item details'),
        actions: [
          if (isOwner)
            PopupMenuButton<String>(
              onSelected: (value) => _onMenu(context, ref, value),
              itemBuilder: (context) => [
                const PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                if (!post.isResolved)
                  const PopupMenuItem<String>(
                    value: 'resolve',
                    child: Text('Mark as resolved'),
                  ),
                const PopupMenuItem<String>(
                    value: 'delete', child: Text('Delete')),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (post.photoUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  post.photoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => Container(
                    color: theme.colorScheme.secondaryContainer,
                    child: const Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              typePill(post.type),
              statusPill(post.status),
              InfoPill(
                post.category,
                background: theme.colorScheme.secondaryContainer,
                foreground: theme.colorScheme.onSecondaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(post.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(post.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.place_outlined, text: post.location),
          _InfoRow(
            icon: Icons.event_outlined,
            text: '${post.isLost ? 'Lost' : 'Found'} on ${formatDate(post.date)}',
          ),
          _InfoRow(
            icon: Icons.person_outline,
            text: 'Posted by ${post.ownerName}',
          ),
          const Divider(height: 32),
          if (isOwner) _OwnerClaims(post: post) else _ClaimSection(post: post),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _ClaimSection extends ConsumerWidget {
  const _ClaimSection({required this.post});

  final Post post;

  Future<void> _claim(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final message = await askForMessage(
      context,
      title: post.isLost ? 'Tell the owner what you found' : 'Prove this item is yours',
      hint: post.isLost
          ? 'Where did you find it? Where can you meet?'
          : 'Describe a detail only the owner would know',
      confirmLabel: 'Send claim',
    );
    if (message == null) return;

    await ref.read(claimActionsProvider).create(Claim(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          postId: post.id,
          postTitle: post.title,
          claimantId: user.uid,
          claimantName: userLabel(user),
          message: message,
          status: 'pending',
          createdAt: DateTime.now(),
        ));
    messenger.showSnackBar(
      const SnackBar(content: Text('Claim sent to the owner')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final myClaims = ref.watch(myClaimsProvider).maybeWhen(
          data: (c) => c,
          orElse: () => <Claim>[],
        );

    Claim? existing;
    for (final c in myClaims) {
      if (c.postId == post.id) {
        existing = c;
        break;
      }
    }

    if (post.isResolved) {
      return const _Notice(
        icon: Icons.check_circle_outline,
        text: 'This item has been marked as resolved.',
      );
    }

    if (existing != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Your claim', style: theme.textTheme.titleMedium),
              const SizedBox(width: 8),
              statusPill(existing.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(existing.message),
          const SizedBox(height: 8),
          Text(
            'You can edit or withdraw it from the My claims tab.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      );
    }

    return FilledButton.icon(
      onPressed: () => _claim(context, ref),
      icon: Icon(post.isLost
          ? Icons.visibility_outlined
          : Icons.check_circle_outline),
      label: Text(post.isLost ? 'I found this item' : 'This is mine'),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}

// Owner view: the claims received, with Accept / Reject.

class _OwnerClaims extends ConsumerWidget {
  const _OwnerClaims({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimsAsync = ref.watch(claimsForPostProvider(post.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Claims received', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        claimsAsync.when(
          data: (claims) {
            if (claims.isEmpty) {
              return const Text('No claims yet. They will show up here.');
            }
            return Column(
              children: [
                for (final c in claims) _ClaimReviewCard(claim: c),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Could not load claims: $e'),
        ),
      ],
    );
  }
}

class _ClaimReviewCard extends ConsumerWidget {
  const _ClaimReviewCard({required this.claim});

  final Claim claim;

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    String status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(claimActionsProvider).setStatus(claim.id, status);
    messenger.showSnackBar(
      SnackBar(
        content: Text(status == 'accepted'
            ? 'Claim accepted. Arrange a time and place to meet.'
            : 'Claim rejected'),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final initial = claim.claimantName.isEmpty
        ? '?'
        : claim.claimantName[0].toUpperCase();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 14, child: Text(initial)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    claim.claimantName,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                statusPill(claim.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(claim.message),
            const SizedBox(height: 4),
            Text(formatDate(claim.createdAt), style: theme.textTheme.bodySmall),
            if (claim.isPending) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => _decide(context, ref, 'rejected'),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _decide(context, ref, 'accepted'),
                    child: const Text('Accept'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
