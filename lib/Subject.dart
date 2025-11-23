import 'package:flutter/material.dart';
enum Difficulty { Easy, Medium, Hard }
class SubjectModel {
  final String id;
  String name;
  Difficulty difficulty;
  double importance;

  SubjectModel({
    required this.id,
    this.name = '',
    this.difficulty = Difficulty.Medium,
    this.importance = 1.0,
  });

  double difficultyWeight() {
    // Assign numeric weight to difficulty
    switch (difficulty) {
      case Difficulty.Easy:
        return 1.0;
      case Difficulty.Medium:
        return 1.7;
      case Difficulty.Hard:
        return 2.6;
    }
  }

  /// Combined allocation weight (difficulty * importance)
  double combinedWeight() => difficultyWeight() * importance;
}