package com.hideyoshi.aiassistantservice.controller;

import com.hideyoshi.aiassistantservice.dto.response.AI.WritingEvalResponse;
import com.hideyoshi.aiassistantservice.service.AIAssistantService;
import com.hideyoshi.aiassistantservice.dto.request.AI.ChatRequest;
import com.hideyoshi.aiassistantservice.dto.request.AI.ChatWithImageRequest;
import com.hideyoshi.aiassistantservice.dto.response.AI.ChatResponse;
import com.hideyoshi.aiassistantservice.dto.response.ApiResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AIAssistantController {

    AIAssistantService aiAssistantService;

    @PostMapping( "/chat")
    public ApiResponse<ChatResponse> chat(@ModelAttribute ChatWithImageRequest request) {
        return ApiResponse.<ChatResponse>builder().result(aiAssistantService.askAi(request)).build();
    }

    @PostMapping("/chat-with-image")
    public ApiResponse<WritingEvalResponse> chatWithImage(@ModelAttribute ChatWithImageRequest request) throws IOException {
        return ApiResponse.<WritingEvalResponse>builder().result(aiAssistantService.evaluateWriting(request)).build();
    }
}
