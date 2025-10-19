export class UserProfileResponse {
    constructor(email, username, gender, birthday, country, nativeLanguage, targetLanguage, proficiencyLevel, learningGoal, totalLearningHours, aiProgressScore, learningStreak, createdAt) {
        this.email = email
        this.username = username
        this.gender = gender
        this.birthday = birthday
        this.country = country
        this.nativeLanguage = nativeLanguage
        this.targetLanguage = targetLanguage
        this.proficiencyLevel = proficiencyLevel
        this.learningGoal = learningGoal
        this.totalLearningHours = totalLearningHours
        this.aiProgressScore = aiProgressScore
        this.learningStreak = learningStreak
        this.createdAt = createdAt
    }
}