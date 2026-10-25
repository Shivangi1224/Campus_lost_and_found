import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_providers.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Profile tab: who I am, and log out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final name = userLabel(user);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(
                fontSize: 36,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(child: Text(name, style: theme.textTheme.headlineSmall)),
        const SizedBox(height: 4),
        Center(
          child: Text(user?.email ?? '', style: theme.textTheme.bodyMedium),
        ),
        const SizedBox(height: 40),
        OutlinedButton.icon(
          onPressed: () async {
            final ok = await confirmDialog(
              context,
              title: 'Log out?',
              message: 'You will need to log in again to use the app.',
              confirmLabel: 'Log out',
            );
            if (!ok) return;
            await ref.read(authRepositoryProvider).logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
      ],
    );
  }
}
