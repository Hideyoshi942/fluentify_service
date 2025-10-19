package com.hideyoshi.speechvoiceservice.dto.request.speaking;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;
import org.springframework.web.multipart.MultipartFile;

@Data
public class SpeakingTurnRequest {
    @NotBlank
    private String conversationId;
    private String context;
    private MultipartFile userVoice;
    private String expectedLanguage;
    private String role;
    private String speakingId;
}