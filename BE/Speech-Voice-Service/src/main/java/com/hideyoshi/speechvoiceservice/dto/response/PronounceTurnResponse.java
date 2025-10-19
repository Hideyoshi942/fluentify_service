package com.hideyoshi.speechvoiceservice.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Builder
public class PronounceTurnResponse {
    private String turnId;
    private String userText;
    private String assistantText;
    private String audioAiUrl;
    private String audioUserUrl;
}
