package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserProgressStatistics {
    
    private long totalLessons;
    private long completedLessons;
    private long inProgressLessons;
    private long notStartedLessons;
    private double averageProgress;
    private double completionRate;
}



