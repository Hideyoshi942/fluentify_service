package com.hideyoshi.course.dto.response;

import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class CourseProgressResponse {
    
    private String userId;
    private String courseId;
    private String courseTitle;
    private Integer totalLessons;
    private Integer completedLessons;
    private Integer totalExercises;
    private Integer completedExercises;
    private Double overallProgress;
    private LocalDateTime enrolledAt;
    private LocalDateTime lastAccessedAt;
    private List<LessonProgressSummary> lessonProgress;
    
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class LessonProgressSummary {
        private String lessonId;
        private String lessonTitle;
        private boolean isCompleted;
        private Integer progressPercentage;
    }
}

