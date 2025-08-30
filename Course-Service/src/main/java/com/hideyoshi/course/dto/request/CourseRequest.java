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
public class CourseRequest {
    
    @NotBlank(message = "Title is required")
    private String title;

    private String imageUrl;

    private String theme;
    
    private String description;
    
    @NotBlank(message = "Language is required")
    private String language;
    
    @NotBlank(message = "Level is required")
    private String level;
    
} 