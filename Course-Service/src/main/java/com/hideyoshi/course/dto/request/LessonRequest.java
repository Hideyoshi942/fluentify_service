package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LessonRequest {
    
    @NotBlank(message = "Title is required")
    private String title;
    
    private String content;
    
    private MultipartFile imageFile;
    
    private MultipartFile audioFile;
    
    private MultipartFile videoFile;
    
    @NotBlank(message = "Order index is required")
    private String orderIndex;

    private String courseId;

    private String courseSectionId;

    private LocalDateTime createdAt = LocalDateTime.now();
} 