package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LessonResponse {
    
    private String id;
    
    private String title;
    
    private String content;
    
    private String imageUrl;
    
    private String audioUrl;
    
    private String videoUrl;
    
    private String orderIndex;
    
    private String courseId;

    private String courseSectionId;
    
} 