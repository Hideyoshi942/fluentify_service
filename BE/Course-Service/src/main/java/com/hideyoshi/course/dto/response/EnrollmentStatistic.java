package com.hideyoshi.course.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EnrollmentStatistic {
    
    private long totalEnrollments;
    private long completedEnrollments;
    private long activeEnrollments;
    private double completionRate;
}


