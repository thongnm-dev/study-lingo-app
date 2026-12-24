import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/services/sound_player.dart';

class JustAudioSoundPlayer implements SoundPlayer {
  JustAudioSoundPlayer({required this.baseUrl});

  final String baseUrl;
  late final AudioPlayer _recording = AudioPlayer();
  late final AudioPlayer _effect = AudioPlayer();

  @override
  Future<void> play(String src) =>
      _start(_recording, AudioSource.uri(Uri.parse('$baseUrl/v1/media/$src')));

  @override
  Future<void> stop() => _recording.stop();

  @override
  Future<void> answered({required bool correct}) => _start(
    _effect,
    AudioSource.asset('assets/sounds/${correct ? 'right' : 'wrong'}.wav'),
  );

  static Future<void> _start(AudioPlayer player, AudioSource source) async {
    try {
      await player.setAudioSource(source);
      await player.play();
    } on PlayerException {
      // No network or a broken file. The learner can press play again.
    } on PlayerInterruptedException {
      // Another sound took over.
    } on PlatformException {
      // The device has no sound output.
    }
  }
}
