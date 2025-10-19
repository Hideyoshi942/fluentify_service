package com.hideyoshi.speechvoiceservice.dto.request;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ChatRequest {
    private String conversationId;
    private String context;
    private String message;
    private String expectedLanguage;
}
