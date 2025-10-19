package com.hideyoshi.course.dto.response;

import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class EnrollmentResponse {
    
    private String id;
    private String userId;
    private String userName;
    private String courseId;
    private String courseTitle;
    private String status;
    private LocalDateTime enrolledAt;
    private LocalDateTime completedAt;
}

