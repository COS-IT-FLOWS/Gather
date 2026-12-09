import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gather/components/audio_recorder.dart';
import 'package:record/record.dart';

class FakeAudioRecorder extends Fake implements AudioRecorder {
  bool permissionGranted = true;
  bool disposed = false;

  @override
  Future<bool> hasPermission({bool request = true}) async => permissionGranted;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {}

  @override
  Future<String?> stop() async => null;

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

void main() {
  late FakeAudioRecorder fakeRecord;

  setUp(() {
    fakeRecord = FakeAudioRecorder();
  });

  testWidgets('VoiceRecorder displays correctly and handles recording',
      (WidgetTester tester) async {
    String savedFilePath = '';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: VoiceRecorder(
              recorder: fakeRecord,
              onSavedAudioFilePath: (path) {
                savedFilePath = path;
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Record Voice Clip'), findsOneWidget);

    await tester.tap(find.text('Record Voice Clip'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Press and hold the mic button to record audio'),
        findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsOneWidget);

    await tester.longPress(find.byIcon(Icons.mic_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(savedFilePath.isNotEmpty, false);
  });

  testWidgets('VoiceRecorder shows Flushbar when no file is present',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VoiceRecorder(
            recorder: fakeRecord,
            onSavedAudioFilePath: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();

    expect(find.text('The recorded file was not found. Please try again.'),
        findsOneWidget);
  });
}
