package com.hideyoshi.course.dto.request;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExerciseUpdateRequest {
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

    LocalDateTime updatedAt = LocalDateTime.now();
}
