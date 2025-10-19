export class UpdateUserProfileRequest {
  constructor({
    email,
    username,
    gender,
    birthday,
    country,
    nativeLanguage,
    targetLanguage,
    proficiencyLevel,
    learningGoal,
    accountStatus,
    learningStreak,
    totalLearningHours,
    aiProgressScore,
  } = {}) {
    this.email = email;
    this.username = username;
    this.gender = gender;
    this.birthday = birthday;
    this.country = country;
    this.nativeLanguage = nativeLanguage;
    this.targetLanguage = targetLanguage;
    this.proficiencyLevel = proficiencyLevel;
    this.learningGoal = learningGoal;
    this.accountStatus = accountStatus;
    this.learningStreak = learningStreak;
    this.totalLearningHours = totalLearningHours;
    this.aiProgressScore = aiProgressScore;
  }
}
