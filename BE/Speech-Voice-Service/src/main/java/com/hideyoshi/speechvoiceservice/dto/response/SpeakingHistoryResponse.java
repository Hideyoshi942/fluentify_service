package com.hideyoshi.speechvoiceservice.dto.response;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class SpeakingHistoryResponse {
    String id;

    String conversationId;

    String userText;        // transcript từ STT

    String assistantText;   // trả lời của AI (đã dạy)

    String audioUserUrl;

    String audioAiUrl;

    String typeSpeaking;

    String speakingId;

    String userId;

    Instant createdAt;
}
