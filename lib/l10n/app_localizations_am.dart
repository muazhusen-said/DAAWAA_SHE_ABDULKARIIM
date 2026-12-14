// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get homeGreeting => 'Assalamu Alaikum';

  @override
  String get homeHeadline => 'ያዳምጡ፣ ያስቡ፣ እንደገና ይመለሱ።';

  @override
  String get homeFeatureTitle => 'ትርጉም ላለው ማዳመጥ የተዘጋጀ ማህደር';

  @override
  String get homeDescription =>
      'በኢንተርኔት ሳይጠቀሙ በሚገኘው የድምፅ ማህደርዎ ውስጥ ያሉትን ቅጂዎች ያስሱ።';

  @override
  String get homeFooterTitle => 'ለማሰላሰል የተዘጋጀ';

  @override
  String get homeFooterDescription => 'የሼክ አብዱልከሪም የድምፅ ትምህርቶች ልዩ ቦታ።';

  @override
  String get homeMotivation => 'ጠቃሚ የእስልምና ትምህርቶችን ለማዳመጥ ጊዜ ይመድቡ።';

  @override
  String get openAudioLibrary => 'የድምፅ ማህደርን ክፈት';

  @override
  String get speakerSemanticLabel => 'ሼክ አብዱልከሪም ሲናገሩ';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navLibrary => 'የድምፅ ማህደር';

  @override
  String get navFavorites => 'ተወዳጆች';

  @override
  String get navHistory => 'የማዳመጥ ታሪክ';

  @override
  String get navSettings => 'ቅንብሮች';

  @override
  String get groups => 'ቡድኖች';

  @override
  String get unclassifiedRecordings => 'ያልተመደቡ ቅጂዎች';

  @override
  String get noVerifiedGroupMetadata => 'የተረጋገጠ የቡድን መረጃ የለም።';

  @override
  String recordingsOrderedByFilename(int count) {
    return '$count ቅጂዎች በፋይል ስም ቅደም ተከተል ተደርድረዋል።';
  }

  @override
  String get allRecordings => 'ሁሉም ቅጂዎች';

  @override
  String get searchRecordings => 'ቅጂዎችን ፈልግ';

  @override
  String get noRecordingsFound => 'ከፍለጋዎ ጋር የሚዛመድ ቅጂ አልተገኘም።';

  @override
  String recordingTitle(int number) {
    return 'ቅጂ $number';
  }

  @override
  String get offlineRecording => 'ከመስመር ውጭ ቅጂ';

  @override
  String get nowPlaying => 'አሁን በመጫወት ላይ';

  @override
  String get back => 'ተመለስ';

  @override
  String addRecordingToFavorites(String title) {
    return '$titleን ወደ ተወዳጆች ጨምር';
  }

  @override
  String removeRecordingFromFavorites(String title) {
    return '$titleን ከተወዳጆች አስወግድ';
  }

  @override
  String playRecording(String title) {
    return '$titleን አጫውት';
  }

  @override
  String pauseRecording(String title) {
    return '$titleን አቁም';
  }

  @override
  String get dismissError => 'ስህተቱን ዝጋ';

  @override
  String couldNotPlayAudio(String error) {
    return 'ድምፁን ማጫወት አልተቻለም: $error';
  }

  @override
  String get playbackSpeed => 'የማጫወቻ ፍጥነት';

  @override
  String speedLabel(String speed) {
    return '${speed}x';
  }

  @override
  String get sleepTimer => 'የእንቅልፍ ሰዓት';

  @override
  String sleepTimerRemaining(String time) {
    return 'እንቅልፍ $time';
  }

  @override
  String minutes(int count) {
    return '$count ደቂቃ';
  }

  @override
  String get turnOffTimer => 'ሰዓቱን አጥፋ';

  @override
  String backwardSeconds(int seconds) {
    return '$seconds ሰከንድ ወደ ኋላ';
  }

  @override
  String forwardSeconds(int seconds) {
    return '$seconds ሰከንድ ወደ ፊት';
  }

  @override
  String get previousTrack => 'ቀዳሚ ቅጂ';

  @override
  String get nextTrack => 'ቀጣይ ቅጂ';

  @override
  String get repeatOff => 'ድግግሞሽ ጠፍቷል';

  @override
  String get repeatAll => 'ሁሉንም ድገም';

  @override
  String get repeatOne => 'አንዱን ድገም';

  @override
  String get shuffleOn => 'በተቀላቀለ ቅደም ተከተል እየተጫወተ ነው';

  @override
  String get shuffleOff => 'በቅደም ተከተል እየተጫወተ ነው';

  @override
  String get favorites => 'ተወዳጆች';

  @override
  String savedRecordings(int count) {
    return '$count የተቀመጡ ቅጂዎች';
  }

  @override
  String get noFavoritesYet => 'እስካሁን ተወዳጅ ቅጂ የለም';

  @override
  String get saveRecordingsToFavorites =>
      'በማህደርዎ ውስጥ ያለውን የልብ ምልክት በመጫን ቅጂዎችን ያስቀምጡ።';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String get historyTitle => 'የማዳመጥ ታሪክ';

  @override
  String get lastPlayed => 'መጨረሻ የተጫወተው';

  @override
  String positionLabel(String position) {
    return 'ቦታ $position';
  }

  @override
  String get continueListening => 'ማዳመጥ ቀጥል';

  @override
  String continueRecording(String title) {
    return '$titleን ቀጥል';
  }

  @override
  String get recentlyPlayed => 'በቅርቡ የተጫወቱ';

  @override
  String get clear => 'አጽዳ';

  @override
  String get clearHistoryTitle => 'የማዳመጥ ታሪክን ያጽዱ?';

  @override
  String get clearHistoryMessage => 'ማጫወት ይቆማል፤ የተቀመጡ የማዳመጥ ቦታዎችም ይወገዳሉ።';

  @override
  String get cancel => 'ሰርዝ';

  @override
  String get clearHistoryAction => 'ታሪክን አጽዳ';

  @override
  String get noListeningHistory => 'እስካሁን የማዳመጥ ታሪክ የለም';

  @override
  String get historyEmptyDetail => 'የሚያጫውቷቸው ቅጂዎች እዚህ ይታያሉ።';

  @override
  String positionAndDuration(String position, String duration) {
    return '$position / $duration';
  }

  @override
  String get settings => 'ቅንብሮች';

  @override
  String get language => 'ቋንቋ';

  @override
  String get chooseLanguage => 'በመተግበሪያው ውስጥ የሚጠቀሙበትን ቋንቋ ይምረጡ።';

  @override
  String get settingsLanguageDescription => 'የሚመርጡትን ቋንቋ ይምረጡ';

  @override
  String settingsVersion(String version) {
    return 'ስሪት $version';
  }

  @override
  String get versionUnavailable => 'ስሪቱ አልተገኘም';

  @override
  String get developer => 'አዘጋጅ';

  @override
  String get developerSubtitle => 'የአዘጋጅ መረጃ';

  @override
  String get developerPageTitle => 'የአዘጋጅ መረጃ';

  @override
  String get developerInformationEmpty => 'የአዘጋጅ መረጃ አልተሰጠም።';

  @override
  String get couldNotOpenLink =>
      'ይህን አገናኝ መክፈት አልተቻለም። የሚከፍተው መተግበሪያ መኖሩን ያረጋግጡ።';

  @override
  String get about => 'ስለ';

  @override
  String get aboutSubtitle => 'ስለዚህ መተግበሪያ';

  @override
  String get aboutPageTitle => 'ስለ መተግበሪያው';

  @override
  String get aboutApplicationDescription =>
      'ይህ መተግበሪያ የሼክ አብዱልከሪም ትምህርቶችን ከኢንተርኔት ውጭ ለማዳመጥ የተዘጋጀ የድምፅ ማህደር ነው። ቅጂዎቹ በመሣሪያዎ ላይ ይቀመጣሉ።';

  @override
  String get otherApps => 'ሌሎች መተግበሪያዎች';

  @override
  String get otherAppsSubtitle => 'ሌሎች መተግበሪያዎችን ያስሱ';

  @override
  String get otherAppsPageTitle => 'ሌሎች መተግበሪያዎች';

  @override
  String get otherAppsEmpty => 'እስካሁን ሌላ መተግበሪያ የለም።';

  @override
  String get exit => 'ውጣ';

  @override
  String get exitSubtitle => 'መተግበሪያውን ዝጋ';

  @override
  String get exitConfirmationTitle => 'ከመተግበሪያው መውጣት?';

  @override
  String get exitConfirmationMessage =>
      'መተግበሪያው ይዘጋል። ቅጂዎችዎ እና የተቀመጠው መረጃ አይሰረዙም።';

  @override
  String get exitAction => 'ውጣ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageOromo => 'Afaan Oromoo';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String couldNotLoadFavorites(String error) {
    return 'ተወዳጆችን መጫን አልተቻለም: $error';
  }

  @override
  String get invalidFavoritesData => 'ተወዳጆች በዚህ ማህደር ውስጥ የሌለ ቅጂ ይዘዋል።';

  @override
  String couldNotSaveFavorites(String error) {
    return 'ተወዳጆችን ማስቀመጥ አልተቻለም: $error';
  }

  @override
  String couldNotLoadHistory(String error) {
    return 'የማዳመጥ ታሪክን መጫን አልተቻለም: $error';
  }

  @override
  String get invalidHistoryData => 'ታሪኩ በዚህ ማህደር ውስጥ የሌለ ቅጂ ይዟል።';

  @override
  String couldNotSaveHistory(String error) {
    return 'የማዳመጥ ታሪክን ማስቀመጥ አልተቻለም: $error';
  }

  @override
  String couldNotSaveProgress(String error) {
    return 'የማጫወት ሂደትን ማስቀመጥ አልተቻለም: $error';
  }

  @override
  String couldNotClearHistory(String error) {
    return 'የማዳመጥ ታሪክን ማጽዳት አልተቻለም: $error';
  }

  @override
  String couldNotLoadLanguage(String error) {
    return 'የተቀመጠውን ቋንቋ መጫን አልተቻለም: $error';
  }

  @override
  String unsupportedLanguage(String language) {
    return 'የተቀመጠው ቋንቋ አይደገፍም: $language';
  }

  @override
  String couldNotSaveLanguage(String error) {
    return 'የቋንቋ ምርጫን ማስቀመጥ አልተቻለም: $error';
  }
}
