package com.hideyoshi.aiassistantservice.dto.request.AI;

import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ChatWithImageRequest {
    String question;
    String message;
    MultipartFile image;
    String conversationId;
    String writingId;
}
