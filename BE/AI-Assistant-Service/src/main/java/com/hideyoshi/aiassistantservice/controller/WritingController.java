package com.hideyoshi.aiassistantservice.controller;

import com.hideyoshi.aiassistantservice.dto.request.WritingCreateRequest;
import com.hideyoshi.aiassistantservice.dto.request.WritingUpdateRequest;
import com.hideyoshi.aiassistantservice.dto.response.ApiResponse;
import com.hideyoshi.aiassistantservice.dto.response.WritingResponse;
import com.hideyoshi.aiassistantservice.dto.response.WritingTurnResponse;
import com.hideyoshi.aiassistantservice.service.WritingService;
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
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/writing")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class WritingController {
    WritingService writingService;

    @GetMapping
    public ApiResponse<List<WritingResponse>> getAllWriting() {
        return ApiResponse.<List<WritingResponse>>builder().result(writingService.getAllWriting()).build();
    }

    @GetMapping("/admin")
    public ApiResponse<Page<WritingResponse>> getAllWritingAdmin(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<WritingResponse>>builder().result(writingService.getAllWritingAdmin(keyword, page, size, sort, direction)).build();
    }

    @GetMapping("/{id}")
    public ApiResponse<WritingResponse> getWritingById(@PathVariable String id) {
        return ApiResponse.<WritingResponse>builder().result(writingService.getWritingById(id)).build();
    }

    @PostMapping("/create")
    public ApiResponse<WritingResponse> createWriting(@ModelAttribute WritingCreateRequest request) throws IOException {
        return ApiResponse.<WritingResponse>builder().result(writingService.createWriting(request)).build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<WritingResponse> updateWriting(@PathVariable String id, @ModelAttribute WritingUpdateRequest request) throws IOException {
        return ApiResponse.<WritingResponse>builder().result(writingService.updateWriting(id, request)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteWriting(@PathVariable String id) {
        return ApiResponse.<Void>builder().result(writingService.deleteWriting(id)).build();
    }

    // Get writing turn

    @GetMapping("/turn")
    public ApiResponse<List<WritingTurnResponse>> getAllWritingTurn(@RequestParam String writingId) {
        return ApiResponse.<List<WritingTurnResponse>>builder().result(writingService.getAllWritingTurn(writingId)).build();
    }

    @GetMapping("/turn/{id}")
    public ApiResponse<WritingTurnResponse> getWritingTurn(@PathVariable String id) {
        return ApiResponse.<WritingTurnResponse>builder().result(writingService.getWritingTurn(id)).build();
    }
}
