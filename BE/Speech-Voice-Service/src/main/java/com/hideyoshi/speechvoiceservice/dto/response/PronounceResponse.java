package com.hideyoshi.speechvoiceservice.dto.response;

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
public class PronounceResponse {
    String id;

    String text; // Từ vựng

    String mediaUrl;

    String language;

    String level;

    String transcription; // Phiên âm

    String mean; // Ý nghĩa

    LocalDateTime createdAt;

    LocalDateTime updatedAt;
}
