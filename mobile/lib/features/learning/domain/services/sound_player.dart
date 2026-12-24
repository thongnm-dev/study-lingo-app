/// Plays recordings of the lessons and the sounds after an answer. Never
/// throws: the text is always on the screen too.
abstract class SoundPlayer {
  /// Plays a recording, in place of the one playing now.
  Future<void> play(String src);

  Future<void> stop();

  Future<void> answered({required bool correct});
}
