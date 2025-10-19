package com.hideyoshi.speechvoiceservice.dto.response.speaking;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class SpeakingTurnResponse {
    private String turnId;
    private String userText;
    private String assistantText;
    private String audioAiUrl;
    private String audioUserUrl;
}
