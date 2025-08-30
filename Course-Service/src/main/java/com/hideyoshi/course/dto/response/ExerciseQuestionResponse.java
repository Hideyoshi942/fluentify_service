package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExerciseQuestionResponse {
    
    private String id;
    
    private String questionText;
    
    private String questionType;
    
    private String mediaUrl;
    
    private String correctAnswer;
    
    private String orderIndex;
    
    private String exerciseId;
    
} 