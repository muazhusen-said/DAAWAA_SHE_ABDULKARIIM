import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class LocalePreferencesRepository {
  Future<String?> loadLanguageCode();

  Future<void> saveLanguageCode(String languageCode);
}

class FileLocalePreferencesRepository implements LocalePreferencesRepository {
  FileLocalePreferencesRepository({Directory? directory})
      : _directory = directory;

  final Directory? _directory;

  Future<File> _preferencesFile() async {
    final directory = _directory ?? await getApplicationSupportDirectory();
    return File('${directory.path}/language.txt');
  }

  @override
  Future<String?> loadLanguageCode() async {
    final file = await _preferencesFile();
    if (!await file.exists()) return null;

    final languageCode = (await file.readAsString()).trim();
    if (languageCode.isEmpty) {
      throw const FormatException('Saved language preference is empty.');
    }
    return languageCode;
  }

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    final file = await _preferencesFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(languageCode, flush: true);
  }
}
