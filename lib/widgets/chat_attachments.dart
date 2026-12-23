import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import '../l10n/strings.dart';
import '../models/message.dart';
import '../services/chat_files.dart';
import '../theme/app_colors.dart';

String formatDuration(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// One player per chat screen, so only one voice message plays at a time.
class VoicePlayback extends ChangeNotifier {
  final _player = AudioPlayer();
  final _subs = <StreamSubscription<Object?>>[];
  int? messageId;
  bool playing = false;
  bool loading = false;
  Duration position = Duration.zero;
  bool _disposed = false;

  VoicePlayback() {
    _subs.addAll([
      _player.onPositionChanged.listen((p) {
        position = p;
        notifyListeners();
      }),
      _player.onPlayerStateChanged.listen((s) {
        playing = s == PlayerState.playing;
        notifyListeners();
      }),
      _player.onPlayerComplete.listen((_) {
        messageId = null;
        position = Duration.zero;
        notifyListeners();
      }),
    ]);
  }

  Future<void> toggle(ChatMessage m) async {
    if (messageId == m.id) {
      if (loading) return;
      return playing ? _player.pause() : _player.resume();
    }
    await _player.stop();
    messageId = m.id;
    position = Duration.zero;
    loading = true;
    notifyListeners();
    try {
      final file = await ChatFiles.localCopy(m);
      // Another message may have been tapped while this one downloaded.
      if (_disposed || messageId != m.id) return;
      await _player.play(DeviceFileSource(file.path));
    } catch (_) {
      if (messageId == m.id) messageId = null;
      rethrow;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    messageId = null;
    position = Duration.zero;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}

void _showError(BuildContext context, String key) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(S.read(context, key))));
}

/// Play/pause button, progress bar and length.
class VoiceContent extends StatelessWidget {
  final ChatMessage message;
  final bool fromMe;
  final VoicePlayback playback;
  const VoiceContent({
    super.key,
    required this.message,
    required this.fromMe,
    required this.playback,
  });

  @override
  Widget build(BuildContext context) {
    final color = fromMe ? Colors.white : AppColors.forest;
    final total = Duration(milliseconds: message.durationMs ?? 0);
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final active = playback.messageId == message.id;
        final progress = active && total.inMilliseconds > 0
            ? (playback.position.inMilliseconds / total.inMilliseconds).clamp(
                0.0,
                1.0,
              )
            : 0.0;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () async {
                try {
                  await playback.toggle(message);
                } catch (_) {
                  if (context.mounted) _showError(context, 'file_open_failed');
                }
              },
              icon: active && playback.loading
                  ? SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    )
                  : Icon(
                      active && playback.playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: color,
                      size: 30,
                    ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                borderRadius: BorderRadius.circular(4),
                color: color,
                backgroundColor: color.withValues(alpha: 0.25),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatDuration(
                active && playback.position > Duration.zero
                    ? playback.position
                    : total,
              ),
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        );
      },
    );
  }
}

/// File card; tapping downloads it and opens it in a viewer app.
class DocumentContent extends StatefulWidget {
  final ChatMessage message;
  final bool fromMe;
  const DocumentContent({
    super.key,
    required this.message,
    required this.fromMe,
  });

  @override
  State<DocumentContent> createState() => _DocumentContentState();
}

class _DocumentContentState extends State<DocumentContent> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    final name = widget.message.fileName ?? '';
    // Never hand anything outside the allowed list (e.g. an APK) to Android.
    if (!ChatFiles.documentExtensions.contains(ChatFiles.extensionOf(name))) {
      return _showError(context, 'file_type_not_allowed');
    }
    setState(() => _opening = true);
    try {
      final file = await ChatFiles.localCopy(widget.message);
      final result = await OpenFilex.open(file.path);
      if (mounted && result.type != ResultType.done) {
        _showError(
          context,
          result.type == ResultType.noAppToOpen
              ? 'file_no_app'
              : 'file_open_failed',
        );
      }
    } catch (_) {
      if (mounted) _showError(context, 'file_open_failed');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  String _size(int bytes) => bytes < 1024 * 1024
      ? '${(bytes / 1024).ceil()} KB'
      : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final color = widget.fromMe ? Colors.white : AppColors.textPrimary;
    final ext = ChatFiles.extensionOf(m.fileName ?? '').toUpperCase();
    return InkWell(
      onTap: _open,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _opening
                ? SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: color,
                    ),
                  )
                : Icon(Icons.description_rounded, color: color, size: 30),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    m.fileName ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    [
                      if (m.fileSize != null) _size(m.fileSize!),
                      ext,
                    ].join(' · '),
                    style: TextStyle(
                      fontSize: 11,
                      color: color.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
