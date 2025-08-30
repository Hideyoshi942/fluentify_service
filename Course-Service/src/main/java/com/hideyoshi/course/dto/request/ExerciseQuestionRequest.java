package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.web.multipart.MultipartFile;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ExerciseQuestionRequest {
    
    @NotBlank(message = "Question text is required")
    private String questionText;
    
    @NotBlank(message = "Question type is required")
    private String questionType;
    
    private MultipartFile mediaUrl;
    
    @NotBlank(message = "Order index is required")
    private String orderIndex;
    
} 