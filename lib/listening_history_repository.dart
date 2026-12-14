import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class ListeningHistoryEntry {
  const ListeningHistoryEntry({
    required this.recordingNumber,
    required this.position,
    required this.lastPlayedAt,
    this.duration,
  });

  final int recordingNumber;
  final Duration position;
  final Duration? duration;
  final DateTime lastPlayedAt;

  bool get canContinue =>
      position > Duration.zero && (duration == null || position < duration!);
}

class ListeningHistory {
  ListeningHistory([Iterable<ListeningHistoryEntry> entries = const []])
      : entries = List.unmodifiable(entries);

  final List<ListeningHistoryEntry> entries;

  ListeningHistoryEntry? get lastPlayed =>
      entries.isEmpty ? null : entries.first;
}

abstract interface class ListeningHistoryRepository {
  Future<ListeningHistory> loadHistory();

  Future<ListeningHistory> recordPlayed(int recordingNumber);

  Future<ListeningHistory> saveProgress(
    int recordingNumber,
    Duration position,
    Duration? duration,
  );

  Future<ListeningHistory> clearHistory();
}

class FileListeningHistoryRepository implements ListeningHistoryRepository {
  FileListeningHistoryRepository({Directory? directory})
      : _directory = directory;

  final Directory? _directory;
  Future<void> _queue = Future<void>.value();
  ListeningHistory? _history;

  Future<File> _historyFile() async {
    final directory = _directory ?? await getApplicationSupportDirectory();
    return File('${directory.path}/listening_history.json');
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return result;
  }

  Future<ListeningHistory> _ensureLoaded() async {
    return _history ??= await _readHistory();
  }

  @override
  Future<ListeningHistory> loadHistory() => _enqueue(_ensureLoaded);

  @override
  Future<ListeningHistory> recordPlayed(int recordingNumber) =>
      _enqueue(() async {
        _validateRecordingNumber(recordingNumber);
        final current = await _ensureLoaded();
        final entries = {
          for (final entry in current.entries) entry.recordingNumber: entry,
        };
        final previous = entries[recordingNumber];
        entries[recordingNumber] = ListeningHistoryEntry(
          recordingNumber: recordingNumber,
          position: previous?.position ?? Duration.zero,
          duration: previous?.duration,
          lastPlayedAt: DateTime.now(),
        );
        return _save(ListeningHistory(entries.values));
      });

  @override
  Future<ListeningHistory> saveProgress(
    int recordingNumber,
    Duration position,
    Duration? duration,
  ) =>
      _enqueue(() async {
        _validateRecordingNumber(recordingNumber);
        final current = await _ensureLoaded();
        final entries = {
          for (final entry in current.entries) entry.recordingNumber: entry,
        };
        final previous = entries[recordingNumber];
        entries[recordingNumber] = ListeningHistoryEntry(
          recordingNumber: recordingNumber,
          position: position.isNegative ? Duration.zero : position,
          duration: duration,
          lastPlayedAt: previous?.lastPlayedAt ?? DateTime.now(),
        );
        return _save(ListeningHistory(entries.values));
      });

  @override
  Future<ListeningHistory> clearHistory() => _enqueue(
        () => _save(ListeningHistory()),
      );

  Future<ListeningHistory> _readHistory() async {
    final file = await _historyFile();
    if (!await file.exists()) return ListeningHistory();

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map<String, dynamic> || decoded['entries'] is! List) {
      throw const FormatException('Listening history data is invalid.');
    }

    final entries = <ListeningHistoryEntry>[];
    final seenRecordings = <int>{};
    for (final item in decoded['entries'] as List) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Listening history entry is invalid.');
      }

      final recordingNumber = item['recordingNumber'];
      final positionMilliseconds = item['positionMilliseconds'];
      final durationMilliseconds = item['durationMilliseconds'];
      final lastPlayedAt = item['lastPlayedAt'];
      if (recordingNumber is! int ||
          recordingNumber < 1 ||
          !seenRecordings.add(recordingNumber) ||
          positionMilliseconds is! int ||
          positionMilliseconds < 0 ||
          (durationMilliseconds != null &&
              (durationMilliseconds is! int || durationMilliseconds < 0)) ||
          lastPlayedAt is! String) {
        throw const FormatException('Listening history entry is invalid.');
      }

      final playedAt = DateTime.tryParse(lastPlayedAt);
      if (playedAt == null) {
        throw const FormatException('Listening history date is invalid.');
      }
      entries.add(
        ListeningHistoryEntry(
          recordingNumber: recordingNumber,
          position: Duration(milliseconds: positionMilliseconds),
          duration: durationMilliseconds == null
              ? null
              : Duration(milliseconds: durationMilliseconds),
          lastPlayedAt: playedAt,
        ),
      );
    }

    return _orderedHistory(entries);
  }

  Future<ListeningHistory> _save(ListeningHistory history) async {
    final ordered = _orderedHistory(history.entries);
    final file = await _historyFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(
      jsonEncode({
        'entries': [
          for (final entry in ordered.entries)
            {
              'recordingNumber': entry.recordingNumber,
              'positionMilliseconds': entry.position.inMilliseconds,
              'durationMilliseconds': entry.duration?.inMilliseconds,
              'lastPlayedAt': entry.lastPlayedAt.toIso8601String(),
            },
        ],
      }),
      flush: true,
    );
    _history = ordered;
    return ordered;
  }

  ListeningHistory _orderedHistory(Iterable<ListeningHistoryEntry> entries) {
    final orderedEntries = entries.toList()
      ..sort((a, b) => b.lastPlayedAt.compareTo(a.lastPlayedAt));
    return ListeningHistory(orderedEntries);
  }

  void _validateRecordingNumber(int recordingNumber) {
    if (recordingNumber < 1) {
      throw ArgumentError.value(
        recordingNumber,
        'recordingNumber',
        'Recording number must be positive.',
      );
    }
  }
}
