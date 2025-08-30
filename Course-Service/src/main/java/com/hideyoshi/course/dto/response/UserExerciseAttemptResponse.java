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
public class UserExerciseAttemptResponse {
    
    private String id;
    private String userId;
    private String exerciseId;
    private String exerciseTitle;
    private Integer score;
    private Integer maxScore;
    private Double percentage;
    private String answers;
    private LocalDateTime submittedAt;
    private LocalDateTime gradedAt;
}

