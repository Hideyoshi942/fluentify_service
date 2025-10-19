package com.hideyoshi.speechvoiceservice.dto.request;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PronounceUpdateRequest {

    String text; // Từ vựng

    MultipartFile media;

    String mediaType;

    String language;

    String level;

    String transcription; // Phiên âm

    String mean; // Ý nghĩa

    LocalDateTime updatedAt;

    {
        LocalDateTime.now();
    }
}
