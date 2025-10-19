export class UserLessonProgressResponse {
  constructor(data) {
    this.id = data.id;
    this.userId = data.userId;
    this.lessonId = data.lessonId;
    this.lessonTitle = data.lessonTitle;
    this.status = data.status;
    this.startedAt = data.startedAt;
    this.completedAt = data.completedAt;
    this.lastAccessedAt = data.lastAccessedAt;
  }

  isCompleted() {
    return this.status === 'Completed';
  }

  isInProgress() {
    return this.status === 'InProgress';
  }

  isNotStarted() {
    return this.status === 'NotStarted';
  }
}
