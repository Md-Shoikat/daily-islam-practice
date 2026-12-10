import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../theme/app_palette.dart';
import 'common.dart';

/// 44px round play/pause button for `assets/audio/<id>.mp3`.
/// Always shown. When that file is not bundled it is dimmed and a tap shows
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
    final ok = await _audio.toggle(widget.id);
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
