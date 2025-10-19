package com.hideyoshi.course.dto.response;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ExerciseResponse {

    String id;

    String lessonId;

    String title;

    String description;

    ExerciseDifficulty difficulty;

    Integer maxScore;

    /**
     * Thời lượng gợi ý (giây), null nếu không giới hạn
     */
    Integer timeLimitSec;

    /**
     * Thứ tự bài tập trong lesson (nếu cần)
     */
    Integer orderIndex;

    List<ExerciseQuestionResponse> questions;

    LocalDateTime createdAt;

    LocalDateTime updatedAt;
} 