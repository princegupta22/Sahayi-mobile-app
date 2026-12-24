import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/strings.dart';
import '../providers/conversations_provider.dart';

/// Blocks (after asking) or unblocks a contact and reports the result.
Future<void> changeBlock(
  BuildContext context, {
  required String userId,
  required bool block,
}) async {
  final convos = context.read<ConversationsProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final done = S.read(context, block ? 'contact_blocked' : 'contact_unblocked');
  final failed = S.read(context, 'err_block');
  if (block) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(S.read(context, 'block_title')),
        content: Text(S.read(context, 'block_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(S.read(context, 'cancel')),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(S.read(context, 'block')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  try {
    await convos.setBlocked(userId, block);
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}
