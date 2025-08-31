import 'package:hive/hive.dart';

part 'user_progress.g.dart';

/// A class representing the user's progress in the game.
@HiveType(typeId: 0)
class UserProgress extends HiveObject {
  /// The ID of the last completed level in a category.
  @HiveField(0)
  final Map<String, int> completedLevels;

  /// The user's high scores for each level.
  @HiveField(1)
  final Map<String, int> highScores;

  /// Creates a new user progress object.
  UserProgress({required this.completedLevels, required this.highScores});
}