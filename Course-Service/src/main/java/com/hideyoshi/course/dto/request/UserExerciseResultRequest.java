package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserExerciseResultRequest {
    
    @NotBlank(message = "User ID is required")
    private String userId;
    
    @NotBlank(message = "Exercise ID is required")
    private String exerciseId;
    
    @NotBlank(message = "Score is required")
    private Double score;
    
    private String feedBackText;
    
} 