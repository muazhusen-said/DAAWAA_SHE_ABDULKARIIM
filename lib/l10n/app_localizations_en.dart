// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get homeGreeting => 'Assalamu Alaikum';

  @override
  String get homeHeadline => 'Listen, reflect, and revisit.';

  @override
  String get homeFeatureTitle => 'A library for meaningful listening';

  @override
  String get homeDescription =>
      'Explore the recordings currently available in your offline library.';

  @override
  String get homeFooterTitle => 'Made for reflection';

  @override
  String get homeFooterDescription =>
      'A dedicated space for the audio teachings of Sheikh Abdulkarim.';

  @override
  String get homeMotivation =>
      'Take a moment to listen to beneficial Islamic teachings.';

  @override
  String get openAudioLibrary => 'Open audio library';

  @override
  String get speakerSemanticLabel => 'Sheikh Abdulkarim speaking';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get groups => 'Groups';

  @override
  String get unclassifiedRecordings => 'Unclassified recordings';

  @override
  String get noVerifiedGroupMetadata =>
      'No verified group metadata is available.';

  @override
  String recordingsOrderedByFilename(int count) {
    return '$count recordings, ordered by filename.';
  }

  @override
  String get allRecordings => 'All recordings';

  @override
  String get searchRecordings => 'Search recordings';

  @override
  String get noRecordingsFound => 'No recordings match your search.';

  @override
  String recordingTitle(int number) {
    return 'Recording $number';
  }

  @override
  String get offlineRecording => 'Offline recording';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get back => 'Back';

  @override
  String addRecordingToFavorites(String title) {
    return 'Add $title to favorites';
  }

  @override
  String removeRecordingFromFavorites(String title) {
    return 'Remove $title from favorites';
  }

  @override
  String playRecording(String title) {
    return 'Play $title';
  }

  @override
  String pauseRecording(String title) {
    return 'Pause $title';
  }

  @override
  String get dismissError => 'Dismiss error';

  @override
  String couldNotPlayAudio(String error) {
    return 'Could not play audio: $error';
  }

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String speedLabel(String speed) {
    return '${speed}x';
  }

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String sleepTimerRemaining(String time) {
    return 'Sleep $time';
  }

  @override
  String minutes(int count) {
    return '$count minutes';
  }

  @override
  String get turnOffTimer => 'Turn off timer';

  @override
  String backwardSeconds(int seconds) {
    return 'Backward $seconds seconds';
  }

  @override
  String forwardSeconds(int seconds) {
    return 'Forward $seconds seconds';
  }

  @override
  String get previousTrack => 'Previous track';

  @override
  String get nextTrack => 'Next track';

  @override
  String get repeatOff => 'Repeat off';

  @override
  String get repeatAll => 'Repeat all';

  @override
  String get repeatOne => 'Repeat one';

  @override
  String get shuffleOn => 'Shuffle on';

  @override
  String get shuffleOff => 'Shuffle off';

  @override
  String get favorites => 'Favorites';

  @override
  String savedRecordings(int count) {
    return '$count saved recordings';
  }

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get saveRecordingsToFavorites =>
      'Save recordings with the heart button in your library.';

  @override
  String get retry => 'Retry';

  @override
  String get historyTitle => 'Listening history';

  @override
  String get lastPlayed => 'Last played';

  @override
  String positionLabel(String position) {
    return 'Position $position';
  }

  @override
  String get continueListening => 'Continue listening';

  @override
  String continueRecording(String title) {
    return 'Continue $title';
  }

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get clear => 'Clear';

  @override
  String get clearHistoryTitle => 'Clear listening history?';

  @override
  String get clearHistoryMessage =>
      'Playback will pause and saved listening positions will be removed.';

  @override
  String get cancel => 'Cancel';

  @override
  String get clearHistoryAction => 'Clear history';

  @override
  String get noListeningHistory => 'No listening history yet';

  @override
  String get historyEmptyDetail => 'Recordings you play will appear here.';

  @override
  String positionAndDuration(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose the language used in the app.';

  @override
  String get settingsLanguageDescription => 'Choose your preferred language';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get versionUnavailable => 'Version unavailable';

  @override
  String get developer => 'Developer';

  @override
  String get developerSubtitle => 'Developer information';

  @override
  String get developerPageTitle => 'Developer Information';

  @override
  String get developerInformationEmpty =>
      'Developer information has not been provided.';

  @override
  String get couldNotOpenLink =>
      'Could not open this link. Check that a suitable app is installed.';

  @override
  String get about => 'About';

  @override
  String get aboutSubtitle => 'About this application';

  @override
  String get aboutPageTitle => 'About Application';

  @override
  String get aboutApplicationDescription =>
      'This application is an offline audio library for Sheikh Abdulkarim\'s teachings. The recordings are stored on your device so you can listen without an internet connection.';

  @override
  String get otherApps => 'Other Apps';

  @override
  String get otherAppsSubtitle => 'Explore other applications';

  @override
  String get otherAppsPageTitle => 'Other Applications';

  @override
  String get otherAppsEmpty => 'No other applications are available yet.';

  @override
  String get exit => 'Exit';

  @override
  String get exitSubtitle => 'Close the application';

  @override
  String get exitConfirmationTitle => 'Exit the application?';

  @override
  String get exitConfirmationMessage =>
      'The app will close. Your recordings and saved data will not be deleted.';

  @override
  String get exitAction => 'Exit';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String couldNotLoadFavorites(String error) {
    return 'Could not load favorites: $error';
  }

  @override
  String get invalidFavoritesData =>
      'Favorites contain a recording that is not in this library.';

  @override
  String couldNotSaveFavorites(String error) {
    return 'Could not save favorites: $error';
  }

  @override
  String couldNotLoadHistory(String error) {
    return 'Could not load listening history: $error';
  }

  @override
  String get invalidHistoryData =>
      'Listening history contains a recording that is not in this library.';

  @override
  String couldNotSaveHistory(String error) {
    return 'Could not save listening history: $error';
  }

  @override
  String couldNotSaveProgress(String error) {
    return 'Could not save playback progress: $error';
  }

  @override
  String couldNotClearHistory(String error) {
    return 'Could not clear listening history: $error';
  }

  @override
  String couldNotLoadLanguage(String error) {
    return 'Could not load saved language: $error';
  }

  @override
  String unsupportedLanguage(String language) {
    return 'Saved language is not supported: $language';
  }

  @override
  String couldNotSaveLanguage(String error) {
    return 'Could not save language preference: $error';
  }
}
