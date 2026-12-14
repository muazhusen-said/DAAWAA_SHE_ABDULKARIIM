// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get homeGreeting => 'Assalamu Alaikum';

  @override
  String get homeHeadline => 'Dhaggeeffadhu, itti yaadi, irra deebi\'i.';

  @override
  String get homeFeatureTitle => 'Kuusaa dhaggeeffannaa hiika qabuuf';

  @override
  String get homeDescription =>
      'Sagaleewwan amma kuusaa kee interneetii malee jiru keessa jiran ilaali.';

  @override
  String get homeFooterTitle => 'Itti xiinxaluuf qophaa\'e';

  @override
  String get homeFooterDescription =>
      'Barsiisa sagalee Sheek Abdulkariimf bakka addaa.';

  @override
  String get homeMotivation =>
      'Barsiisa Islaamaa faayidaa qabu dhaggeeffachuuf yeroo fudhadhu.';

  @override
  String get openAudioLibrary => 'Kuusaa sagalee bani';

  @override
  String get speakerSemanticLabel => 'Sheek Abdulkariim dubbachaa jiru';

  @override
  String get navHome => 'Mana';

  @override
  String get navLibrary => 'Kuusaa';

  @override
  String get navFavorites => 'Filatamoo';

  @override
  String get navHistory => 'Seenaa dhaggeeffannaa';

  @override
  String get navSettings => 'Qindaa\'ina';

  @override
  String get groups => 'Gareewwan';

  @override
  String get unclassifiedRecordings => 'Sagaleewwan ramaddii hin qabne';

  @override
  String get noVerifiedGroupMetadata =>
      'Odeeffannoon garee mirkanaa\'e hin jiru.';

  @override
  String recordingsOrderedByFilename(int count) {
    return 'Sagaleewwan $count maqaa faayilii irratti hundaa\'uun tarreeffaman.';
  }

  @override
  String get allRecordings => 'Sagaleewwan hunda';

  @override
  String get searchRecordings => 'Sagaleewwan barbaadi';

  @override
  String get noRecordingsFound =>
      'Barbaacha kee waliin sagaleen wal simu hin jiru.';

  @override
  String recordingTitle(int number) {
    return 'Sagalee $number';
  }

  @override
  String get offlineRecording => 'Sagalee interneetii malee';

  @override
  String get nowPlaying => 'Amma taphachaa jira';

  @override
  String get back => 'Duubatti';

  @override
  String addRecordingToFavorites(String title) {
    return '$title filatamoo keessa kaa\'i';
  }

  @override
  String removeRecordingFromFavorites(String title) {
    return '$title filatamoo keessaa haqi';
  }

  @override
  String playRecording(String title) {
    return '$title taphachiisi';
  }

  @override
  String pauseRecording(String title) {
    return '$title dhaabi';
  }

  @override
  String get dismissError => 'Dogoggora cufi';

  @override
  String couldNotPlayAudio(String error) {
    return 'Sagaleen taphachuu hin dandeenye: $error';
  }

  @override
  String get playbackSpeed => 'Saffisa taphachuu';

  @override
  String speedLabel(String speed) {
    return '${speed}x';
  }

  @override
  String get sleepTimer => 'Yeroo rafuu';

  @override
  String sleepTimerRemaining(String time) {
    return 'Rafuu $time';
  }

  @override
  String minutes(int count) {
    return 'Daqiiqaa $count';
  }

  @override
  String get turnOffTimer => 'Yeroo dhaabi';

  @override
  String backwardSeconds(int seconds) {
    return 'Sekondii $seconds duubatti';
  }

  @override
  String forwardSeconds(int seconds) {
    return 'Sekondii $seconds fuulduratti';
  }

  @override
  String get previousTrack => 'Sagalee duraa';

  @override
  String get nextTrack => 'Sagalee itti aanu';

  @override
  String get repeatOff => 'Irra-deebiin cufame';

  @override
  String get repeatAll => 'Hunda irra deebi\'i';

  @override
  String get repeatOne => 'Tokko irra deebi\'i';

  @override
  String get shuffleOn => 'Tartiiba makame baname';

  @override
  String get shuffleOff => 'Tartiiba makame cufame';

  @override
  String get favorites => 'Filatamoo';

  @override
  String savedRecordings(int count) {
    return 'Sagaleewwan $count kuufaman';
  }

  @override
  String get noFavoritesYet => 'Ammaaf wanti filatame hin jiru';

  @override
  String get saveRecordingsToFavorites =>
      'Kuusaa keessatti onnee tuquun sagaleewwan filatamoo keessa kaa\'i.';

  @override
  String get retry => 'Irra deebi\'i yaali';

  @override
  String get historyTitle => 'Seenaa dhaggeeffannaa';

  @override
  String get lastPlayed => 'Kan dhuma irratti taphatame';

  @override
  String positionLabel(String position) {
    return 'Iddoo $position';
  }

  @override
  String get continueListening => 'Dhaggeeffachuu itti fufi';

  @override
  String continueRecording(String title) {
    return '$title itti fufi';
  }

  @override
  String get recentlyPlayed => 'Yeroo dhihoo keessatti taphatame';

  @override
  String get clear => 'Haqi';

  @override
  String get clearHistoryTitle => 'Seenaa dhaggeeffannaa haqtaa?';

  @override
  String get clearHistoryMessage =>
      'Taphachuun ni dhaabata; iddoowwan dhaggeeffannaa kuufaman ni haqamu.';

  @override
  String get cancel => 'Dhiisi';

  @override
  String get clearHistoryAction => 'Seenaa haqi';

  @override
  String get noListeningHistory => 'Seenaa dhaggeeffannaa hin jiru';

  @override
  String get historyEmptyDetail => 'Sagaleewwan taphatte asitti mul\'atu.';

  @override
  String positionAndDuration(String position, String duration) {
    return '$position keessaa $duration';
  }

  @override
  String get settings => 'Qindaa\'ina';

  @override
  String get language => 'Afaan';

  @override
  String get chooseLanguage => 'Afaan appii keessatti fayyadamu filadhu.';

  @override
  String get settingsLanguageDescription => 'Afaan jaallattu filadhu';

  @override
  String settingsVersion(String version) {
    return 'Gosa $version';
  }

  @override
  String get versionUnavailable => 'Gosni hin jiru';

  @override
  String get developer => 'Qopheessaa';

  @override
  String get developerSubtitle => 'Odeeffannoo qopheessaa';

  @override
  String get developerPageTitle => 'Odeeffannoo Qopheessaa';

  @override
  String get developerInformationEmpty =>
      'Odeeffannoon qopheessaa hin kennamne.';

  @override
  String get couldNotOpenLink =>
      'Liinkii kana banuun hin danda\'amne. Appiin isa banu jiraachuu mirkaneessi.';

  @override
  String get about => 'Waa\'ee';

  @override
  String get aboutSubtitle => 'Waa\'ee appii kanaa';

  @override
  String get aboutPageTitle => 'Waa\'ee Appii';

  @override
  String get aboutApplicationDescription =>
      'Appiin kun kuusaa sagalee barsiisa Sheek Abdulkariim interneetii malee dhaggeeffachuuf gargaaru dha. Sagaleewwan bilbila kee keessatti kuufamu; kanaaf interneetii malee dhaggeeffachuu dandeessa.';

  @override
  String get otherApps => 'Appiiwwan Biroo';

  @override
  String get otherAppsSubtitle => 'Appiiwwan biroo ilaali';

  @override
  String get otherAppsPageTitle => 'Appiiwwan Biroo';

  @override
  String get otherAppsEmpty => 'Ammaaf appiin biraa hin jiru.';

  @override
  String get exit => 'Ba\'i';

  @override
  String get exitSubtitle => 'Appii cufi';

  @override
  String get exitConfirmationTitle => 'Appii keessaa ba\'uu?';

  @override
  String get exitConfirmationMessage =>
      'Appiin ni cufama. Sagaleewwan kee fi odeeffannoon kuufame hin haqaman.';

  @override
  String get exitAction => 'Ba\'i';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String couldNotLoadFavorites(String error) {
    return 'Filatamoo fe\'uu hin dandeenye: $error';
  }

  @override
  String get invalidFavoritesData =>
      'Filatamtoota keessaa sagaleen tokko kuusaa kana keessa hin jiru.';

  @override
  String couldNotSaveFavorites(String error) {
    return 'Filatamoo kuusuu hin dandeenye: $error';
  }

  @override
  String couldNotLoadHistory(String error) {
    return 'Seenaa dhaggeeffannaa fe\'uu hin dandeenye: $error';
  }

  @override
  String get invalidHistoryData =>
      'Seenaa keessatti sagaleen kuusaa kana keessa hin jirre jira.';

  @override
  String couldNotSaveHistory(String error) {
    return 'Seenaa dhaggeeffannaa kuusuu hin dandeenye: $error';
  }

  @override
  String couldNotSaveProgress(String error) {
    return 'Adeemsa taphachuu kuusuu hin dandeenye: $error';
  }

  @override
  String couldNotClearHistory(String error) {
    return 'Seenaa dhaggeeffannaa haquu hin dandeenye: $error';
  }

  @override
  String couldNotLoadLanguage(String error) {
    return 'Afaan kuufame fe\'uu hin dandeenye: $error';
  }

  @override
  String unsupportedLanguage(String language) {
    return 'Afaan kuufame hin deeggaramu: $language';
  }

  @override
  String couldNotSaveLanguage(String error) {
    return 'Filannoo afaanii kuusuu hin dandeenye: $error';
  }
}
