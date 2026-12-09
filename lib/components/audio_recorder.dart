import 'dart:io';

import 'package:another_flushbar/flushbar.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:gather/theme/app_theme.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceRecorder extends StatefulWidget {
  final Function(String) onSavedAudioFilePath;
  final AudioRecorder? recorder;
  VoiceRecorder({required this.onSavedAudioFilePath, this.recorder});

  @override
  State<VoiceRecorder> createState() => _VoiceRecorderState();
}

class _VoiceRecorderState extends State<VoiceRecorder> {
  AudioRecorder? _record;
  AudioPlayer? _audioPlayer;

  bool _isRecording = false;
  bool showSaveDiscardButtons = false;
  bool _isPlaying = false;
  String _recordedFilePath = '';
  String savedAudioFilePath = '';

  AudioRecorder _getRecorder() => _record ??= (widget.recorder ?? AudioRecorder());

  AudioPlayer _getAudioPlayer() {
    if (_audioPlayer != null) return _audioPlayer!;
    final player = AudioPlayer();
    player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() => _isPlaying = false);
      }
    });
    _audioPlayer = player;
    return player;
  }

  @override
  void initState() {
    super.initState();
    _record = widget.recorder;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 52),
              foregroundColor: GatherTheme.primary,
              backgroundColor: savedAudioFilePath.isNotEmpty
                  ? GatherTheme.primarySoft
                  : Colors.white,
              side: BorderSide(
                color: savedAudioFilePath.isNotEmpty
                    ? GatherTheme.primary
                    : GatherTheme.border,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _openRecorderDialog,
            icon: Icon(
              savedAudioFilePath.isNotEmpty
                  ? Icons.mic_rounded
                  : Icons.mic_none_rounded,
            ),
            label: Text(
              savedAudioFilePath.isNotEmpty
                  ? 'Re-record Voice Clip'
                  : 'Record Voice Clip',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 52,
          width: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: savedAudioFilePath.isNotEmpty
                  ? GatherTheme.primary
                  : GatherTheme.background,
              foregroundColor: savedAudioFilePath.isNotEmpty
                  ? Colors.white
                  : GatherTheme.textSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: savedAudioFilePath.isNotEmpty
                      ? GatherTheme.primary
                      : GatherTheme.border,
                ),
              ),
            ),
            onPressed: _playRecording,
            child: Icon(
              _isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
              size: 26,
            ),
          ),
        ),
      ],
    );
  }

  Future<Directory> _getSafeDocumentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      return Directory.systemTemp;
    }
  }

  void _openRecorderDialog() {
    setState(() {
      showSaveDiscardButtons = false;
      _isRecording = false;
    });

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            return AlertDialog(
              backgroundColor: GatherTheme.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              contentPadding: const EdgeInsets.all(24),
              content: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Press and hold the mic button to record audio',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTapDown: (details) async {
                      if (await _getRecorder().hasPermission()) {
                        setDialogState(() {
                          _isRecording = true;
                        });
                        final directory = await _getSafeDocumentsDirectory();
                        _recordedFilePath = '${directory.path}/tempFile.m4a';
                        await _getRecorder().start(
                          const RecordConfig(),
                          path: _recordedFilePath,
                        );
                      }
                    },
                    onTapUp: (details) async {
                      if (_isRecording) {
                        await _getRecorder().stop();
                        setDialogState(() {
                          _isRecording = false;
                          showSaveDiscardButtons = true;
                        });
                      }
                    },
                    onTapCancel: () async {
                      if (_isRecording) {
                        await _getRecorder().stop();
                        setDialogState(() {
                          _isRecording = false;
                          showSaveDiscardButtons = true;
                        });
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(_isRecording ? 18 : 8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isRecording
                            ? GatherTheme.secondary.withValues(alpha: 0.25)
                            : Colors.transparent,
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(88, 88),
                          shape: const CircleBorder(),
                          backgroundColor: _isRecording
                              ? GatherTheme.error
                              : GatherTheme.primary,
                        ),
                        onPressed: () {},
                        child: const Icon(
                          Icons.mic_rounded,
                          size: 46,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (showSaveDiscardButtons) ...[
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          key: const Key('discard'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white24,
                            foregroundColor: Colors.white,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(14),
                          ),
                          onPressed: () async {
                            if (_recordedFilePath.isNotEmpty &&
                                await File(_recordedFilePath).exists()) {
                              await File(_recordedFilePath).delete();
                            }
                            if (mounted) {
                              setState(() {
                                savedAudioFilePath = '';
                              });
                            }
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                          },
                          child: const Icon(Icons.close),
                        ),
                        ElevatedButton(
                          key: const Key('save'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GatherTheme.success,
                            foregroundColor: Colors.white,
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(14),
                          ),
                          onPressed: () async {
                            final DateTime now = DateTime.now();
                            final directory = await _getSafeDocumentsDirectory();
                            final String saveFilePath =
                                '${directory.path}/${now.year}${now.month}${now.day}_${now.hour}${now.minute}${now.second}.m4a';
                            if (_recordedFilePath.isNotEmpty &&
                                await File(_recordedFilePath).exists()) {
                              await File(_recordedFilePath).copy(saveFilePath);
                              await File(_recordedFilePath).delete();
                              if (mounted) {
                                setState(() {
                                  savedAudioFilePath = saveFilePath;
                                });
                              }
                              widget.onSavedAudioFilePath(savedAudioFilePath);
                            }
                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                          },
                          child: const Icon(Icons.check),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _playRecording() async {
    if (savedAudioFilePath.isNotEmpty) {
      final player = _getAudioPlayer();
      if (_isPlaying) {
        await player.stop();
        if (mounted) setState(() => _isPlaying = false);
      } else {
        setState(() => _isPlaying = true);
        await player.play(DeviceFileSource(savedAudioFilePath));
      }
    } else {
      Flushbar(
        message: 'The recorded file was not found. Please try again.',
        duration: const Duration(seconds: 3),
        borderRadius: BorderRadius.circular(12),
        margin: const EdgeInsets.all(12),
      ).show(context);
    }
  }

  @override
  void dispose() {
    _record?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }
}
