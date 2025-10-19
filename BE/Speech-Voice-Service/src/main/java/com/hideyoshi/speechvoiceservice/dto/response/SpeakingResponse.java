package com.hideyoshi.speechvoiceservice.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@Builder
public class SpeakingResponse {
    String id;

    String theme;

    String context;

    String targetLanguage;

    String level;

    List<String> roles;

    LocalDateTime createdAt;
}
