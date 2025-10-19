package com.hideyoshi.aiassistantservice.dto.response;

import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class WritingTurnResponse {
    String id;

    String conversationId;

    String context;

    String message;

    String imageUrl;

    String score;         // tuỳ format (có thể rỗng nếu đã có level)

    String level;         // tuỳ format (có thể rỗng nếu đã có score)

    String feedback;      // strengths & weaknesses

    String corrections;   // liệt kê lỗi & giải thích ngắn

    String rewritten;     // bản viết lại tự nhiên hơn

    String userId;

    String writingId;

    LocalDateTime createdAt;
}
