import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../theme/app_palette.dart';
import 'common.dart';

/// Two 44px round play/pause buttons for recitation `<id>`, side by side,
/// labelled "পুরুষ" (`<id>.mp3`) and "মহিলা" (`<id>_female.mp3`). Keys:
/// `play-<id>` and `play-<id>_female`. A button whose file isn't bundled is
/// dimmed and a tap shows "এই অংশের অডিও শীঘ্রই আসছে". Playing one stops the
/// other (one shared player). Stops its own audio when removed (e.g. the
/// user leaves the screen).
class AudioPlayButton extends StatefulWidget {
  const AudioPlayButton({super.key, required this.id});

  final String id;

  @override
  State<AudioPlayButton> createState() => _AudioPlayButtonState();
}

class _AudioPlayButtonState extends State<AudioPlayButton> {
  final _audio = AudioService.instance;

  List<String> get _files => [widget.id, AudioService.femaleFile(widget.id)];

  @override
  void dispose() {
    if (_files.contains(_audio.playingId.value)) _audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _VoiceButton(file: _files[0], label: 'পুরুষ'),
        const SizedBox(width: 10),
        _VoiceButton(file: _files[1], label: 'মহিলা'),
      ],
    );
  }
}

class _VoiceButton extends StatelessWidget {
  const _VoiceButton({required this.file, required this.label});

  final String file;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final audio = AudioService.instance;
    final available = audio.hasAudio(file);
    final button = available
        ? ValueListenableBuilder<String?>(
            valueListenable: audio.playingId,
            builder: (context, playing, _) {
              final isPlaying = playing == file;
              return RoundIconButton(
                key: Key('play-$file'),
                icon: isPlaying ? Icons.pause : Icons.play_arrow,
                tooltip: isPlaying ? 'থামান' : '$label কণ্ঠে শুনুন',
                background: p.green900,
                foreground: Colors.white,
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  if (!await audio.toggle(file)) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('অডিও চালানো যায়নি')),
                    );
                  }
                },
              );
            },
          )
        : RoundIconButton(
            key: Key('play-$file'),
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
          );
    return Opacity(
      opacity: available ? 1 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11, color: p.textMuted)),
        ],
      ),
    );
  }
}
