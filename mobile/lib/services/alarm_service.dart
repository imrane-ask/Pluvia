
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class AlarmService {
  static final AudioPlayer _player = AudioPlayer();

  static bool _isPlaying = false;

  static bool get isPlaying => _isPlaying;

  static Future<void> startAlarm() async {
    if (_isPlaying) return;

    _isPlaying = true;

    try {
      await _player.setReleaseMode(
        ReleaseMode.loop,
      );

      await _player.setVolume(0.7);

      await _player.play(
        AssetSource('audio/alarm.wav'),
      );

      final hasVibrator =
          await Vibration.hasVibrator();

      if (hasVibrator == true) {
        await Vibration.vibrate(
          pattern: [0, 500, 300, 500, 300, 1000],
        );
      }
    } catch (_) {
      await stopAlarm();
      rethrow;
    }
  }

  static Future<void> stopAlarm() async {
    _isPlaying = false;

    try {
      await _player.stop();
    } finally {
      await Vibration.cancel();
    }
  }
}
