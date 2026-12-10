import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

/// Plays bundled recitation audio: `assets/audio/<id>.mp3`, where `<id>` is a
/// step id (lib/data/namaz_content.dart) or dua id (lib/data/duas.dart).
///
/// Only files that are actually bundled get a play button: [init] reads the
/// asset manifest once at startup.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  static const String folder = 'assets/audio/';

  static String assetPath(String id) => '$folder$id.mp3';

  Set<String> _available = {};

  /// Id currently playing, or null. Listen to update play/pause icons.
  final ValueNotifier<String?> playingId = ValueNotifier(null);

  AudioPlayer? _player;

  /// Reads which audio files are bundled. Safe to call more than once.
  Future<void> init({AssetBundle? bundle}) async {
    try {
      final manifest =
          await AssetManifest.loadFromAssetBundle(bundle ?? rootBundle);
      _available = idsFromAssets(manifest.listAssets());
    } catch (e) {
      debugPrint('AudioService: could not read asset manifest: $e');
      _available = {};
    }
  }

  /// Extracts ids from asset paths like `assets/audio/<id>.mp3`.
  @visibleForTesting
  static Set<String> idsFromAssets(Iterable<String> assets) => {
        for (final a in assets)
          if (a.startsWith(folder) &&
              a.endsWith('.mp3') &&
              !a.substring(folder.length).contains('/'))
            a.substring(folder.length, a.length - 4),
      };

  @visibleForTesting
  set available(Set<String> ids) => _available = ids;

  bool hasAudio(String id) => _available.contains(id);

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

  /// Plays [id], or pauses it if it is already playing.
  /// Returns false if the file could not be played.
  Future<bool> toggle(String id) async {
    if (playingId.value == id) {
      await stop();
      return true;
    }
    if (!hasAudio(id)) return false;
    final player = _ensurePlayer();
    try {
      await player.stop();
      await player.setAsset(assetPath(id));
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
