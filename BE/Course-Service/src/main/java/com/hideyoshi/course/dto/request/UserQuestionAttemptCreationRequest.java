package com.hideyoshi.course.dto.request;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserQuestionAttemptCreationRequest {
    String attemptId;

    String questionId;

    String userAnswerText;

    Boolean correct;

    Integer scoreEarned;

    String feedbackText;

    LocalDateTime respondedAt = LocalDateTime.now();
}
