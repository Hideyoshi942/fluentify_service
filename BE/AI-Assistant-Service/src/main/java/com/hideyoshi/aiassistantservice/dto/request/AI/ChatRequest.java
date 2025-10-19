package com.hideyoshi.aiassistantservice.dto.request.AI;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ChatRequest {
    String message;
    String conversationId;
}
