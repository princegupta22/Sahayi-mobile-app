import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import '../config/supabase_config.dart';
import '../models/message.dart';

/// Voice notes and documents sent in chat (private `chat-files` bucket).
class ChatFiles {
  static const _bucket = 'chat-files';

  /// Same limit as the bucket in supabase/chat_media.sql.
  static const maxBytes = 16 * 1024 * 1024;

  static const documentExtensions = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv', //
    'jpg', 'jpeg', 'png', 'zip',
  ];

  static String extensionOf(String name) {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// Uploads the file, then creates the message that points to it.
  static Future<void> send({
    required String conversationId,
    required String type,
    required Uint8List bytes,
    required String fileName,
    required String preview,
    int? durationMs,
  }) async {
    final me = supabase.auth.currentUser!.id;
    final ext = extensionOf(fileName);
    final path =
        '$conversationId/$me/${DateTime.now().microsecondsSinceEpoch}.$ext';
    final storage = supabase.storage.from(_bucket);
    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: _contentType(ext)),
    );
    try {
      await supabase.from('messages').insert({
        'conversation_id': conversationId,
        'body': preview,
        'message_type': type,
        'file_path': path,
        'file_name': _safeName(fileName),
        'file_size': bytes.length,
        'duration_ms': ?durationMs,
      });
    } catch (_) {
      // Don't leave an orphaned upload behind.
      await storage.remove([path]).then((_) {}, onError: (_) {});
      rethrow;
    }
  }

  /// The message's file on this phone, downloaded the first time only.
  static Future<File> localCopy(ChatMessage m) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/chat/${m.id}/${_safeName(m.fileName ?? 'file')}',
    );
    if (await file.exists()) return file;
    final bytes = await supabase.storage.from(_bucket).download(m.filePath!);
    await file.parent.create(recursive: true);
    // Write aside and rename, so a half-written file is never reused.
    final part = File('${file.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    return part.rename(file.path);
  }

  /// The name comes from the other person, so it must not contain a path.
  static String _safeName(String name) {
    var safe = name.replaceAll(RegExp(r'[/\\\x00-\x1f]'), '_');
    if (safe.length > 80) safe = safe.substring(safe.length - 80);
    return safe.isEmpty || safe == '.' || safe == '..' ? 'file' : safe;
  }

  static String _contentType(String ext) => switch (ext) {
    'm4a' => 'audio/mp4',
    'pdf' => 'application/pdf',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'txt' => 'text/plain',
    'csv' => 'text/csv',
    'zip' => 'application/zip',
    _ => 'application/octet-stream',
  };
}
