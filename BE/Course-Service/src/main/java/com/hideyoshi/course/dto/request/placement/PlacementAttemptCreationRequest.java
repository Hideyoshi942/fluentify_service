package com.hideyoshi.course.dto.request.placement;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.constant.LevelTag;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementAttemptCreationRequest {
    String userId;

    AttemptStatus status;

    // Kết quả cuối cùng
    Integer score;

    LevelTag estimatedLevel;

    Integer totalQuestions;

    Integer answered;

    Integer correct;

    Instant startedAt;

    Integer grammarScore;

    Integer vocabScore;

    Integer readingScore;

    Integer listeningScore;
}
