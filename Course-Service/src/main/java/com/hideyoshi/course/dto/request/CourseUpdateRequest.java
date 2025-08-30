package com.hideyoshi.course.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CourseUpdateRequest {
    String title;

    String description;

    String language;

    String level;

    boolean isPublished;
}
