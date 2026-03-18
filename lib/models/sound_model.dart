import 'package:audioplayers/audioplayers.dart';

class SoundModel {
  final AudioPlayer _player = AudioPlayer();
  Future<void> playCountdown() async {
    await _player.stop();
    await _player.play(AssetSource('sounds/countdown.mp3'));
  }

  Future<void> stopCountdown() async {
    await _player.stop();
  }
}
