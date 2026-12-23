import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../l10n/strings.dart';
import '../theme/app_colors.dart';
import 'chat_attachments.dart';

/// Message box like WhatsApp: paperclip inside the field, and a button that
/// is "send" while there is text and "hold to record" while it is empty.
/// Release to send the recording, or slide left to cancel it.
class ChatComposer extends StatefulWidget {
  final TextEditingController input;
  final VoidCallback onSendText;
  final VoidCallback onAttach;
  final VoidCallback onRecordStart;
  final void Function(Uint8List bytes, Duration length) onSendVoice;

  /// True while a file is uploading.
  final bool busy;

  const ChatComposer({
    super.key,
    required this.input,
    required this.onSendText,
    required this.onAttach,
    required this.onRecordStart,
    required this.onSendVoice,
    required this.busy,
  });

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  static const _minLength = Duration(seconds: 1);
  static const _maxLength = Duration(minutes: 5);
  static const _cancelSlide = 90.0;

  final _recorder = AudioRecorder();

  /// Non-null from the moment the mic is pressed until the recording ends.
  Future<bool>? _start;
  bool _released = false;
  bool _recording = false;
  double _downX = 0;
  final _clock = Stopwatch();
  Timer? _ticker;

  void _snack(String key) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(S.read(context, key))));
  }

  void _press(PointerDownEvent e) {
    if (_start != null || widget.busy) return;
    _downX = e.position.dx;
    _released = false;
    _start = _begin();
  }

  Future<bool> _begin() async {
    try {
      if (!await _recorder.hasPermission()) {
        if (mounted) _snack('mic_denied');
        return false;
      }
      // Let go already, e.g. while answering the permission dialog.
      if (_released || !mounted) return false;
      widget.onRecordStart();
      final dir = await getTemporaryDirectory();
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 48000,
          numChannels: 1,
        ),
        path: '${dir.path}/voice_${DateTime.now().microsecondsSinceEpoch}.m4a',
      );
      if (!mounted) return false;
      HapticFeedback.mediumImpact();
      _clock
        ..reset()
        ..start();
      _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (_clock.elapsed >= _maxLength) {
          _finish(send: true);
        } else {
          setState(() {});
        }
      });
      setState(() => _recording = true);
      return true;
    } catch (_) {
      if (mounted) _snack('record_failed');
      return false;
    }
  }

  Future<void> _finish({required bool send}) async {
    final start = _start;
    if (start == null || _released) return;
    _released = true;
    try {
      if (!await start) return;
      _ticker?.cancel();
      _clock.stop();
      final length = _clock.elapsed;
      final path = await _recorder.stop();
      if (mounted) setState(() => _recording = false);
      if (path == null) return;
      final file = File(path);
      if (send && length >= _minLength && mounted) {
        widget.onSendVoice(await file.readAsBytes(), length);
      } else if (send && mounted) {
        _snack('hold_to_record');
      }
      await file.delete();
    } catch (_) {
      if (mounted) _snack('record_failed');
    } finally {
      _start = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.busy)
              const LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.leaf,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: ValueListenableBuilder(
                valueListenable: widget.input,
                builder: (context, value, _) {
                  final hasText = value.text.trim().isNotEmpty;
                  return Row(
                    children: [
                      Expanded(
                        child: _recording ? _recordingBar() : _textField(),
                      ),
                      const SizedBox(width: 8),
                      hasText && !_recording ? _sendButton() : _micButton(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recordingBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Text(formatDuration(_clock.elapsed)),
          const Spacer(),
          const Icon(Icons.chevron_left, color: AppColors.textSecondary),
          Flexible(
            child: Text(
              S.of(context, 'slide_to_cancel'),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _textField() {
    OutlineInputBorder border([BorderSide side = BorderSide.none]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: side,
        );
    return TextField(
      controller: widget.input,
      minLines: 1,
      maxLines: 4,
      maxLength: 2000,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => widget.onSendText(),
      decoration: InputDecoration(
        counterText: '',
        hintText: S.of(context, 'type_a_message'),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        suffixIcon: IconButton(
          tooltip: S.of(context, 'attach_document'),
          onPressed: widget.busy ? null : widget.onAttach,
          icon: const Icon(Icons.attach_file_rounded),
        ),
        border: border(),
        enabledBorder: border(),
        focusedBorder: border(
          const BorderSide(color: AppColors.leaf, width: 1.2),
        ),
      ),
    );
  }

  Widget _sendButton() => Material(
    color: AppColors.forest,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: widget.onSendText,
      child: const SizedBox(
        width: 46,
        height: 46,
        child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
      ),
    ),
  );

  // Raw pointer events: a gesture recogniser can drop the release when the
  // permission dialog appears mid-press.
  Widget _micButton() => Listener(
    onPointerDown: _press,
    onPointerMove: (e) {
      if (_downX - e.position.dx > _cancelSlide) _finish(send: false);
    },
    onPointerUp: (_) => _finish(send: true),
    onPointerCancel: (_) => _finish(send: false),
    child: Semantics(
      button: true,
      label: S.of(context, 'hold_to_record'),
      child: CircleAvatar(
        radius: _recording ? 30 : 23,
        backgroundColor: _recording ? Colors.red : AppColors.forest,
        child: const Icon(Icons.mic_rounded, color: Colors.white, size: 22),
      ),
    ),
  );
}
