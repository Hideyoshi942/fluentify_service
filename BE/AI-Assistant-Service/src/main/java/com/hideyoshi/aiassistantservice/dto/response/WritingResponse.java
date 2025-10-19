package com.hideyoshi.aiassistantservice.dto.response;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class WritingResponse {
    String id;

    String theme;

    String description;

    String targetLanguage;

    String imageUrl;

    String title;

    LocalDateTime createdAt;
}
