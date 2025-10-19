package com.hideyoshi.aiassistantservice.dto.request;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class WritingCreateRequest {
    String theme;

    String description;

    String targetLanguage;

    MultipartFile image;

    String title;

    LocalDateTime createdAt = LocalDateTime.now();
}
