export const OAUTH_CONFIG = {
  clientId: "888191768830-7b1kv9socjcape84oimromm84r8665rl.apps.googleusercontent.com",
  redirectUri: "http://localhost:3000/authenticate",
  authUri: "https://accounts.google.com/o/oauth2/auth",
};

export const CONFIG = {
  IDENTITY_API_GATEWAY: "http://localhost:8888/api/v1/identity",
  NOTIFICATION_API_GATEWAY: "http://localhost:8888/api/v2/notification",
  COURSE_API_GATEWAY: "http://localhost:8888/api/v3/course",
  AI_ASSISTANT_API_GATEWAY: "http://localhost:8888/api/v4/ai-assistant",
  SPEECH_VOICE_API_GATEWAY: "http://localhost:8888/api/v5/speech-voice"
};

export const API_CONFIG = {
  // Pre API
  USERS_API: "/users",
  USER_LOGIN_API: "/profile/account-status",

  // Admin API
  GET_ALL_ACCOUNT: "/auth",
  GET_LIST_ALL_ACCOUNT: "/auth/list",
  GET_COUNT_ACCOUNT: "/auth/all", 
  UPDATE_USER_ACCOUNT: "/auth",
  UPDATE_USER_AVATAR_PROFILE: "/profile/update/avatar",
  GET_USER_BY_ID: "/users",
  GET_PROFILE_BY_ACCOUNT_ID: "/profile",
  SET_PASSWORD: "/auth/set-password",

  // Identity API
  REGISTER: "/users/registration",
  LOGIN: "/auth/login",
  LOGOUT: "/auth/logout",
  FORGOT_PASSWORD: "/auth/forgot-password",
  VERIFY_FORGOT_PASSWORD_CODE: "/auth/verify-forgot-password-code",
  RESET_PASSWORD: "/auth/reset-password",
  REFRESH_TOKEN: "/auth/refresh",
  IS_VALID_TOKEN: "/auth/introspect",
  CREATE_PASSWORD_USER_GOOGLE: "/users/create-password",
  IS_VALID_PASSWORD: "/users/is-valid-password",
  CHANGE_PASSWORD: "/users/change-password",
  // Profile API
  GET_MY_PROFILE: "/profile/my-profile",
  UPDATE_MY_PROFILE: "/profile/update",
  UPDATE_MY_PROFILE_AVATAR: "/profile/update/avatar",

  // Notification API
  // Export
  EXPORT_NOTIFICATION_SYSTEM: "/notification/export",

  // System
  GET_ALL_NOTIFICATION_SYSTEM: "/notification/system",
  GET_ALL_NOTIFICATION_SYSTEM_USER: "/notification/system/user",
  CREATE_NOTIFICATION_FOR_ALL_USER: "/notification/create/all",
  CREATE_NOTIFICATION_FOR_USER: "/notification/create",

  // User
  GET_ALL_NOTIFICATION_USER: "/notification/user",
  GET_NOTIFICATION_UNREAD: "/notification/unread",
  GET_COUNT_NOTIFICATION_UNREAD: "/notification/unread-count",
  MARK_READ_NOTIFICATION: "/notification/read",

  // Course API
  GET_ALL_COURSES: "/courses",
  GET_ALL_COURSES_PUBLIC: "/courses/isPublished",
  GET_ALL_CATEGORIES_AND_COURSES_OF_CATEGORY: "/courses/categories",
  GET_ADMIN_CATEGORIES: "/courses/admin/categories",
  GET_COURSE_BY_ID: "/courses",
  CREATE_COURSE: "/courses/create",
  CREATE_COURSE_ALT: "/courses/create",
  CREATE_COURSE_ADMIN: "/admin/courses",
  UPDATE_COURSE: "/courses/update",
  DELETE_COURSE: "/courses/delete",
  PUBLISH_COURSE: "/courses/publish",
  IN_PROGRESS_COURSE: "/courses/isPublished/in-progress",
  COMPLETED_COURSE: "/courses/isPublished/completed",
  SUGGEST_COURSE: "/courses/isPublished/suggest",

  // Course Section
  GET_ALL_COURSE_SECTIONS: "/course-sections",
  GET_COURSE_SECTIONS_BY_COURSE_ID: "/course-sections/course",
  CREATE_COURSE_SECTION: "/course-sections/create",
  UPDATE_COURSE_SECTION: "/course-sections/update",
  DELETE_COURSE_SECTION: "/course-sections/delete",

  // Lessons
  GET_ALL_COURSE_LESSONS: "/lessons",
  GET_LESSONS_BY_SECTION_ID: "/lessons/section",
  GET_LESSON_BY_ID: "/lessons",
  CREATE_LESSON: "/lessons/create",
  UPDATE_LESSON: "/lessons/update",
  DELETE_LESSON: "/lessons/delete",

  // Exercises
  GET_EXERCISES_BY_LESSON_ID: "/exercises/lesson",
  GET_EXERCISE_QUESTIONS: "/exercise-questions/exercise",

  // Exercises
  GET_ALL_EXERCISES: "/exercises",
  CREATE_EXERCISE: "/exercises/create",
  DELETE_EXERCISE: "/exercises/delete",
  UPDATE_EXERCISE: "/exercises/update",

  // Exercise Questions
  GET_ALL_EXERCISE_QUESTIONS: "/exercise-questions",
  CREATE_EXERCISE_QUESTION: "/exercise-questions/create",
  DELETE_EXERCISE_QUESTION: "/exercise-questions/delete",
  UPDATE_EXERCISE_QUESTION: "/exercise-questions/update",
  CREATE_IMPORT_EXERCISE_QUESTION: "/exercise-questions/create/import",

  // Exercise Answers
  CREATE_EXERCISE_ANSWER: "/exercise-answers/create",
  DELETE_EXERCISE_ANSWER: "/exercise-answers/delete",
  UPDATE_EXERCISE_ANSWER: "/exercise-answers/update",
  CREATE_IMPORT_EXERCISE_ANSWER: "/exercise-answers/create/import",
  GET_EXERCISE_ANSWERS: "/exercise-answers",


  // Enroll Course
  ENROLL_COURSE: "/enrollments/create",
  VALIDATE_ENROLL_COURSE: "/enrollments/validate",
  My_ENROLL_COURSE: "/enrollments/my-enrollment",

  // User Exercise Attempt
  USER_EXERCISE_ATTEMPT_CREATE: "/user-exercise-attempts/create",
  USER_EXERCISE_ATTEMPT_UPDATE: "/user-exercise-attempts/update",
  USER_EXERCISE_ATTEMPT_DELETE: "/user-exercise-attempts/delete",

  // User Exercise Result
  USER_EXERCISE_GET_MY_EXERCISE_RESULT: "/user-exercise-results/my-exercise-result",
  USER_EXERCISE_RESULT_CREATE: "/user-exercise-results/create",
  USER_EXERCISE_RESULT_UPDATE: "/user-exercise-results/update",
  USER_EXERCISE_RESULT_DELETE: "/user-exercise-results/delete",

  // User Question Attempt
  USER_QUESTION_ATTEMPT_CREATE: "/user-question-attempts/create",
  USER_QUESTION_ATTEMPT_UPDATE: "/user-question-attempts/update",
  USER_QUESTION_ATTEMPT_DELETE: "/user-question-attempts/delete",

  // Lesson Progress
  CREATE_LESSON_PROGRESS: "/user-lesson-progress/create",
  COMPLETE_LESSON_PROGRESS: "/user-lesson-progress/complete",
  STATUS_LESSON_PROGRESS: "/user-lesson-progress/status",

  // AI Chat Assistant
  AI_ASSISTANT: "/ai-assistant",
  AI_ASSISTANT_CHAT: "/ai-assistant/chat",
  AI_ASSISTANT_CHAT_WITH_IMAGE: "/ai-assistant/chat-with-image",

  // Health Checker Service
  HEALTH_CHECKER: "http://localhost:8888/admin/ping",

  // Writing Task
  GET_ALL_WRITING_TASKS: "/writing",
  GET_ALL_WRITING_TASKS_ADMIN: "/writing/admin",
  GET_WRITING_TASK_BY_ID: "/writing",
  CREATE_WRITING_TASK: "/writing/create",
  DELETE_WRITING_TASK: "/writing/delete",
  UPDATE_WRITING_TASK: "/writing/update",

  // Writing Ask AI
  ASK_AI: "/ai/chat",

  // Writing Submit Writing
  SUBMIT_WRITING: "/ai/chat-with-image",

  // Writing History
  GET_WRITING_HISTORY: "/writing/turn",
  GET_WRITING_HISTORY_BY_ID: "/writing/turn",

  // Speaking with AI
  SPEAKING_CHAT_WITH_AI: "/speaking/chat-ai",
  SPEAKING_WITH_AI: "/speaking/speaking-ai",
  SPEAKING_PRONOUNCE_AI: "/speaking/pronounce-ai",
  SPEAKING_GET_ALL_ADMIN: "/speaking/admin",
  SPEAKING_GET_ALL_USER: "/speaking/user",
  SPEAKING_GET_BY_ID: "/speaking/user",
  SPEAKING_CREATE: "/speaking/create",
  SPEAKING_UPDATE: "/speaking/update",
  SPEAKING_DELETE: "/speaking/delete",

  // Speaking History
  SPEAKING_HISTORY: "/speaking/history",
  SPEAKING_HISTORY_GET_BY_ID: "/speaking/history",

  // Pronounce Task
  PRONOUNCE_TASK_GET_ALL_ADMIN: "/pronounce/admin",
  PRONOUNCE_TASK_GET_ALL: "/pronounce",
  PRONOUNCE_TASK_GET_BY_ID: "/pronounce",
  PRONOUNCE_TASK_CREATE: "/pronounce/create",
  PRONOUNCE_TASK_UPDATE: "/pronounce/update",
  PRONOUNCE_TASK_DELETE: "/pronounce/delete",

  // Pronounce History
  PRONOUNCE_HISTORY: "/pronounce/history",
  PRONOUNCE_HISTORY_GET_BY_ID: "/pronounce/source",

  // Placement
  PLACEMENT_GET_PAGE_ALL: "/placement/all",
  PLACEMENT_GET_LIST_FOR_USER: "/placement/user",
  PLACEMENT_GET_TYPE_TEST: "/placement/type-test",
  PLACEMENT_GET_FIRST_TEST: "/placement/first-test",
  PLACEMENT_GET_BY_ID: "/placement",
  PLACEMENT_CREATE: "/placement/create",
  PLACEMENT_UPDATE: "/placement/update",
  PLACEMENT_DELETE: "/placement/delete",

  // Question
  PLACEMENT_QUESTION_GET_LIST: "/placement-question",
  PLACEMENT_QUESTION_GET_PAGE_ADMIN: "/placement-question/admin",
  PLACEMENT_QUESTION_GET_BY_ID: "/placement-question",
  PLACEMENT_QUESTION_CREATE: "/placement-question/create",
  PLACEMENT_QUESTION_UPDATE: "/placement-question/update",
  PLACEMENT_QUESTION_DELETE: "/placement-question/delete",
  PLACEMENT_QUESTION_DELETE_ALL: "/placement-question/delete-all",
  PLACEMENT_QUESTION_CREATE_IMPORT: "/placement-question/create/import",

  // Answer
  PLACEMENT_ANSWER_GET_BY_QUESTION_ID: "/placement-answer/question",
  PLACEMENT_ANSWER_CREATE: "/placement-answer/create",
  PLACEMENT_ANSWER_UPDATE: "/placement-answer/update",
  PLACEMENT_ANSWER_DELETE: "/placement-answer/delete",
  PLACEMENT_ANSWER_DELETE_ALL: "/placement-answer/delete-all",
  PLACEMENT_ANSWER_CREATE_IMPORT: "/placement-answer/create/import",

  // Attempt
  PLACEMENT_ATTEMPT_GET_MY: "/placement-attempt/my-placement-attempt",
  PLACEMENT_ATTEMPT_CREATE: "/placement-attempt/create",
  PLACEMENT_ATTEMPT_UPDATE: "/placement-attempt/update",

  // Detail
  PLACEMENT_DETAIL_GET_MY: "/placement-detail/my-placement-detail",
  PLACEMENT_DETAIL_CREATE: "/placement-detail/create",
};
