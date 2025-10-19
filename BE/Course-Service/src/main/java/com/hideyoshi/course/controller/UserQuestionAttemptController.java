package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.UserQuestionAttemptUpdateRequest;
import com.hideyoshi.course.dto.request.UserQuestionAttemptCreationRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.UserQuestionAttemptResponse;
import com.hideyoshi.course.service.UserQuestionAttemptService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("user-question-attempts")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class UserQuestionAttemptController {

    UserQuestionAttemptService userQuestionAttemptService;

    @PostMapping("/create")
    public ApiResponse<UserQuestionAttemptResponse> createUserQuestionAttempt(@RequestBody UserQuestionAttemptCreationRequest attempt) {
        return ApiResponse.<UserQuestionAttemptResponse>builder()
                .result(userQuestionAttemptService.createUserQuestionAttempt(attempt))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<UserQuestionAttemptResponse> updateUserQuestionAttempt(@PathVariable String id, @RequestBody UserQuestionAttemptUpdateRequest attemptDetails) {
        return ApiResponse.<UserQuestionAttemptResponse>builder()
                .result(userQuestionAttemptService.updateUserQuestionAttempt(id, attemptDetails))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteUserQuestionAttempt(@PathVariable String id) {
        userQuestionAttemptService.deleteUserQuestionAttempt(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }
}





