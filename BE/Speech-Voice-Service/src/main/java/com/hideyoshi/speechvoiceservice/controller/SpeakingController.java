package com.hideyoshi.speechvoiceservice.controller;

import com.hideyoshi.speechvoiceservice.dto.request.SpeakingCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.SpeakingUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.ApiResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingResponse;
import com.hideyoshi.speechvoiceservice.service.SpeakingService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/speaking")
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class SpeakingController {
    SpeakingService speakingService;

    @GetMapping("/admin")
    public ApiResponse<Page<SpeakingResponse>> getAllSpeakingForAdmin(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<SpeakingResponse>>builder().result(speakingService.getAllSpeakingForAdmin(keyword, page, size, sort, direction)).build();
    }

    @GetMapping("/user")
    public ApiResponse<List<SpeakingResponse>> getAllSpeakingForUser() {
        return ApiResponse.<List<SpeakingResponse>>builder().result(speakingService.getAllSpeakingForUser()).build();
    }

    @GetMapping("/user/{id}")
    public ApiResponse<SpeakingResponse> getSpeakingByIdForUser(@PathVariable String id) {
        return ApiResponse.<SpeakingResponse>builder().result(speakingService.getSpeakingByIdForUser(id)).build();
    }

    @PostMapping("/create")
    public ApiResponse<SpeakingResponse> createSpeaking(@RequestBody SpeakingCreationRequest speakingCreationRequest) {
        return ApiResponse.<SpeakingResponse>builder().result(speakingService.createSpeaking(speakingCreationRequest)).build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<SpeakingResponse> updateSpeaking(@PathVariable String id, @RequestBody SpeakingUpdateRequest speakingUpdateRequest) {
        return ApiResponse.<SpeakingResponse>builder().result(speakingService.updateSpeaking(id, speakingUpdateRequest)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteSpeaking(@PathVariable String id) {
        return ApiResponse.<Void>builder().result(speakingService.deleteSpeaking(id)).build();
    }

    @GetMapping("/history")
    public ApiResponse<List<SpeakingHistoryResponse>> getHistorySpeakingForUser(@RequestParam String speakingId) {
        return ApiResponse.<List<SpeakingHistoryResponse>>builder().result(speakingService.getHistorySpeakingForUser(speakingId)).build();
    }

    @GetMapping("/history/{id}")
    public ApiResponse<SpeakingHistoryResponse> getSourceSpeakingForUser(@PathVariable String id) {
        return ApiResponse.<SpeakingHistoryResponse>builder().result(speakingService.getSourceSpeakingForUser(id)).build();
    }
}
