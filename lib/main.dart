import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final artworkUri = await _cachePlayerArtwork();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.daawaa_she_abdulkariim.audio',
    androidNotificationChannelName: 'Daawaa audio playback',
    androidNotificationOngoing: true,
  );
  runApp(DaawaaApp(artworkUri: artworkUri));
}

Future<Uri> _cachePlayerArtwork() async {
  final imageData = await rootBundle.load(
    'assets/images/sheikh_abdulkariim.jpg',
  );
  final directory = await getApplicationSupportDirectory();
  final imageFile = File('${directory.path}/sheikh_abdulkariim.jpg');
  await imageFile.writeAsBytes(
    imageData.buffer.asUint8List(
      imageData.offsetInBytes,
      imageData.lengthInBytes,
    ),
    flush: true,
  );
  return imageFile.uri;
}
