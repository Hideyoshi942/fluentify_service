package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExerciseRequest {
    
    @NotBlank(message = "Title is required")
    private String title;
    
    @NotBlank(message = "Type is required")
    private String type;
    
    private String description;
    
    @NotBlank(message = "Order index is required")
    private String orderIndex;

    int maxScore;

    Integer timeLimitSec;

    String lessonId;

    LocalDateTime createdAt = LocalDateTime.now();
}