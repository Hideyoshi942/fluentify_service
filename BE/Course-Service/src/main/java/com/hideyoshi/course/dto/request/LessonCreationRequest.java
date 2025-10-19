package com.hideyoshi.course.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class LessonCreationRequest {

    @NotBlank(message = "Title is required")
    String title;

    String content;

    MultipartFile media;

    String mediaType;

    @NotBlank(message = "Order index is required")
    String orderIndex;

    Integer durationSec;

    String courseSectionId;

    LocalDateTime createdAt = LocalDateTime.now();
} 