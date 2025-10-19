package com.hideyoshi.speechvoiceservice.dto.request;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PronounceCreationRequest {
    String text; // Từ vựng

    MultipartFile media;

    String mediaType;

    String language;

    String level;

    String transcription; // Phiên âm

    String mean; // Ý nghĩa
}
