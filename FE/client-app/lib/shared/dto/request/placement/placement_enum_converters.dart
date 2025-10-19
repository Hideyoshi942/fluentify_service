import '../../response/placement/placement_enums.dart';

class PlacementEnumConverters {
  static String attemptStatusToString(AttemptStatus status) {
    switch (status) {
      case AttemptStatus.inProgress:
        return 'IN_PROGRESS';
      case AttemptStatus.submitted:
        return 'SUBMITTED';
      case AttemptStatus.graded:
        return 'GRADED';
      case AttemptStatus.cancelled:
        return 'CANCELLED';
    }
  }

  static String levelTagToString(LevelTag? level) {
    if (level == null) return 'NONE';
    switch (level) {
      case LevelTag.none:
        return 'NONE';
      case LevelTag.beginner:
        return 'BEGINNER';
      case LevelTag.a1:
        return 'A1';
      case LevelTag.a2:
        return 'A2';
      case LevelTag.b1:
        return 'B1';
      case LevelTag.b2:
        return 'B2';
      case LevelTag.c1:
        return 'C1';
      case LevelTag.c2:
        return 'C2';
      case LevelTag.n5:
        return 'N5';
      case LevelTag.n4:
        return 'N4';
      case LevelTag.n3:
        return 'N3';
      case LevelTag.n2:
        return 'N2';
      case LevelTag.n1:
        return 'N1';
    }
  }

  static String skillToString(Skill skill) {
    switch (skill) {
      case Skill.grammar:
        return 'GRAMMAR';
      case Skill.vocab:
        return 'VOCAB';
      case Skill.reading:
        return 'READING';
      case Skill.listening:
        return 'LISTENING';
    }
  }

  static String languageTagToString(LanguageTag language) {
    switch (language) {
      case LanguageTag.english:
        return 'ENGLISH';
      case LanguageTag.vietnamese:
        return 'VIETNAMESE';
      case LanguageTag.japanese:
        return 'JAPANESE';
    }
  }

  static String placementTypeToString(PlacementType type) {
    switch (type) {
      case PlacementType.firstTest:
        return 'FIRST_TEST';
      case PlacementType.ielts:
        return 'IELTS';
      case PlacementType.toeic:
        return 'TOEIC';
      case PlacementType.jlpt:
        return 'JLPT';
      case PlacementType.natTest:
        return 'NAT_TEST';
    }
  }

  static String questionTypeToString(QuestionType type) {
    switch (type) {
      case QuestionType.singleChoice:
        return 'SINGLE_CHOICE';
      case QuestionType.multiChoice:
        return 'MULTI_CHOICE';
      case QuestionType.trueFalse:
        return 'TRUE_FALSE';
      case QuestionType.fillInBlank:
        return 'FILL_IN_BLANK';
      case QuestionType.sentenceReorder:
        return 'SENTENCE_REORDER';
      case QuestionType.openEnded:
        return 'OPEN_ENDED';
      case QuestionType.listening:
        return 'LISTENING';
      case QuestionType.speaking:
        return 'SPEAKING';
    }
  }

  static String exerciseDifficultyToString(ExerciseDifficulty difficulty) {
    switch (difficulty) {
      case ExerciseDifficulty.easy:
        return 'EASY';
      case ExerciseDifficulty.medium:
        return 'MEDIUM';
      case ExerciseDifficulty.hard:
        return 'HARD';
    }
  }
}
