export class UserLessonProgressRequest {
  constructor(lessonId) {
    this.lessonId = lessonId;
  }

  toJSON() {
    return {
      lessonId: this.lessonId
    };
  }
}
