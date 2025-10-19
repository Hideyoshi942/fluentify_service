package com.hideyoshi.course.dto.response.placement;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.constant.LevelTag;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementAttemptResponse {
    String id;

    String userId;

    AttemptStatus status;

    // Kết quả cuối cùng
    Integer score;

    LevelTag estimatedLevel;

    Integer totalQuestions;

    Integer answered;

    Integer correct;

    Instant startedAt;

    Instant finishedAt;

    Integer grammarScore;

    Integer vocabScore;

    Integer readingScore;

    Integer listeningScore;
}
