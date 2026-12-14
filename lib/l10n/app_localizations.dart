import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om')
  ];

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get homeGreeting;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Listen, reflect, and revisit.'**
  String get homeHeadline;

  /// No description provided for @homeFeatureTitle.
  ///
  /// In en, this message translates to:
  /// **'A library for meaningful listening'**
  String get homeFeatureTitle;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore the recordings currently available in your offline library.'**
  String get homeDescription;

  /// No description provided for @homeFooterTitle.
  ///
  /// In en, this message translates to:
  /// **'Made for reflection'**
  String get homeFooterTitle;

  /// No description provided for @homeFooterDescription.
  ///
  /// In en, this message translates to:
  /// **'A dedicated space for the audio teachings of Sheikh Abdulkarim.'**
  String get homeFooterDescription;

  /// No description provided for @homeMotivation.
  ///
  /// In en, this message translates to:
  /// **'Take a moment to listen to beneficial Islamic teachings.'**
  String get homeMotivation;

  /// No description provided for @openAudioLibrary.
  ///
  /// In en, this message translates to:
  /// **'Open audio library'**
  String get openAudioLibrary;

  /// No description provided for @speakerSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Sheikh Abdulkarim speaking'**
  String get speakerSemanticLabel;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get navFavorites;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @unclassifiedRecordings.
  ///
  /// In en, this message translates to:
  /// **'Unclassified recordings'**
  String get unclassifiedRecordings;

  /// No description provided for @noVerifiedGroupMetadata.
  ///
  /// In en, this message translates to:
  /// **'No verified group metadata is available.'**
  String get noVerifiedGroupMetadata;

  /// No description provided for @recordingsOrderedByFilename.
  ///
  /// In en, this message translates to:
  /// **'{count} recordings, ordered by filename.'**
  String recordingsOrderedByFilename(int count);

  /// No description provided for @allRecordings.
  ///
  /// In en, this message translates to:
  /// **'All recordings'**
  String get allRecordings;

  /// No description provided for @searchRecordings.
  ///
  /// In en, this message translates to:
  /// **'Search recordings'**
  String get searchRecordings;

  /// No description provided for @noRecordingsFound.
  ///
  /// In en, this message translates to:
  /// **'No recordings match your search.'**
  String get noRecordingsFound;

  /// No description provided for @recordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording {number}'**
  String recordingTitle(int number);

  /// No description provided for @offlineRecording.
  ///
  /// In en, this message translates to:
  /// **'Offline recording'**
  String get offlineRecording;

  /// No description provided for @nowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get nowPlaying;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @addRecordingToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add {title} to favorites'**
  String addRecordingToFavorites(String title);

  /// No description provided for @removeRecordingFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove {title} from favorites'**
  String removeRecordingFromFavorites(String title);

  /// No description provided for @playRecording.
  ///
  /// In en, this message translates to:
  /// **'Play {title}'**
  String playRecording(String title);

  /// No description provided for @pauseRecording.
  ///
  /// In en, this message translates to:
  /// **'Pause {title}'**
  String pauseRecording(String title);

  /// No description provided for @dismissError.
  ///
  /// In en, this message translates to:
  /// **'Dismiss error'**
  String get dismissError;

  /// No description provided for @couldNotPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Could not play audio: {error}'**
  String couldNotPlayAudio(String error);

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @speedLabel.
  ///
  /// In en, this message translates to:
  /// **'{speed}x'**
  String speedLabel(String speed);

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Sleep {time}'**
  String sleepTimerRemaining(String time);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes'**
  String minutes(int count);

  /// No description provided for @turnOffTimer.
  ///
  /// In en, this message translates to:
  /// **'Turn off timer'**
  String get turnOffTimer;

  /// No description provided for @backwardSeconds.
  ///
  /// In en, this message translates to:
  /// **'Backward {seconds} seconds'**
  String backwardSeconds(int seconds);

  /// No description provided for @forwardSeconds.
  ///
  /// In en, this message translates to:
  /// **'Forward {seconds} seconds'**
  String forwardSeconds(int seconds);

  /// No description provided for @previousTrack.
  ///
  /// In en, this message translates to:
  /// **'Previous track'**
  String get previousTrack;

  /// No description provided for @nextTrack.
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get nextTrack;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get repeatOff;

  /// No description provided for @repeatAll.
  ///
  /// In en, this message translates to:
  /// **'Repeat all'**
  String get repeatAll;

  /// No description provided for @repeatOne.
  ///
  /// In en, this message translates to:
  /// **'Repeat one'**
  String get repeatOne;

  /// No description provided for @shuffleOn.
  ///
  /// In en, this message translates to:
  /// **'Shuffle on'**
  String get shuffleOn;

  /// No description provided for @shuffleOff.
  ///
  /// In en, this message translates to:
  /// **'Shuffle off'**
  String get shuffleOff;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @savedRecordings.
  ///
  /// In en, this message translates to:
  /// **'{count} saved recordings'**
  String savedRecordings(int count);

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @saveRecordingsToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Save recordings with the heart button in your library.'**
  String get saveRecordingsToFavorites;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening history'**
  String get historyTitle;

  /// No description provided for @lastPlayed.
  ///
  /// In en, this message translates to:
  /// **'Last played'**
  String get lastPlayed;

  /// No description provided for @positionLabel.
  ///
  /// In en, this message translates to:
  /// **'Position {position}'**
  String positionLabel(String position);

  /// No description provided for @continueListening.
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get continueListening;

  /// No description provided for @continueRecording.
  ///
  /// In en, this message translates to:
  /// **'Continue {title}'**
  String continueRecording(String title);

  /// No description provided for @recentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get recentlyPlayed;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear listening history?'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Playback will pause and saved listening positions will be removed.'**
  String get clearHistoryMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clearHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistoryAction;

  /// No description provided for @noListeningHistory.
  ///
  /// In en, this message translates to:
  /// **'No listening history yet'**
  String get noListeningHistory;

  /// No description provided for @historyEmptyDetail.
  ///
  /// In en, this message translates to:
  /// **'Recordings you play will appear here.'**
  String get historyEmptyDetail;

  /// No description provided for @positionAndDuration.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String positionAndDuration(String position, String duration);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose the language used in the app.'**
  String get chooseLanguage;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @versionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Version unavailable'**
  String get versionUnavailable;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @developerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Developer information'**
  String get developerSubtitle;

  /// No description provided for @developerPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer Information'**
  String get developerPageTitle;

  /// No description provided for @developerInformationEmpty.
  ///
  /// In en, this message translates to:
  /// **'Developer information has not been provided.'**
  String get developerInformationEmpty;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open this link. Check that a suitable app is installed.'**
  String get couldNotOpenLink;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'About this application'**
  String get aboutSubtitle;

  /// No description provided for @aboutPageTitle.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutPageTitle;

  /// No description provided for @aboutApplicationDescription.
  ///
  /// In en, this message translates to:
  /// **'This application is an offline audio library for Sheikh Abdulkarim\'s teachings. The recordings are stored on your device so you can listen without an internet connection.'**
  String get aboutApplicationDescription;

  /// No description provided for @otherApps.
  ///
  /// In en, this message translates to:
  /// **'Other Apps'**
  String get otherApps;

  /// No description provided for @otherAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore other applications'**
  String get otherAppsSubtitle;

  /// No description provided for @otherAppsPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Other Applications'**
  String get otherAppsPageTitle;

  /// No description provided for @otherAppsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other applications are available yet.'**
  String get otherAppsEmpty;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @exitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Close the application'**
  String get exitSubtitle;

  /// No description provided for @exitConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit the application?'**
  String get exitConfirmationTitle;

  /// No description provided for @exitConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'The app will close. Your recordings and saved data will not be deleted.'**
  String get exitConfirmationMessage;

  /// No description provided for @exitAction.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitAction;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageOromo.
  ///
  /// In en, this message translates to:
  /// **'Afaan Oromoo'**
  String get languageOromo;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get languageAmharic;

  /// No description provided for @couldNotLoadFavorites.
  ///
  /// In en, this message translates to:
  /// **'Could not load favorites: {error}'**
  String couldNotLoadFavorites(String error);

  /// No description provided for @invalidFavoritesData.
  ///
  /// In en, this message translates to:
  /// **'Favorites contain a recording that is not in this library.'**
  String get invalidFavoritesData;

  /// No description provided for @couldNotSaveFavorites.
  ///
  /// In en, this message translates to:
  /// **'Could not save favorites: {error}'**
  String couldNotSaveFavorites(String error);

  /// No description provided for @couldNotLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load listening history: {error}'**
  String couldNotLoadHistory(String error);

  /// No description provided for @invalidHistoryData.
  ///
  /// In en, this message translates to:
  /// **'Listening history contains a recording that is not in this library.'**
  String get invalidHistoryData;

  /// No description provided for @couldNotSaveHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not save listening history: {error}'**
  String couldNotSaveHistory(String error);

  /// No description provided for @couldNotSaveProgress.
  ///
  /// In en, this message translates to:
  /// **'Could not save playback progress: {error}'**
  String couldNotSaveProgress(String error);

  /// No description provided for @couldNotClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not clear listening history: {error}'**
  String couldNotClearHistory(String error);

  /// No description provided for @couldNotLoadLanguage.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved language: {error}'**
  String couldNotLoadLanguage(String error);

  /// No description provided for @unsupportedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Saved language is not supported: {language}'**
  String unsupportedLanguage(String language);

  /// No description provided for @couldNotSaveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Could not save language preference: {error}'**
  String couldNotSaveLanguage(String error);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
