import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/claim.dart';
import '../providers/claim_providers.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'post_detail_screen.dart';

/// My claims tab: claims that I sent. While pending I can edit or withdraw them.
class MyClaimsScreen extends ConsumerWidget {
  const MyClaimsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimsAsync = ref.watch(myClaimsProvider);

    return claimsAsync.when(
      data: (claims) {
        if (claims.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_turned_in_outlined,
            message: 'You have not claimed anything yet.\nOpen an item in Browse and send a claim.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: claims.length,
          itemBuilder: (context, i) => _ClaimTile(claim: claims[i]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        message: 'Could not load your claims.\n$e',
      ),
    );
  }
}

class _ClaimTile extends ConsumerWidget {
  const _ClaimTile({required this.claim});

  final Claim claim;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = await askForMessage(
      context,
      title: 'Edit your claim',
      hint: 'Describe how you can prove it',
      confirmLabel: 'Save changes',
      initialText: claim.message,
    );
    if (text == null) return;
    await ref.read(claimActionsProvider).updateMessage(claim.id, text);
    messenger.showSnackBar(const SnackBar(content: Text('Claim updated')));
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDialog(
      context,
      title: 'Withdraw this claim?',
      message: 'The owner will no longer see it.',
      confirmLabel: 'Withdraw',
    );
    if (!ok) return;
    await ref.read(claimActionsProvider).withdraw(claim.id);
    messenger.showSnackBar(const SnackBar(content: Text('Claim withdrawn')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PostDetailScreen(postId: claim.postId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      claim.postTitle,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  statusPill(claim.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(claim.message, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                'Sent ${formatDate(claim.createdAt)}',
                style: theme.textTheme.bodySmall,
              ),
              if (claim.isPending) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _edit(context, ref),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                    TextButton.icon(
                      onPressed: () => _withdraw(context, ref),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Withdraw'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
