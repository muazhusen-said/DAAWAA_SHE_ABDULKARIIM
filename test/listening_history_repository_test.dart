import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:daawaa_she_abdulkariim/listening_history_repository.dart';

void main() {
  test('history and playback position persist and can be cleared', () async {
    final directory = await Directory.systemTemp.createTemp(
      'daawaa-history-test-',
    );
    addTearDown(() => directory.delete(recursive: true));

    final repository = FileListeningHistoryRepository(directory: directory);
    await repository.recordPlayed(1);
    await repository.saveProgress(
      1,
      const Duration(seconds: 80),
      const Duration(seconds: 120),
    );
    await repository.recordPlayed(2);

    final reopenedRepository = FileListeningHistoryRepository(
      directory: directory,
    );
    final history = await reopenedRepository.loadHistory();
    expect(history.lastPlayed?.recordingNumber, 2);

    final resumedRecording = history.entries.singleWhere(
      (entry) => entry.recordingNumber == 1,
    );
    expect(resumedRecording.position, const Duration(seconds: 80));
    expect(resumedRecording.canContinue, isTrue);

    await reopenedRepository.clearHistory();
    expect((await reopenedRepository.loadHistory()).entries, isEmpty);
  });
}
