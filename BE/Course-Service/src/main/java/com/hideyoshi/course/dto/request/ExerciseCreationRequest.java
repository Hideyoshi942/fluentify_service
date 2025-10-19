package com.hideyoshi.course.dto.request;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ExerciseCreationRequest {

    @NotBlank(message = "Lesson ID is required")
    String lessonId;

    @NotBlank(message = "Title is required")
    String title;

    String description;

    @NotNull
    ExerciseDifficulty difficulty;

    @NotNull
    @Min(1)
    Integer maxScore;

    /**
     * Thời lượng gợi ý (giây), null nếu không giới hạn
     */
    Integer timeLimitSec;

    /**
     * Thứ tự bài tập trong lesson (nếu cần)
     */
    Integer orderIndex;
}