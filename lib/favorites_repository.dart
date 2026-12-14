import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class FavoritesRepository {
  Future<Set<int>> loadFavorites();

  Future<void> saveFavorites(Set<int> recordingNumbers);
}

class FileFavoritesRepository implements FavoritesRepository {
  FileFavoritesRepository({Directory? directory}) : _directory = directory;

  final Directory? _directory;

  Future<File> _favoritesFile() async {
    final directory = _directory ?? await getApplicationSupportDirectory();
    return File('${directory.path}/favorites.json');
  }

  @override
  Future<Set<int>> loadFavorites() async {
    final file = await _favoritesFile();
    if (!await file.exists()) return <int>{};

    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('Favorites data must be a list.');
    }

    final favorites = <int>{};
    for (final item in decoded) {
      if (item is! int || item < 1 || !favorites.add(item)) {
        throw const FormatException(
            'Favorites data contains an invalid entry.');
      }
    }
    return favorites;
  }

  @override
  Future<void> saveFavorites(Set<int> recordingNumbers) async {
    if (recordingNumbers.any((number) => number < 1)) {
      throw ArgumentError.value(
        recordingNumbers,
        'recordingNumbers',
        'Recording numbers must be positive.',
      );
    }

    final file = await _favoritesFile();
    await file.parent.create(recursive: true);
    final sortedNumbers = recordingNumbers.toList()..sort();
    await file.writeAsString(jsonEncode(sortedNumbers), flush: true);
  }
}
