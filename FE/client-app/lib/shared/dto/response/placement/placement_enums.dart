enum LevelTag { none, beginner, a1, a2, b1, b2, c1, c2, n5, n4, n3, n2, n1 }

enum LanguageTag { english, vietnamese, japanese }

enum PlacementType { firstTest, ielts, toeic, jlpt, natTest }

enum Skill { grammar, vocab, reading, listening }

enum QuestionType {
  singleChoice,
  multiChoice,
  trueFalse,
  fillInBlank,
  sentenceReorder,
  openEnded,
  listening,
  speaking,
}

enum ExerciseDifficulty { easy, medium, hard }

enum AttemptStatus { inProgress, submitted, graded, cancelled }

LevelTag levelTagFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'BEGINNER':
      return LevelTag.beginner;
    case 'A1':
      return LevelTag.a1;
    case 'A2':
      return LevelTag.a2;
    case 'B1':
      return LevelTag.b1;
    case 'B2':
      return LevelTag.b2;
    case 'C1':
      return LevelTag.c1;
    case 'C2':
      return LevelTag.c2;
    case 'N5':
      return LevelTag.n5;
    case 'N4':
      return LevelTag.n4;
    case 'N3':
      return LevelTag.n3;
    case 'N2':
      return LevelTag.n2;
    case 'N1':
      return LevelTag.n1;
    default:
      return LevelTag.none;
  }
}

LanguageTag languageFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'ENGLISH':
      return LanguageTag.english;
    case 'VIETNAMESE':
      return LanguageTag.vietnamese;
    case 'JAPANESE':
      return LanguageTag.japanese;
    default:
      return LanguageTag.english;
  }
}

PlacementType placementTypeFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'FIRST_TEST':
      return PlacementType.firstTest;
    case 'IELTS':
      return PlacementType.ielts;
    case 'TOEIC':
      return PlacementType.toeic;
    case 'JLPT':
      return PlacementType.jlpt;
    case 'NAT_TEST':
      return PlacementType.natTest;
    default:
      return PlacementType.firstTest;
  }
}

Skill skillFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'GRAMMAR':
      return Skill.grammar;
    case 'VOCAB':
      return Skill.vocab;
    case 'READING':
      return Skill.reading;
    case 'LISTENING':
      return Skill.listening;
    default:
      return Skill.grammar;
  }
}

QuestionType questionTypeFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'SINGLE_CHOICE':
      return QuestionType.singleChoice;
    case 'MULTI_CHOICE':
      return QuestionType.multiChoice;
    case 'TRUE_FALSE':
      return QuestionType.trueFalse;
    case 'FILL_IN_BLANK':
      return QuestionType.fillInBlank;
    case 'SENTENCE_REORDER':
      return QuestionType.sentenceReorder;
    case 'OPEN_ENDED':
      return QuestionType.openEnded;
    case 'LISTENING':
      return QuestionType.listening;
    case 'SPEAKING':
      return QuestionType.speaking;
    default:
      return QuestionType.singleChoice;
  }
}

ExerciseDifficulty difficultyFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'EASY':
      return ExerciseDifficulty.easy;
    case 'MEDIUM':
      return ExerciseDifficulty.medium;
    case 'HARD':
      return ExerciseDifficulty.hard;
    default:
      return ExerciseDifficulty.easy;
  }
}

AttemptStatus attemptStatusFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'IN_PROGRESS':
      return AttemptStatus.inProgress;
    case 'SUBMITTED':
      return AttemptStatus.submitted;
    case 'GRADED':
      return AttemptStatus.graded;
    case 'CANCELLED':
      return AttemptStatus.cancelled;
    default:
      return AttemptStatus.inProgress;
  }
}
