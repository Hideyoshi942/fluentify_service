class OAuthConfig {
  static const clientId =
      "888191768830-7b1kv9socjcape84oimromm84r8665rl.apps.googleusercontent.com";
  static const redirectUri = "http://localhost:65365/authenticate";
  static const authUri = "https://accounts.google.com/o/oauth2/auth";
}

class AppConfig {
  static const identityApiGateway =
      "http://172.20.10.14:8888/api/v1/identity";
  static const notificationApiGateway =
      "http://172.20.10.14:8888/api/v2/notification";
  static const courseApiGateway = "http://172.20.10.14:8888/api/v3/course";
  static const aiAssistantApiGateway =
      "http://172.20.10.14:8888/api/v4/ai-assistant";
  static const speechVoiceApiGateway =
      "http://172.20.10.14:8888/api/v5/speech-voice";
}

class ApiConfig {
  // =========================
  // Pre API / Users & Profile
  // =========================
  static const String users = '/users';
  static const String userLoginStatus = '/profile/account-status';

  // ==============
  // Admin / Auth
  // ==============
  static const String getAllAccount = '/auth';
  static const String getCountAccount = '/auth/all';
  static const String updateUserAccount = '/auth';
  static const String setPassword = '/auth/set-password';

  // ============
  // Identity
  // ============
  static const String register = '/users/registration';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyForgotPasswordCode =
      '/auth/verify-forgot-password-code';
  static const String resetPassword = '/auth/reset-password';
  static const String refreshToken = '/auth/refresh';
  static const String isValidToken = '/auth/introspect';
  static const String createPasswordUserGoogle = '/users/create-password';
  static const String isValidPassword = '/users/is-valid-password';
  static const String changePassword = '/users/change-password';

  // ============
  // Profile
  // ============
  static const String getMyProfile = '/profile/my-profile';
  static const String updateMyProfile = '/profile/update';
  static const String updateMyProfileAvatar = '/profile/update/avatar';

  // ============
  // Users/Admin helpers
  // ============
  static const String getUserById = '/users';
  static const String getProfileByAccountId = '/profile';
  static const String updateUserAvatarProfile = '/profile/update/avatar';

  // Notification API
  // System
  static const String getAllNotificationSystem = "/notification/system";
  static const String createNotificationForAllUser = "/notification/create/all";
  static const String createNotificationForUser = "/notification/create";

  // User
  static const String getAllNotificationUser = "/notification/user";
  static const String getNotificationUnread = "/notification/unread";
  static const String getCountNotificationUnread = "/notification/unread-count";
  static const String markReadNotification = "/notification/read";

  // ============
  // Course
  // ============
  static const String getAllCourses = '/courses';
  static const String getAllCoursesPublic = '/courses/isPublished';
  static const String getAllCategoriesAndCoursesOfCategory =
      '/courses/categories';
  static const String getAdminCategories = '/courses/admin/categories';
  static const String getCourseById = '/courses';
  static const String createCourse = '/courses/create';
  static const String createCourseAdmin = '/admin/courses';
  static const String updateCourse = '/courses/update';
  static const String deleteCourse = '/courses/delete';
  static const String publishCourse = '/courses/publish';

  // ===============
  // Course Section
  // ===============
  static const String getAllCourseSections = '/course-sections';
  static const String getCourseSectionsByCourseId = '/course-sections/course';
  static const String createCourseSection = '/course-sections/create';
  static const String updateCourseSection = '/course-sections/update';
  static const String deleteCourseSection = '/course-sections/delete';

  // =======
  // Lesson
  // =======
  static const String getAllCourseLessons = '/lessons';
  static const String getLessonsBySectionId = '/lessons/section';
  static const String getLessonById = '/lessons';
  static const String createLesson = '/lessons/create';
  static const String updateLesson = '/lessons/update';
  static const String deleteLesson = '/lessons/delete';

  // ==========
  // Exercise
  // ==========
  static const String getAllExercises = '/exercises';
  static const String getExercisesByLessonId = '/exercises/lesson';
  static const String getExerciseQuestions = '/exercise-questions/exercise';
  static const String createExercise = '/exercises/create';
  static const String deleteExercise = '/exercises/delete';
  static const String updateExercise = '/exercises/update';

  // =================
  // Exercise Question
  // =================
  static const String getAllExerciseQuestions = '/exercise-questions';
  static const String createExerciseQuestion = '/exercise-questions/create';
  static const String deleteExerciseQuestion = '/exercise-questions/delete';
  static const String updateExerciseQuestion = '/exercise-questions/update';
  static const String createImportExerciseQuestion =
      '/exercise-questions/create/import';

  // ================
  // Exercise Answer
  // ================
  static const String createExerciseAnswer = '/exercise-answers/create';
  static const String deleteExerciseAnswer = '/exercise-answers/delete';
  static const String updateExerciseAnswer = '/exercise-answers/update';
  static const String createImportExerciseAnswer =
      '/exercise-answers/create/import';
  static const String getExerciseAnswers = '/exercise-answers';

  // ===============
  // Enrollment
  // ===============
  static const String enrollCourse = '/enrollments/create';
  static const String validateEnrollCourse = '/enrollments/validate';
  static const String myEnrollCourse = '/enrollments/my-enrollment';

  // ======================
  // User Exercise Attempt
  // ======================
  static const String userExerciseAttemptCreate =
      '/user-exercise-attempts/create';
  static const String userExerciseAttemptUpdate =
      '/user-exercise-attempts/update';
  static const String userExerciseAttemptDelete =
      '/user-exercise-attempts/delete';

  // =====================
  // User Exercise Result
  // =====================
  static const String userExerciseGetMyExerciseResult =
      '/user-exercise-results/my-exercise-result';
  static const String userExerciseResultCreate =
      '/user-exercise-results/create';
  static const String userExerciseResultUpdate =
      '/user-exercise-results/update';
  static const String userExerciseResultDelete =
      '/user-exercise-results/delete';

  // ======================
  // User Question Attempt
  // ======================
  static const String userQuestionAttemptCreate =
      '/user-question-attempts/create';
  static const String userQuestionAttemptUpdate =
      '/user-question-attempts/update';
  static const String userQuestionAttemptDelete =
      '/user-question-attempts/delete';

  // ===============
  // Lesson Progress
  // ===============
  static const String createLessonProgress = '/user-lesson-progress/create';
  static const String completeLessonProgress = '/user-lesson-progress/complete';
  static const String statusLessonProgress = '/user-lesson-progress/status';

  // ==================
  // AI Chat Assistant
  // ==================
  static const String aiAssistant = '/ai-assistant';
  static const String aiAssistantChat = '/ai-assistant/chat';
  static const String aiAssistantChatWithImage =
      '/ai-assistant/chat-with-image';

  // =========
  // Writing
  // =========
  static const String getAllWritingTasks = '/writing';
  static const String getAllWritingTasksAdmin = '/writing/admin';
  static const String getWritingTaskById = '/writing';
  static const String createWritingTask = '/writing/create';
  static const String deleteWritingTask = '/writing/delete';
  static const String updateWritingTask = '/writing/update';

  // Writing History
  static const String getWritingHistory = "/writing/turn";
  static const String getWritingHistoryById = "/writing/turn";

  // ===========
  // Writing AI
  // ===========
  static const String askAi = '/ai/chat';
  static const String submitWriting = '/ai/chat-with-image';

  // ==========
  // Speaking
  // ==========
  static const String speakingChat = '/speaking/chat-ai';
  static const String speakingWithAi = '/speaking/speaking-ai';
  static const String speakingPronounceAi = '/speaking/pronounce-ai';
  static const String speakingGetAllAdmin = '/speaking/admin';
  static const String speakingGetAllUser = '/speaking/user';
  static const String speakingGetById = '/speaking/user';
  static const String speakingCreate = '/speaking/create';
  static const String speakingUpdate = '/speaking/update';
  static const String speakingDelete = '/speaking/delete';

  // Speaking History
  static const String speakingHistory = "/speaking/history";
  static const String speakingHistoryGetById = "/speaking/history";

  // ===============
  // Pronounce Task
  // ===============
  static const String pronounceTaskGetAllAdmin = '/pronounce/admin';
  static const String pronounceTaskGetAll = '/pronounce';
  static const String pronounceTaskGetById = '/pronounce';
  static const String pronounceTaskCreate = '/pronounce/create';
  static const String pronounceTaskUpdate = '/pronounce/update';
  static const String pronounceTaskDelete = '/pronounce/delete';

  // Pronounce History
  static const String pronounceHistory = "/pronounce/history";
  static const String pronounceHistoryGetById = "/pronounce/source";

  // ==========
  // Placement
  // ==========
  static const String placementGetPageAll = '/placement/all';
  static const String placementGetListForUser = '/placement/user';
  static const String placementGetTypeTest = '/placement/type-test';
  static const String placementGetFirstTest = '/placement/first-test';
  static const String placementGetById = '/placement';
  static const String placementCreate = '/placement/create';
  static const String placementUpdate = '/placement/update';
  static const String placementDelete = '/placement/delete';

  // =================
  // Placement Question
  // =================
  static const String placementQuestionGetList = '/placement-question';
  static const String placementQuestionGetPageAdmin =
      '/placement-question/admin';
  static const String placementQuestionGetById = '/placement-question';
  static const String placementQuestionCreate = '/placement-question/create';
  static const String placementQuestionUpdate = '/placement-question/update';
  static const String placementQuestionDelete = '/placement-question/delete';
  static const String placementQuestionDeleteAll =
      '/placement-question/delete-all';
  static const String placementQuestionCreateImport =
      '/placement-question/create/import';

  // ===============
  // Placement Answer
  // ===============
  static const String placementAnswerGetByQuestionId =
      '/placement-answer/question';
  static const String placementAnswerCreate = '/placement-answer/create';
  static const String placementAnswerUpdate = '/placement-answer/update';
  static const String placementAnswerDelete = '/placement-answer/delete';
  static const String placementAnswerDeleteAll = '/placement-answer/delete-all';
  static const String placementAnswerCreateImport =
      '/placement-answer/create/import';

  // =============
  // Placement Attempt
  // =============
  static const String placementAttemptGetMy =
      '/placement-attempt/my-placement-attempt';
  static const String placementAttemptCreate = '/placement-attempt/create';
  static const String placementAttemptUpdate = '/placement-attempt/update';

  // ============
  // Placement Detail
  // ============
  static const String placementDetailGetMy =
      '/placement-detail/my-placement-detail';
  static const String placementDetailCreate = '/placement-detail/create';
}
