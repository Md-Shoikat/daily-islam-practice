import 'package:material_ui/material_ui.dart';

import '../models/voice.dart';
import '../services/audio_service.dart';
import '../services/settings_repository.dart';
import '../theme/app_palette.dart';
import 'common.dart';

/// 44px round play/pause button for `<id>`: plays `<id>_female.mp3` or
/// `<id>.mp3` by the chosen voice, falling back to the other voice.
/// Always shown. When neither file is bundled it is dimmed and a tap shows
/// "এই অংশের অডিও শীঘ্রই আসছে". Stops its own audio when removed (e.g. the
/// user leaves the screen).
class AudioPlayButton extends StatefulWidget {
  const AudioPlayButton({super.key, required this.id});

  final String id;

  @override
  State<AudioPlayButton> createState() => _AudioPlayButtonState();
}

class _AudioPlayButtonState extends State<AudioPlayButton> {
  final _audio = AudioService.instance;

  @override
  void dispose() {
    if (_audio.playingId.value == widget.id) _audio.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    final messenger = ScaffoldMessenger.of(context);
    final voice = SettingsRepository.maybeInstance?.voice ?? Voice.male;
    final ok = await _audio.toggle(widget.id, voice: voice);
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('অডিও চালানো যায়নি')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!_audio.hasAudio(widget.id)) {
      return Opacity(
        opacity: 0.45,
        child: RoundIconButton(
          key: Key('play-${widget.id}'),
          icon: Icons.play_arrow,
          tooltip: 'অডিও শীঘ্রই আসছে',
          background: p.green900,
          foreground: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('এই অংশের অডিও শীঘ্রই আসছে')),
              );
          },
        ),
      );
    }
    return ValueListenableBuilder<String?>(
      valueListenable: _audio.playingId,
      builder: (context, playing, _) {
        final isPlaying = playing == widget.id;
        return RoundIconButton(
          key: Key('play-${widget.id}'),
          icon: isPlaying ? Icons.pause : Icons.play_arrow,
          tooltip: isPlaying ? 'থামান' : 'শুনুন',
          background: p.green900,
          foreground: Colors.white,
          onPressed: _toggle,
        );
      },
    );
  }
}
