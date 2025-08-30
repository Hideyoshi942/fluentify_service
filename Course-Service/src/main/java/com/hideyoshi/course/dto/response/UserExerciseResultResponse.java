package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserExerciseResultResponse {
    
    private String id;
    
    private String userId;
    
    private String exerciseId;
    
    private String score;
    
    private LocalDateTime submittedAt;
    
    private String feedBackText;
    
} 