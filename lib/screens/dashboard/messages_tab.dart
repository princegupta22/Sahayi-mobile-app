import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_language.dart';
import '../../l10n/strings.dart';
import '../../models/message.dart';
import '../../providers/conversations_provider.dart';
import '../../providers/worker_directory.dart';
import '../../services/app_errors.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/time_format.dart';
import '../../widgets/block_actions.dart';
import '../../widgets/worker_avatar.dart';
import 'chat_screen.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setQuery(String value) =>
      setState(() => _query = value.trim().toLowerCase());

  @override
  Widget build(BuildContext context) {
    final convos = context.watch<ConversationsProvider>();

    Widget body;
    if (convos.loading && convos.items.isEmpty) {
      body = const Center(
        child: CircularProgressIndicator(color: AppColors.leaf),
      );
    } else if (convos.error != null && convos.items.isEmpty) {
      body = _Message(
        icon: Icons.wifi_off_rounded,
        title: S.of(context, errorKeyFor(convos.error!)),
        action: TextButton(
          onPressed: convos.load,
          child: Text(S.of(context, 'retry')),
        ),
      );
    } else if (convos.items.isEmpty) {
      body = _Message(
        icon: Icons.chat_bubble_outline_rounded,
        title: S.of(context, 'no_conversations'),
        subtitle: S.of(context, 'no_conversations_hint'),
      );
    } else {
      // Matches the person's name or the last message shown on the tile.
      final matches = convos.items
          .where(
            (c) =>
                c.otherName.toLowerCase().contains(_query) ||
                c.lastMessage.toLowerCase().contains(_query),
          )
          .toList();
      body = RefreshIndicator(
        color: AppColors.leaf,
        onRefresh: convos.load,
        child: matches.isEmpty
            ? _Message(
                icon: Icons.search_off_rounded,
                title: S.of(context, 'no_chats_match'),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: matches.length,
                separatorBuilder: (_, i) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _ConversationTile(
                  key: ValueKey(matches[i].id),
                  item: matches[i],
                ),
              ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Text(
            S.of(context, 'messages'),
            style: const TextStyle(
              fontFamily: AppTheme.headingFont,
              fontSize: AppTheme.headingSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (convos.items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: TextField(
              controller: _search,
              onChanged: _setQuery,
              textInputAction: TextInputAction.search,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                hintText: S.of(context, 'search_chats'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        tooltip: S.of(context, 'close'),
                        onPressed: () {
                          _search.clear();
                          _setQuery('');
                        },
                      ),
              ),
            ),
          ),
        Expanded(child: body),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;
  const _Message({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.divider),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: AppTheme.subheadingSize,
                ),
              ),
            ],
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationSummary item;
  const _ConversationTile({super.key, required this.item});

  Future<void> _confirmDelete(BuildContext context) async {
    final convos = context.read<ConversationsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final deleted = S.read(context, 'chat_deleted');
    final failed = S.read(context, 'err_delete_chat');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(S.read(context, 'delete_chat_title')),
        content: Text(S.read(context, 'delete_chat_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(S.read(context, 'cancel')),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(S.read(context, 'delete_chat')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await convos.deleteChat(item.id);
      messenger.showSnackBar(SnackBar(content: Text(deleted)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final designation = context
        .watch<WorkerDirectory>()
        .byUserId(item.otherUserId)
        ?.serviceLabel(context.watch<LanguageProvider>().language);
    final blockedByMe = context.watch<ConversationsProvider>().isBlockedByMe(
      item.otherUserId,
    );
    return GestureDetector(
      onLongPress: () => _confirmDelete(context),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: item.id,
            otherUserId: item.otherUserId,
            otherName: item.otherName,
            otherAvatarUrl: item.otherAvatarUrl,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B2420).withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            UserAvatar(
              name: item.otherName,
              photoUrl: item.otherAvatarUrl,
              seed: item.otherUserId.hashCode.abs(),
              size: 52,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.otherName.isEmpty ? '—' : item.otherName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (designation != null)
                    Text(
                      designation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.leaf,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    item.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: item.unread
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: item.unread
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatInboxTime(
                    item.lastMessageAt,
                    context.watch<LanguageProvider>().language,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: item.unread
                        ? AppColors.forest
                        : AppColors.textSecondary,
                    fontWeight: item.unread ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 6),
                if (item.unread)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${item.unreadCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 18),
              ],
            ),
            PopupMenuButton<void>(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
              ),
              padding: EdgeInsets.zero,
              itemBuilder: (_) => [
                PopupMenuItem<void>(
                  onTap: () => changeBlock(
                    context,
                    userId: item.otherUserId,
                    block: !blockedByMe,
                  ),
                  child: Text(
                    S.read(context, blockedByMe ? 'unblock' : 'block'),
                  ),
                ),
                PopupMenuItem<void>(
                  onTap: () => _confirmDelete(context),
                  child: Text(S.read(context, 'delete_chat')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
