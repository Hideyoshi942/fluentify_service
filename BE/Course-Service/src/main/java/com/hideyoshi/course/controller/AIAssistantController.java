package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.AI.ChatRequest;
import com.hideyoshi.course.dto.request.AI.ChatWithImageRequest;
import com.hideyoshi.course.dto.response.AI.ChatResponse;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.service.AIAssistantService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/ai-assistant")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AIAssistantController {

    AIAssistantService aiAssistantService;

    @PostMapping( "/chat")
    public ApiResponse<ChatResponse> chat(@RequestBody ChatRequest request) {
        return ApiResponse.<ChatResponse>builder().result(aiAssistantService.chat(request)).build();
    }

    @PostMapping("/chat-with-image")
    public ApiResponse<ChatResponse> chatWithImage(@ModelAttribute ChatWithImageRequest request) {
        return ApiResponse.<ChatResponse>builder().result(aiAssistantService.chatWithImage(request)).build();
    }
}
