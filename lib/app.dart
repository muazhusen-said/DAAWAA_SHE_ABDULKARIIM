import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;

import 'audio_library_screen.dart';
import 'favorites_repository.dart';
import 'favorites_screen.dart';
import 'l10n/app_localizations.dart';
import 'listening_history_repository.dart';
import 'listening_history_screen.dart';
import 'locale_preferences_repository.dart';
import 'settings_screen.dart';
import 'theme/app_theme.dart';

const _appInfoChannel = MethodChannel('daawaa/app_info');

Future<String> _readAppVersion() async {
  final version = await _appInfoChannel.invokeMethod<String>('getAppVersion');
  if (version == null || version.isEmpty) {
    throw StateError('The Android application version is unavailable.');
  }
  return version;
}

class DaawaaApp extends StatefulWidget {
  const DaawaaApp({
    super.key,
    this.artworkUri,
    this.appVersionLoader,
    this.favoritesRepository,
    this.listeningHistoryRepository,
    this.localePreferencesRepository,
  });

  final Uri? artworkUri;
  final AppVersionLoader? appVersionLoader;
  final FavoritesRepository? favoritesRepository;
  final ListeningHistoryRepository? listeningHistoryRepository;
  final LocalePreferencesRepository? localePreferencesRepository;

  @override
  State<DaawaaApp> createState() => _DaawaaAppState();
}

class _DaawaaAppState extends State<DaawaaApp> {
  static const _supportedLocales = [
    Locale('en'),
    Locale('om'),
    Locale('am'),
  ];

  late final LocalePreferencesRepository _localePreferencesRepository;
  Locale _locale = const Locale('en');
  bool _localeLoading = true;
  bool _localeSaving = false;
  LanguagePreferenceError? _localeError;
  String? _localeErrorDetails;

  @override
  void initState() {
    super.initState();
    _localePreferencesRepository =
        widget.localePreferencesRepository ?? FileLocalePreferencesRepository();
    unawaited(_loadLocalePreference());
  }

  Future<void> _loadLocalePreference() async {
    setState(() {
      _localeLoading = true;
      _localeError = null;
      _localeErrorDetails = null;
    });

    try {
      final languageCode =
          await _localePreferencesRepository.loadLanguageCode();
      Locale? savedLocale;
      for (final supportedLocale in _supportedLocales) {
        if (supportedLocale.languageCode == languageCode) {
          savedLocale = supportedLocale;
          break;
        }
      }

      if (languageCode != null && savedLocale == null) {
        if (!mounted) return;
        setState(() {
          _localeLoading = false;
          _localeError = LanguagePreferenceError.unsupported;
          _localeErrorDetails = languageCode;
        });
        return;
      }

      if (!mounted) return;
      setState(() {
        if (savedLocale != null) _locale = savedLocale;
        _localeLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _localeLoading = false;
        _localeError = LanguagePreferenceError.loadFailed;
        _localeErrorDetails = error.toString();
      });
    }
  }

  Future<void> _saveLocalePreference(Locale locale) async {
    if (_localeSaving) return;
    setState(() {
      _localeSaving = true;
      _localeError = null;
      _localeErrorDetails = null;
    });

    try {
      await _localePreferencesRepository.saveLanguageCode(locale.languageCode);
      if (!mounted) return;
      setState(() {
        _locale = locale;
        _localeSaving = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _localeSaving = false;
        _localeError = LanguagePreferenceError.saveFailed;
        _localeErrorDetails = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        _FallbackLocalizationsDelegate<MaterialLocalizations>(
          delegate: GlobalMaterialLocalizations.delegate,
        ),
        _FallbackLocalizationsDelegate<WidgetsLocalizations>(
          delegate: GlobalWidgetsLocalizations.delegate,
        ),
        _FallbackLocalizationsDelegate<CupertinoLocalizations>(
          delegate: GlobalCupertinoLocalizations.delegate,
        ),
      ],
      title: 'DAAWAA SHE ABDULKARIIM',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: _AppShell(
        artworkUri: widget.artworkUri,
        appVersionLoader: widget.appVersionLoader ?? _readAppVersion,
        favoritesRepository: widget.favoritesRepository,
        listeningHistoryRepository: widget.listeningHistoryRepository,
        locale: _locale,
        localeLoading: _localeLoading,
        localeSaving: _localeSaving,
        localeError: _localeError,
        localeErrorDetails: _localeErrorDetails,
        onLocaleSelected: _saveLocalePreference,
        onRetryLocale: () => unawaited(_loadLocalePreference()),
      ),
    );
  }
}

class _FallbackLocalizationsDelegate<T> extends LocalizationsDelegate<T> {
  const _FallbackLocalizationsDelegate({required this.delegate});

  final LocalizationsDelegate<T> delegate;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'om';

  @override
  Future<T> load(Locale locale) => delegate.load(const Locale('en'));

  @override
  bool shouldReload(_FallbackLocalizationsDelegate<T> old) => false;
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    this.artworkUri,
    required this.appVersionLoader,
    this.favoritesRepository,
    this.listeningHistoryRepository,
    required this.locale,
    required this.localeLoading,
    required this.localeSaving,
    required this.localeError,
    required this.localeErrorDetails,
    required this.onLocaleSelected,
    required this.onRetryLocale,
  });

  final Uri? artworkUri;
  final AppVersionLoader appVersionLoader;
  final FavoritesRepository? favoritesRepository;
  final ListeningHistoryRepository? listeningHistoryRepository;
  final Locale locale;
  final bool localeLoading;
  final bool localeSaving;
  final LanguagePreferenceError? localeError;
  final String? localeErrorDetails;
  final Future<void> Function(Locale) onLocaleSelected;
  final VoidCallback onRetryLocale;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _selectedIndex = 0;
  final _audioLibraryKey = GlobalKey<AudioLibraryScreenState>();
  late final FavoritesRepository _favoritesRepository;
  late final ListeningHistoryRepository _listeningHistoryRepository;
  Set<int> _favoriteRecordings = {};
  bool _favoritesLoading = true;
  bool _favoritesSaving = false;
  String? _favoritesError;
  ListeningHistory _listeningHistory = ListeningHistory();
  bool _historyLoading = true;
  bool _historyClearing = false;
  String? _historyError;
  int? _requestedTrackNumber;

  @override
  void initState() {
    super.initState();
    _favoritesRepository =
        widget.favoritesRepository ?? FileFavoritesRepository();
    _listeningHistoryRepository =
        widget.listeningHistoryRepository ?? FileListeningHistoryRepository();
    unawaited(_loadFavorites());
    unawaited(_loadListeningHistory());
  }

  void _openLibrary() {
    setState(() => _selectedIndex = 1);
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _favoritesLoading = true;
      _favoritesError = null;
    });

    try {
      final favorites = await _favoritesRepository.loadFavorites();
      if (favorites.any(
        (number) => number > AudioLibraryScreen.recordingCount,
      )) {
        if (!mounted) return;
        setState(() {
          _favoritesLoading = false;
          _favoritesError = AppLocalizations.of(context)!.invalidFavoritesData;
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _favoriteRecordings = favorites;
        _favoritesLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _favoritesLoading = false;
        _favoritesError = AppLocalizations.of(context)!.couldNotLoadFavorites(
          error.toString(),
        );
      });
    }
  }

  Future<void> _toggleFavorite(int recordingNumber) async {
    if (_favoritesLoading || _favoritesSaving) return;

    final updatedFavorites = Set<int>.of(_favoriteRecordings);
    if (!updatedFavorites.add(recordingNumber)) {
      updatedFavorites.remove(recordingNumber);
    }

    setState(() {
      _favoritesSaving = true;
      _favoritesError = null;
    });

    try {
      await _favoritesRepository.saveFavorites(updatedFavorites);
      if (!mounted) return;
      setState(() => _favoriteRecordings = updatedFavorites);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _favoritesError = AppLocalizations.of(context)!.couldNotSaveFavorites(
          error.toString(),
        );
      });
    } finally {
      if (mounted) setState(() => _favoritesSaving = false);
    }
  }

  void _playFavorite(int recordingNumber) {
    setState(() {
      _selectedIndex = 1;
      _requestedTrackNumber = recordingNumber;
    });
  }

  void _clearPlaybackRequest() {
    if (_requestedTrackNumber == null) return;
    setState(() => _requestedTrackNumber = null);
  }

  Future<void> _loadListeningHistory() async {
    setState(() {
      _historyLoading = true;
      _historyError = null;
    });

    try {
      final history = await _listeningHistoryRepository.loadHistory();
      if (history.entries.any(
        (entry) => entry.recordingNumber > AudioLibraryScreen.recordingCount,
      )) {
        if (!mounted) return;
        setState(() {
          _historyLoading = false;
          _historyError = AppLocalizations.of(context)!.invalidHistoryData;
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _listeningHistory = history;
        _historyLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyLoading = false;
        _historyError = AppLocalizations.of(context)!.couldNotLoadHistory(
          error.toString(),
        );
      });
    }
  }

  Future<void> _recordPlayed(int recordingNumber) async {
    try {
      final history = await _listeningHistoryRepository.recordPlayed(
        recordingNumber,
      );
      if (!mounted) return;
      setState(() {
        _listeningHistory = history;
        _historyError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyError = AppLocalizations.of(context)!.couldNotSaveHistory(
          error.toString(),
        );
      });
    }
  }

  Future<void> _savePlaybackProgress(
    int recordingNumber,
    Duration position,
    Duration? duration,
  ) async {
    try {
      final history = await _listeningHistoryRepository.saveProgress(
        recordingNumber,
        position,
        duration,
      );
      if (!mounted) return;
      setState(() {
        _listeningHistory = history;
        _historyError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyError = AppLocalizations.of(context)!.couldNotSaveProgress(
          error.toString(),
        );
      });
    }
  }

  Future<void> _clearListeningHistory() async {
    if (_historyClearing) return;
    setState(() {
      _historyClearing = true;
      _historyError = null;
    });

    try {
      await _audioLibraryKey.currentState?.pausePlaybackForHistoryClear();
      final history = await _listeningHistoryRepository.clearHistory();
      if (!mounted) return;
      setState(() {
        _listeningHistory = history;
        _historyClearing = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyClearing = false;
        _historyError = AppLocalizations.of(context)!.couldNotClearHistory(
          error.toString(),
        );
      });
    }
  }

  void _playHistoryRecording(int recordingNumber) {
    setState(() {
      _selectedIndex = 1;
      _requestedTrackNumber = recordingNumber;
    });
  }

  Map<int, Duration> get _savedPositions => {
        for (final entry in _listeningHistory.entries)
          if (entry.canContinue) entry.recordingNumber: entry.position,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _HomeScreen(onBrowseLibrary: _openLibrary),
          AudioLibraryScreen(
            key: _audioLibraryKey,
            artworkUri: widget.artworkUri,
            favoriteRecordings: _favoriteRecordings,
            favoritesLoading: _favoritesLoading,
            favoritesSaving: _favoritesSaving,
            favoritesError: _favoritesError,
            requestedTrackNumber: _requestedTrackNumber,
            savedPositions: _savedPositions,
            onToggleFavorite: _toggleFavorite,
            onPlaybackRequestHandled: _clearPlaybackRequest,
            onRecordingPlayed: _recordPlayed,
            onPlaybackProgress: _savePlaybackProgress,
          ),
          FavoritesScreen(
            recordingNumbers: _favoriteRecordings,
            isLoading: _favoritesLoading,
            isSaving: _favoritesSaving,
            error: _favoritesError,
            onToggleFavorite: _toggleFavorite,
            onPlayRecording: _playFavorite,
            onRetry: () => unawaited(_loadFavorites()),
          ),
          ListeningHistoryScreen(
            history: _listeningHistory,
            isLoading: _historyLoading,
            isSaving: _historyClearing,
            error: _historyError,
            onPlayRecording: _playHistoryRecording,
            onContinueListening: _playHistoryRecording,
            onClearHistory: _clearListeningHistory,
            onRetry: () => unawaited(_loadListeningHistory()),
          ),
          SettingsScreen(
            locale: widget.locale,
            isLoading: widget.localeLoading,
            isSaving: widget.localeSaving,
            error: widget.localeError,
            errorDetails: widget.localeErrorDetails,
            onSelectLocale: widget.onLocaleSelected,
            onRetry: widget.onRetryLocale,
            loadAppVersion: widget.appVersionLoader,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarTheme.of(context).copyWith(
          backgroundColor: _selectedIndex == 0
              ? const Color(0xD9062F24)
              : Theme.of(context).colorScheme.surface,
          indicatorColor: _selectedIndex == 0
              ? const Color(0xFF0B6448)
              : Theme.of(context).colorScheme.secondaryContainer,
          elevation: 0,
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(Icons.library_music_rounded),
              label: l10n.navLibrary,
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border_rounded),
              selectedIcon: Icon(Icons.favorite_rounded),
              label: l10n.navFavorites,
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded),
              selectedIcon: Icon(Icons.history_rounded),
              label: l10n.navHistory,
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen({required this.onBrowseLibrary});

  final VoidCallback onBrowseLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/sheikh_abdulkariim.webp',
            key: const ValueKey('sheikh-portrait'),
            fit: BoxFit.cover,
            alignment: const Alignment(0.2, 0),
            semanticLabel: l10n.speakerSemanticLabel,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Color(0x70000000),
                  Color(0xC2000000),
                ],
                stops: [0, .48, 1],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentHeight =
                    (constraints.maxHeight - 108).clamp(0.0, double.infinity);
                final compact = constraints.maxHeight < 680;

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, compact ? 8 : 18, 20, 108),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: contentHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/crescent_star.png',
                          key: const ValueKey('crescent-star-logo'),
                          width: compact ? 94 : 112,
                          height: compact ? 72 : 86,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: compact ? 6 : 12),
                        const Text(
                          'DAWAA',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFFFCF45),
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'SHE ABDULKARIIM',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .2,
                              shadows: const [
                                Shadow(
                                  color: Colors.black54,
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'serif',
                            color: Color(0xFFFFCF45),
                            fontSize: 25,
                            height: 1.7,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 10),
                            ],
                          ),
                        ),
                        SizedBox(height: compact ? 14 : 22),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xF0064B32),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFFFFC83D),
                                width: 2.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const SizedBox(
                                  height: 44,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Positioned(
                                        left: 16,
                                        child: Icon(
                                          Icons.music_note_rounded,
                                          size: 38,
                                          color: Color(0xFFFFCF45),
                                        ),
                                      ),
                                      Positioned(
                                        right: 16,
                                        child: Icon(
                                          Icons.music_note_rounded,
                                          size: 38,
                                          color: Color(0xFFFFCF45),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.homeMotivation,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 310),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: onBrowseLibrary,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(l10n.openAudioLibrary),
                              style: FilledButton.styleFrom(
                                foregroundColor: const Color(0xFF063A2B),
                                backgroundColor: const Color(0xFFFFC83D),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                shape: const StadiumBorder(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
