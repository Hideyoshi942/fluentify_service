package com.hideyoshi.course.dto.response;

import com.hideyoshi.course.constant.AttemptStatus;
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
public class UserExerciseAttemptResponse {

     String id;

     String userId;

     String exerciseId;

     int attemptNo;

     LocalDateTime startedAt;

     LocalDateTime submittedAt;

     Integer rawScore;

     AttemptStatus status;

     Integer durationSec;
}

