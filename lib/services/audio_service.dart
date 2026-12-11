import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Plays bundled recitation audio. Each recitation `<id>` (a step id from
/// lib/data/namaz_content.dart or a dua id from lib/data/duas.dart) has two
/// voices: male `assets/audio/<id>.mp3` and female
/// `assets/audio/<id>_female.mp3`. This service works with file stems
/// (`<id>` or `<id>_female`); see [femaleFile].
///
/// [init] reads the asset manifest once at startup to know which files exist.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  static const String folder = 'assets/audio/';

  /// Path of a file stem (`<id>` or `<id>_female`).
  static String assetPath(String file) => '$folder$file.mp3';

  /// Female-voice file stem of [id].
  static String femaleFile(String id) => '${id}_female';

  Set<String> _available = {};

  /// File stem currently playing, or null. Listen to update play/pause icons.
  final ValueNotifier<String?> playingId = ValueNotifier(null);

  AudioPlayer? _player;

  /// Reads which audio files are bundled. Safe to call more than once.
  Future<void> init({AssetBundle? bundle}) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(
        bundle ?? rootBundle,
      );
      _available = idsFromAssets(manifest.listAssets());
    } catch (e) {
      debugPrint('AudioService: could not read asset manifest: $e');
      _available = {};
    }
  }

  /// Extracts file stems from asset paths like `assets/audio/<id>.mp3` (also
  /// `<id>_female`).
  @visibleForTesting
  static Set<String> idsFromAssets(Iterable<String> assets) => {
    for (final a in assets)
      if (a.startsWith(folder) &&
          a.endsWith('.mp3') &&
          !a.substring(folder.length).contains('/'))
        a.substring(folder.length, a.length - 4),
  };

  /// File stem of the last [toggle] that started playback (for tests).
  @visibleForTesting
  String? lastRequestedFile;

  /// Tests: don't touch the audio plugin.
  @visibleForTesting
  bool dryRun = false;

  @visibleForTesting
  set available(Set<String> files) => _available = files;

  /// Whether the file stem [file] is bundled.
  bool hasAudio(String file) => _available.contains(file);

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer();
    // Only "finished" resets the icon; stopping is handled in [stop]. (A
    // not-playing event also arrives right after loading, before play().)
    player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        playingId.value = null;
        player.stop();
      }
    });
    return _player = player;
  }

  /// Plays the file stem [file], or stops it if it is already playing. One
  /// shared player, so starting a file stops whatever else was playing.
  /// Returns false if the file could not be played.
  Future<bool> toggle(String file) async {
    if (playingId.value == file) {
      await stop();
      return true;
    }
    if (!hasAudio(file)) return false;
    lastRequestedFile = file;
    if (dryRun) {
      playingId.value = file;
      return true;
    }
    final player = _ensurePlayer();
    try {
      await player.stop();
      await player.setAsset(assetPath(file));
      playingId.value = file;
      // play() completes when playback ends, so don't await it.
      player.play().catchError((Object e) {
        debugPrint('AudioService: play failed: $e');
        playingId.value = null;
      });
      return true;
    } catch (e) {
      debugPrint('AudioService: could not load $file: $e');
      playingId.value = null;
      return false;
    }
  }

  Future<void> stop() async {
    playingId.value = null;
    await _player?.stop();
  }
}
