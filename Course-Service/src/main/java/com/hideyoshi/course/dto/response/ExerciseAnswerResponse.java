package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExerciseAnswerResponse {
    
    private String id;
    
    private String answerText;
    
    private Boolean isCorrect;
    
    private String questionId;
    
} 