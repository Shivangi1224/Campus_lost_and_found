import 'package:flutter/material.dart';
import '../models/post.dart';
import '../utils/format.dart';

// Small coloured label, e.g. LOST / FOUND / Pending

class InfoPill extends StatelessWidget {
  const InfoPill(
    this.text, {
    super.key,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Widget typePill(String type) {
  if (type == 'lost') {
    return InfoPill(
        'Lost',
        background: Colors.red.shade50,
        foreground: Colors.red.shade800
    );
  }
  return InfoPill(
      'Found',
      background: Colors.green.shade50,
      foreground: Colors.green.shade800
  );
}

Widget statusPill(String status) {
  switch (status) {
    case 'resolved':
      return InfoPill(
          'Resolved',
          background: Colors.grey.shade300,
          foreground: Colors.grey.shade900
      );
    case 'accepted':
      return InfoPill('Accepted',
          background: Colors.green.shade50, foreground: Colors.green.shade800);
    case 'rejected':
      return InfoPill('Rejected',
          background: Colors.red.shade50, foreground: Colors.red.shade800);
    case 'pending':
      return InfoPill('Pending',
          background: Colors.orange.shade50,
          foreground: Colors.orange.shade900
      );
    default:
      return InfoPill(
          'Active',
          background: Colors.blue.shade50,
          foreground: Colors.blue.shade800
      );
  }
}

// Empty / error message in the middle of a screen

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}


// Dialogs

/// Cancel / Confirm dialog. Returns true only if the user confirms.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Asks for a short text message. Returns null if cancelled.
Future<String?> askForMessage(
  BuildContext context, {
  required String title,
  required String hint,
  required String confirmLabel,
  String initialText = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _MessageDialog(
      title: title,
      hint: hint,
      confirmLabel: confirmLabel,
      initialText: initialText,
    ),
  );
}

class _MessageDialog extends StatefulWidget {
  const _MessageDialog({
    required this.title,
    required this.hint,
    required this.confirmLabel,
    required this.initialText,
  });

  final String title;
  final String hint;
  final String confirmLabel;
  final String initialText;

  @override
  State<_MessageDialog> createState() => _MessageDialogState();
}

class _MessageDialogState extends State<_MessageDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _controller.text.trim();
    if (text.length < 5) {
      setState(() => _error = 'Please write at least a few words.');
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: widget.hint,
          border: const OutlineInputBorder(),
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

// A post in a list (Browse and My Posts)

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.footer,
  });

  final Post post;
  final VoidCallback onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PostThumb(post: post),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        typePill(post.type),
                        if (post.isResolved) ...[
                          const SizedBox(width: 6),
                          statusPill('resolved'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      post.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${post.category}, ${post.location}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      formatDate(post.date),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (footer != null) ...[
                      const SizedBox(height: 6),
                      footer!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostThumb extends StatelessWidget {
  const _PostThumb({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 72,
      height: 72,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Icon(
        post.isLost ? Icons.search : Icons.inventory_2_outlined,
        size: 32,
        color: Theme.of(context).colorScheme.onSecondaryContainer,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: post.photoUrl.isEmpty
          ? placeholder
          : Image.network(
              post.photoUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => placeholder,
            ),
    );
  }
}
