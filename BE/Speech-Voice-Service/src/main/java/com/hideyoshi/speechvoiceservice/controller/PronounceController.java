package com.hideyoshi.speechvoiceservice.controller;

import com.hideyoshi.speechvoiceservice.dto.request.PronounceCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.PronounceUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.ApiResponse;
import com.hideyoshi.speechvoiceservice.dto.response.PronounceResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.service.PronounceService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/pronounce")
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class PronounceController {
    PronounceService pronounceService;

    @GetMapping("/admin")
    public ApiResponse<Page<PronounceResponse>> getAllPronounceAdmin(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<PronounceResponse>>builder().result(pronounceService.getAllPronounceAdmin(keyword, page, size, sort, direction)).build();
    }

    @GetMapping
    public ApiResponse<List<PronounceResponse>> getAllPronounceForUser() {
        return ApiResponse.<List<PronounceResponse>>builder().result(pronounceService.getAllPronounceForUser()).build();
    }

    @GetMapping("/{id}")
    public ApiResponse<PronounceResponse> getPronounceById(@PathVariable String id) {
        return ApiResponse.<PronounceResponse>builder().result(pronounceService.getPronounceById(id)).build();
    }

    @PostMapping("/create")
    public ApiResponse<PronounceResponse> createPronounce(@ModelAttribute PronounceCreationRequest pronounceCreationRequest) throws IOException {
        return ApiResponse.<PronounceResponse>builder().result(pronounceService.createPronounce(pronounceCreationRequest)).build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<PronounceResponse> updatePronounce(@PathVariable String id, @ModelAttribute PronounceUpdateRequest pronounceUpdateRequest) throws IOException {
        return ApiResponse.<PronounceResponse>builder().result(pronounceService.updatePronounce(id, pronounceUpdateRequest)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Boolean> deletePronounce(@PathVariable String id) {
        return ApiResponse.<Boolean>builder().result(pronounceService.deletePronounce(id)).build();
    }

    @GetMapping("/history")
    public ApiResponse<List<SpeakingHistoryResponse>> getHistoryPronounceForUser(@RequestParam String speakingId) {
        return ApiResponse.<List<SpeakingHistoryResponse>>builder().result(pronounceService.getHistoryPronounceForUser(speakingId)).build();
    }

    @GetMapping("/source/{id}")
    public ApiResponse<SpeakingHistoryResponse> getSourcePronounceForUser(@PathVariable String id) {
        return ApiResponse.<SpeakingHistoryResponse>builder().result(pronounceService.getSourcePronounceForUser(id)).build();
    }
}
