package com.hideyoshi.speechvoiceservice.controller;

import com.hideyoshi.speechvoiceservice.dto.request.ChatRequest;
import com.hideyoshi.speechvoiceservice.dto.request.PronounceTurnRequest;
import com.hideyoshi.speechvoiceservice.dto.request.speaking.SpeakingTurnRequest;
import com.hideyoshi.speechvoiceservice.dto.response.ApiResponse;
import com.hideyoshi.speechvoiceservice.dto.response.ChatResponse;
import com.hideyoshi.speechvoiceservice.dto.response.PronounceTurnResponse;
import com.hideyoshi.speechvoiceservice.dto.response.speaking.SpeakingTurnResponse;
import com.hideyoshi.speechvoiceservice.service.AISpeakingService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

@RestController
@RequestMapping("/speaking")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class AISpeakingController {
    AISpeakingService speakingService;

    @PostMapping("/chat-ai")
    public ApiResponse<ChatResponse> aiChat(@RequestBody ChatRequest request) {
        return ApiResponse.<ChatResponse>builder().result(speakingService.chatWithAI(request)).build();
    }

    @PostMapping("/speaking-ai")
    public ApiResponse<SpeakingTurnResponse> aiSpeaking(@ModelAttribute SpeakingTurnRequest request) throws IOException {
        return ApiResponse.<SpeakingTurnResponse>builder().result(speakingService.transcription(request)).build();
    }

    @PostMapping("/pronounce-ai")
    public ApiResponse<PronounceTurnResponse> aiPronounce(@ModelAttribute PronounceTurnRequest request) throws IOException {
        return ApiResponse.<PronounceTurnResponse>builder().result(speakingService.createPronounce(request)).build();
    }

}
