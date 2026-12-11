import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../models/voice.dart';

/// Plays bundled recitation audio. `<id>` is a step id
/// (lib/data/namaz_content.dart) or dua id (lib/data/duas.dart); the male
/// voice is `assets/audio/<id>.mp3`, the female `assets/audio/<id>_female.mp3`.
/// The chosen voice is used when its file exists, otherwise the other one.
///
/// [init] reads the asset manifest once at startup to know which files exist.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  static const String folder = 'assets/audio/';

  /// Path of a file stem (`<id>` or `<id>_female`).
  static String assetPath(String file) => '$folder$file.mp3';

  Set<String> _available = {};

  /// Id currently playing, or null. Listen to update play/pause icons.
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

  /// Tests: resolve the file but don't touch the audio plugin.
  @visibleForTesting
  bool dryRun = false;

  @visibleForTesting
  set available(Set<String> ids) => _available = ids;

  /// Whether [id] has a file in either voice.
  bool hasAudio(String id) =>
      _available.contains(id) || _available.contains('${id}_female');

  /// File stem to play for [id] in [voice]: that voice's file, else the other
  /// voice's, else null.
  String? fileFor(String id, Voice voice) {
    for (final v in [voice, voice.other]) {
      final file = '$id${v.fileSuffix}';
      if (_available.contains(file)) return file;
    }
    return null;
  }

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

  /// Plays [id] in [voice] (see [fileFor]), or stops it if it is already
  /// playing. Returns false if the file could not be played.
  Future<bool> toggle(String id, {Voice voice = Voice.male}) async {
    if (playingId.value == id) {
      await stop();
      return true;
    }
    final file = fileFor(id, voice);
    if (file == null) return false;
    lastRequestedFile = file;
    if (dryRun) {
      playingId.value = id;
      return true;
    }
    final player = _ensurePlayer();
    try {
      await player.stop();
      await player.setAsset(assetPath(file));
      playingId.value = id;
      // play() completes when playback ends, so don't await it.
      player.play().catchError((Object e) {
        debugPrint('AudioService: play failed: $e');
        playingId.value = null;
      });
      return true;
    } catch (e) {
      debugPrint('AudioService: could not load $id: $e');
      playingId.value = null;
      return false;
    }
  }

  Future<void> stop() async {
    playingId.value = null;
    await _player?.stop();
  }
}
