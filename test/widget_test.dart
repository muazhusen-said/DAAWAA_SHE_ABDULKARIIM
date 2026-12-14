// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/widgets.dart'
    show AssetImage, BoxFit, Image, Size, SizedBox, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show NavigationBar;

import 'package:daawaa_she_abdulkariim/app.dart';
import 'package:daawaa_she_abdulkariim/favorites_repository.dart';
import 'package:daawaa_she_abdulkariim/listening_history_repository.dart';
import 'package:daawaa_she_abdulkariim/locale_preferences_repository.dart';

Future<String> _testAppVersion() async => '1.0.0+1';

void main() {
  testWidgets('library browses unclassified recordings in order', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DAWAA'), findsOneWidget);
    expect(find.text('SHE ABDULKARIIM'), findsOneWidget);
    expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);
    expect(
      find.text('Take a moment to listen to beneficial Islamic teachings.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('sheikh-portrait')), findsOneWidget);
    final logo = tester.widget<Image>(
      find.byKey(const ValueKey('crescent-star-logo')),
    );
    expect((logo.image as AssetImage).assetName,
        'assets/images/crescent_star.png');
    final background = tester.widget<Image>(
      find.byKey(const ValueKey('sheikh-portrait')),
    );
    expect((background.image as AssetImage).assetName,
        'assets/images/sheikh_abdulkariim.webp');
    expect(background.fit, BoxFit.cover);

    await tester.ensureVisible(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open audio library'));
    await tester.pumpAndSettle();

    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Categories'), findsNothing);
    await tester.tap(find.text('All recordings'));
    await tester.pumpAndSettle();

    expect(find.text('27 recordings, ordered by filename.'), findsOneWidget);
    expect(find.text('Recording 1'), findsOneWidget);
    expect(find.text('Recording 4'), findsOneWidget);
  });

  testWidgets('recording search filters results and shows an empty state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All recordings'));
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('recording-search'));
    await tester.enterText(searchField, '01');
    await tester.pumpAndSettle();
    expect(find.text('Recording 1'), findsOneWidget);
    expect(find.text('Recording 2'), findsNothing);

    await tester.enterText(searchField, 'not a recording');
    await tester.pumpAndSettle();
    expect(find.text('No recordings match your search.'), findsOneWidget);
  });

  testWidgets('home and library fit a narrow device width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All recordings'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('favorites can be added, browsed, and removed', (
    WidgetTester tester,
  ) async {
    final favoritesRepository = _MemoryFavoritesRepository();
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: favoritesRepository,
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open audio library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All recordings'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add Recording 1 to favorites'));
    await tester.pumpAndSettle();
    expect(favoritesRepository.recordingNumbers, contains(1));
    expect(find.byTooltip('Remove Recording 1 from favorites'), findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Recording 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove Recording 1 from favorites'));
    await tester.pumpAndSettle();
    expect(favoritesRepository.recordingNumbers, isEmpty);
    expect(find.text('No favorites yet'), findsOneWidget);
  });

  testWidgets('history shows last-played and can clear saved progress', (
    WidgetTester tester,
  ) async {
    final historyRepository = _MemoryListeningHistoryRepository(
      ListeningHistory([
        ListeningHistoryEntry(
          recordingNumber: 1,
          position: const Duration(minutes: 1),
          duration: const Duration(minutes: 5),
          lastPlayedAt: DateTime(2026, 12, 1),
        ),
        ListeningHistoryEntry(
          recordingNumber: 2,
          position: const Duration(minutes: 3),
          duration: const Duration(minutes: 3),
          lastPlayedAt: DateTime(2026, 12, 2),
        ),
      ]),
    );
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: historyRepository,
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('Recording 2'), findsOneWidget);
    expect(find.text('Continue Recording 1'), findsOneWidget);
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();

    expect(historyRepository.history.entries, isEmpty);
    expect(find.text('No listening history yet'), findsOneWidget);
  });

  testWidgets('language selection localizes and survives app restart', (
    WidgetTester tester,
  ) async {
    final localePreferences = _MemoryLocalePreferencesRepository();
    final favoritesRepository = _MemoryFavoritesRepository();
    final historyRepository = _MemoryListeningHistoryRepository();
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: favoritesRepository,
        listeningHistoryRepository: historyRepository,
        localePreferencesRepository: localePreferences,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SHE ABDULKARIIM'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('አማርኛ'));
    await tester.pumpAndSettle();

    expect(localePreferences.languageCode, 'am');
    await tester.tap(find.text('መነሻ'));
    await tester.pumpAndSettle();
    expect(
      find.text('ጠቃሚ የእስልምና ትምህርቶችን ለማዳመጥ ጊዜ ይመድቡ።'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: favoritesRepository,
        listeningHistoryRepository: historyRepository,
        localePreferencesRepository: localePreferences,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('ጠቃሚ የእስልምና ትምህርቶችን ለማዳመጥ ጊዜ ይመድቡ።'),
      findsOneWidget,
    );
  });

  testWidgets('settings pages show configured information and confirm exit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    for (final destination in [
      'Home',
      'Library',
      'Favorites',
      'History',
      'Settings',
    ]) {
      expect(find.text(destination), findsOneWidget);
    }

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('DAAWAA SHE ABDULKARIIM'), findsOneWidget);
    expect(find.text('Version 1.0.0+1'), findsOneWidget);

    await tester.tap(find.text('Developer'));
    await tester.pumpAndSettle();
    expect(
      find.text('Muaz Husen'),
      findsOneWidget,
    );
    expect(find.text('Mobile App and Full-Stack Developer'), findsOneWidget);
    expect(
      find.text('BSc Information System at Haramaya University'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('developer-profile-photo')),
      findsOneWidget,
    );
    final navigationBarTop = tester.getRect(find.byType(NavigationBar)).top;
    for (final visibleInformation in [
      find.text('Mobile App and Full-Stack Developer'),
      find.text('BSc Information System at Haramaya University'),
    ]) {
      expect(tester.getRect(visibleInformation).bottom,
          lessThanOrEqualTo(navigationBarTop));
    }
    for (final socialName in [
      'Telegram',
      'Email',
      'Facebook',
      'YouTube',
      'GitHub',
    ]) {
      final button = find.byTooltip(socialName);
      expect(button, findsOneWidget);
      expect(
          tester.getRect(button).bottom, lessThanOrEqualTo(navigationBarTop));
    }
    expect(find.text('https://t.me/letuscreating'), findsNothing);
    expect(find.text('Muazhuseen08@gmail.com'), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('This application is an offline audio library'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Other Apps'));
    await tester.pumpAndSettle();
    expect(
        find.text('No other applications are available yet.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Exit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();
    expect(find.text('Exit the application?'), findsOneWidget);
    expect(find.textContaining('will not be deleted'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Exit the application?'), findsNothing);
  });

  testWidgets('Afaan Oromoo has Material and Widgets localizations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DaawaaApp(
        appVersionLoader: _testAppVersion,
        favoritesRepository: _MemoryFavoritesRepository(),
        listeningHistoryRepository: _MemoryListeningHistoryRepository(),
        localePreferencesRepository: _MemoryLocalePreferencesRepository()
          ..languageCode = 'om',
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
          'Barsiisa Islaamaa faayidaa qabu dhaggeeffachuuf yeroo fudhadhu.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _MemoryFavoritesRepository implements FavoritesRepository {
  Set<int> recordingNumbers = {};

  @override
  Future<Set<int>> loadFavorites() async => Set.of(recordingNumbers);

  @override
  Future<void> saveFavorites(Set<int> recordingNumbers) async {
    this.recordingNumbers = Set.of(recordingNumbers);
  }
}

class _MemoryListeningHistoryRepository implements ListeningHistoryRepository {
  _MemoryListeningHistoryRepository([ListeningHistory? initialHistory])
      : history = initialHistory ?? ListeningHistory();

  ListeningHistory history;

  @override
  Future<ListeningHistory> loadHistory() async => history;

  @override
  Future<ListeningHistory> recordPlayed(int recordingNumber) async {
    final existing = {
      for (final entry in history.entries) entry.recordingNumber: entry,
    };
    final previous = existing[recordingNumber];
    existing[recordingNumber] = ListeningHistoryEntry(
      recordingNumber: recordingNumber,
      position: previous?.position ?? Duration.zero,
      duration: previous?.duration,
      lastPlayedAt: DateTime.now(),
    );
    return history = _orderedHistory(existing.values);
  }

  @override
  Future<ListeningHistory> saveProgress(
    int recordingNumber,
    Duration position,
    Duration? duration,
  ) async {
    final existing = {
      for (final entry in history.entries) entry.recordingNumber: entry,
    };
    final previous = existing[recordingNumber];
    existing[recordingNumber] = ListeningHistoryEntry(
      recordingNumber: recordingNumber,
      position: position,
      duration: duration,
      lastPlayedAt: previous?.lastPlayedAt ?? DateTime.now(),
    );
    return history = _orderedHistory(existing.values);
  }

  @override
  Future<ListeningHistory> clearHistory() async {
    return history = ListeningHistory();
  }

  ListeningHistory _orderedHistory(
    Iterable<ListeningHistoryEntry> entries,
  ) {
    final sorted = entries.toList()
      ..sort((a, b) => b.lastPlayedAt.compareTo(a.lastPlayedAt));
    return ListeningHistory(sorted);
  }
}

class _MemoryLocalePreferencesRepository
    implements LocalePreferencesRepository {
  String? languageCode;

  @override
  Future<String?> loadLanguageCode() async => languageCode;

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    this.languageCode = languageCode;
  }
}
