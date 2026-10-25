import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post.dart';
import '../providers/post_providers.dart';
import '../widgets/common.dart';
import 'post_detail_screen.dart';

/// Browse tab: search + filter all active posts.
class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  String _type = 'all'; // 'all', 'lost' or 'found'
  String _category = 'All';
  String _query = '';

  bool _matches(Post p) {
    if (p.isResolved) return false;
    if (_type != 'all' && p.type != _type) return false;
    if (_category != 'All' && p.category != _category) return false;
    if (_query.isNotEmpty) {
      final text = '${p.title} ${p.description} ${p.location}'.toLowerCase();
      if (!text.contains(_query)) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(allPostsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8), // LTRB = left, top, right, bottom
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by item, detail or place',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('All')),
              ButtonSegment(value: 'lost', label: Text('Lost')),
              ButtonSegment(value: 'found', label: Text('Found')),
            ],
            selected: {_type},
            onSelectionChanged: (selection) =>
                setState(() => _type = selection.first),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final c in ['All', ...postCategories])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: postsAsync.when(
            data: (posts) {
              final filtered = posts.where(_matches).toList();
              if (filtered.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off,
                  message: 'No items match your search.\nTry another filter, or report an item.',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final post = filtered[i];
                  return PostCard(
                    post: post,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(postId: post.id),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(
              icon: Icons.error_outline,
              message: 'Could not load items.\n$e',
            ),
          ),
        ),
      ],
    );
  }
}
