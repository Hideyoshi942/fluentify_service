package com.hideyoshi.course.dto.response;

import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class UserExerciseResultResponse {

    String id;

    String userId;

    String exerciseId;

    String lastAttemptId;

    String score;

    LocalDateTime submittedAt;

    String feedBackText;

} 