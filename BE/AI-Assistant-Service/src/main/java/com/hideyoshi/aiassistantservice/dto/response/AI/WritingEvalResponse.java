package com.hideyoshi.aiassistantservice.dto.response.AI;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class WritingEvalResponse {
    private String score;         // tuỳ format (có thể rỗng nếu đã có level)
    private String level;         // tuỳ format (có thể rỗng nếu đã có score)
    private String feedback;      // strengths & weaknesses
    private String corrections;   // liệt kê lỗi & giải thích ngắn
    private String rewritten;     // bản viết lại tự nhiên hơn
}
