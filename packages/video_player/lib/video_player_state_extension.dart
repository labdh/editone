import 'package:video_player/video_player.dart';

extension VideoPlayerStateExtension on VideoPlayerValue {
  bool get isFinished {
    return position.inMilliseconds >= duration.inMilliseconds - 500;
  }

  double get progress {
    return position.inMilliseconds / (duration.inMilliseconds > 0 ? duration.inMilliseconds : 1);
  }
}
