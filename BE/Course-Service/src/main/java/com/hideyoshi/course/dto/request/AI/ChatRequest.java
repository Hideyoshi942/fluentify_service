package com.hideyoshi.course.dto.request.AI;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ChatRequest {
    String context;
    String message;
    String conversationId;
}
