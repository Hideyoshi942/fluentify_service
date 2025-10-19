package com.hideyoshi.course.dto.request;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserQuestionAttemptUpdateRequest {
    String userAnswerText;

    Boolean correct;

    Integer scoreEarned;

    String feedbackText;
}
