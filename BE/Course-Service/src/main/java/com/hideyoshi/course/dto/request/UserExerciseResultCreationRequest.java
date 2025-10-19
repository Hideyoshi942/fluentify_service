package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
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
public class UserExerciseResultCreationRequest {
    @NotBlank(message = "Exercise ID is required")
    String exerciseId;

    @NotBlank(message = "Score is required")
    Double score;

    String feedBackText;

    String lastAttemptId;

    Integer attemptsCount = 1;

    LocalDateTime submittedAt = LocalDateTime.now();


} 