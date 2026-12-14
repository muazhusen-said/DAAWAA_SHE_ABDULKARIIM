import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:daawaa_she_abdulkariim/locale_preferences_repository.dart';

void main() {
  test('selected language persists across repository instances', () async {
    final directory = await Directory.systemTemp.createTemp(
      'daawaa-language-test-',
    );
    addTearDown(() => directory.delete(recursive: true));

    final repository = FileLocalePreferencesRepository(directory: directory);
    await repository.saveLanguageCode('om');

    final reopenedRepository = FileLocalePreferencesRepository(
      directory: directory,
    );
    expect(await reopenedRepository.loadLanguageCode(), 'om');
  });
}
