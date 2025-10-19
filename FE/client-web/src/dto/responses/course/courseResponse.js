export class CourseResponse {
  constructor(data) {
    this.id = data.id || ''
    this.imageUrl = data.imageUrl || ''
    this.title = data.title || ''
    this.theme = data.theme || ''
    this.description = data.description || ''
    this.language = data.language || ''
    this.level = data.level || ''
    this.published = data.published || false
    this.createdAt = data.createdAt || ''
  }
}

export class CoursePageResponse {
  constructor(data) {
    this.content = (data.content || []).map(course => new CourseResponse(course))
    this.pageable = data.pageable || {}
    this.last = data.last || false
    this.totalElements = data.totalElements || 0
    this.totalPages = data.totalPages || 0
    this.numberOfElements = data.numberOfElements || 0
    this.first = data.first || false
    this.size = data.size || 0
    this.number = data.number || 0
    this.sort = data.sort || []
    this.empty = data.empty || false
  }
}

export class AdminCategoryResponse {
  constructor(data) {
    this.theme = data.theme || ''
    this.count = data.count || 0
  }
}

export class AdminCategoryListResponse {
  constructor(data) {
    this.categories = (data || []).map(category => new AdminCategoryResponse(category))
  }
}

export class CourseSectionResponse {
  constructor(data) {
    this.id = data.id || ''
    this.courseId = data.courseId || ''
    this.title = data.title || ''
    this.orderIndex = data.orderIndex || 0
  }
}

export class CourseSectionListResponse {
  constructor(data) {
    this.sections = (data || []).map(section => new CourseSectionResponse(section))
  }
}

export class LessonResponse {
  constructor(data) {
    this.id = data.id || ''
    this.title = data.title || ''
    this.content = data.content || ''
    this.imageUrl = data.imageUrl || ''
    this.audioUrl = data.audioUrl || ''
    this.videoUrl = data.videoUrl || ''
    this.orderIndex = data.orderIndex || 0
    this.courseSectionId = data.courseSectionId || ''
    this.durationSec = data.durationSec || 0
  }
}

export class LessonListResponse {
  constructor(data) {
    this.lessons = (data || []).map(lesson => new LessonResponse(lesson))
  }
}

export class ExerciseResponse {
  constructor(data) {
    this.id = data.id || ''
    this.title = data.title || ''
    this.type = data.type || ''
    this.description = data.description || ''
    this.maxScore = data.maxScore || 0
    this.orderIndex = data.orderIndex || 0
    this.createdAt = data.createdAt || ''
    this.lessonId = data.lessonId || ''
  }
}

export class ExerciseListResponse {
  constructor(data) {
    this.exercises = (data || []).map(exercise => new ExerciseResponse(exercise))
  }
}

export class ExerciseQuestionResponse {
  constructor(data) {
    this.id = data.id || ''
    this.exerciseId = data.exerciseId || ''
    this.questionText = data.questionText || ''
    this.questionType = data.questionType || ''
    this.mediaUrl = data.mediaUrl || ''
    this.difficultyLevel = data.difficultyLevel || ''
    this.orderIndex = data.orderIndex || 0
    this.scoreWeight = data.scoreWeight || 0
  }
}

export class ExerciseQuestionListResponse {
  constructor(data) {
    this.questions = (data || []).map(question => new ExerciseQuestionResponse(question))
  }
}

export class ExerciseAnswerResponse {
  constructor(data) {
    this.id = data.id || ''
    this.answerText = data.answerText || ''
    this.correct = data.correct || false
    this.questionId = data.questionId || ''
  }
}

export class ExerciseAnswerListResponse {
  constructor(data) {
    this.answers = (data || []).map(answer => new ExerciseAnswerResponse(answer))
  }
}