import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/message.dart';

/// Inbox list, kept fresh by a realtime subscription on `messages`
/// (RLS limits events to conversations the user belongs to).
class ConversationsProvider extends ChangeNotifier {
  List<ConversationSummary> _items = [];
  bool _loading = false;
  Object? _error;
  RealtimeChannel? _channel;
  RealtimeChannel? _blockChannel;
  Set<String> _blockedByMe = {};
  Set<String> _blockedMe = {};

  List<ConversationSummary> get items => _items;
  bool get loading => _loading;
  Object? get error => _error;
  int get unreadTotal => _items.fold(0, (s, c) => s + c.unreadCount);

  bool isBlockedByMe(String userId) => _blockedByMe.contains(userId);
  bool hasBlockedMe(String userId) => _blockedMe.contains(userId);

  Future<void> start() async {
    // Separate channel, so a problem here can't stop inbox updates.
    _blockChannel ??= supabase
        .channel('blocks')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'user_blocks',
          callback: (_) => loadBlocks(),
        )
        .subscribe();
    loadBlocks();
    await load();
    if (_channel != null) return;
    _channel = supabase
        .channel('inbox')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'messages',
          callback: (_) => load(silent: true),
        )
        .subscribe();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final rows = await supabase.rpc('my_conversations') as List;
      _items = rows
          .map((r) => ConversationSummary.fromMap(r as Map<String, dynamic>))
          .toList();
      _error = null;
    } catch (e) {
      if (!silent) _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Keeps the last known state if the server can't be reached; it rejects
  /// blocked messages either way.
  Future<void> loadBlocks() async {
    try {
      final me = supabase.auth.currentUser!.id;
      final rows = await supabase
          .from('user_blocks')
          .select('blocker_id, blocked_id')
          .eq('active', true);
      _blockedByMe = {
        for (final r in rows)
          if (r['blocker_id'] == me) r['blocked_id'] as String,
      };
      _blockedMe = {
        for (final r in rows)
          if (r['blocked_id'] == me) r['blocker_id'] as String,
      };
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setBlocked(String userId, bool blocked) async {
    await supabase.rpc(
      'set_block',
      params: {'other_user': userId, 'block': blocked},
    );
    blocked ? _blockedByMe.add(userId) : _blockedByMe.remove(userId);
    notifyListeners();
  }

  /// Clears the chat for me only; the other person keeps their copy. A new
  /// message brings the chat back, without the old history.
  Future<void> deleteChat(String conversationId) async {
    await supabase.rpc('delete_chat', params: {'cid': conversationId});
    _items = _items.where((c) => c.id != conversationId).toList();
    notifyListeners();
  }

  Future<void> stop() async {
    final ch = _channel;
    _channel = null;
    if (ch != null) await supabase.removeChannel(ch);
    final blocks = _blockChannel;
    _blockChannel = null;
    if (blocks != null) await supabase.removeChannel(blocks);
    _items = [];
    _blockedByMe = {};
    _blockedMe = {};
    notifyListeners();
  }

  @override
  void dispose() {
    final ch = _channel;
    if (ch != null) supabase.removeChannel(ch);
    final blocks = _blockChannel;
    if (blocks != null) supabase.removeChannel(blocks);
    super.dispose();
  }
}
