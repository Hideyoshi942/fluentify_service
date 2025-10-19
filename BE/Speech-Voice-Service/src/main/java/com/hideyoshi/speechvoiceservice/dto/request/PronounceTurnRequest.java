package com.hideyoshi.speechvoiceservice.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
public class PronounceTurnRequest {
    @NotBlank
    private String conversationId;
    private String context;
    private MultipartFile userVoice;
    private String expectedLanguage;
    private String speakingId;
}
