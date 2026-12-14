import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:daawaa_she_abdulkariim/favorites_repository.dart';

void main() {
  test('favorites persist across repository instances', () async {
    final directory = await Directory.systemTemp.createTemp(
      'daawaa-favorites-test-',
    );
    addTearDown(() => directory.delete(recursive: true));

    final repository = FileFavoritesRepository(directory: directory);
    await repository.saveFavorites({1, 7, 27});

    final reopenedRepository = FileFavoritesRepository(directory: directory);
    expect(await reopenedRepository.loadFavorites(), {1, 7, 27});
  });
}
