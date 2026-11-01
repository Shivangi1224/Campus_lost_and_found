import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'my_claims_screen.dart';
import 'my_posts_screen.dart';
import 'post_form_screen.dart';
import 'profile_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/claim_providers.dart';

/// The main screen after login: four tabs and a "Report item" button.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _index = 0;

  static const _titles = ['Browse', 'My posts', 'My claims', 'Profile'];

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(pendingCountProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [
          FeedScreen(),
          MyPostsScreen(),
          MyClaimsScreen(),
          ProfileScreen(),
        ],
      ),
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PostFormScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Report item'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.search),
              label: 'Browse'
          ),
          NavigationDestination(
              icon: Badge(
                label: Text('$pending'),
                isLabelVisible: pending > 0,
                child: const Icon(Icons.inventory_2_outlined),
              ),
              label: 'My posts'
          ),
          const NavigationDestination(
              icon: Icon(Icons.assignment_turned_in_outlined),
              label: 'My claims'
          ),
          const NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profile'
          ),
        ],
      ),
    );
  }
}
