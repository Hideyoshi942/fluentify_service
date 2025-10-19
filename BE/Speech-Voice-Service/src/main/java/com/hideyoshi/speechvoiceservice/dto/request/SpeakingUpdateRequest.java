package com.hideyoshi.speechvoiceservice.dto.request;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class SpeakingUpdateRequest {
    String theme;

    String context;

    String targetLanguage;

    String level;

    List<String> roles;
}
