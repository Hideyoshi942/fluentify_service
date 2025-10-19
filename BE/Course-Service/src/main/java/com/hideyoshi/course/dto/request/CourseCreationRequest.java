package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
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
public class CourseCreationRequest {

    @NotBlank(message = "Title is required")
    String title;

    String imageUrl;

    String theme;

    String description;

    @NotBlank(message = "Language is required")
    String language;

    @NotBlank(message = "Level is required")
    String level;

    boolean published = true;

    LocalDateTime createdAt = LocalDateTime.now();

} 