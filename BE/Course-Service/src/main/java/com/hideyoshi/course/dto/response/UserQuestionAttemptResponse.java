package com.hideyoshi.course.dto.response;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserQuestionAttemptResponse {
    String id;

    String attemptId;

    String questionId;

    String userAnswerText;

    Boolean correct;

    Integer scoreEarned;

    String feedbackText;

    LocalDateTime respondedAt;
}
