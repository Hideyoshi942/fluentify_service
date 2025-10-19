package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.UserExerciseAttemptCreationRequest;
import com.hideyoshi.course.dto.request.UserExerciseAttemptUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.UserExerciseAttemptResponse;
import com.hideyoshi.course.service.UserExerciseAttemptService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("user-exercise-attempts")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class UserExerciseAttemptController {

    UserExerciseAttemptService userExerciseAttemptService;

    @PostMapping("/create")
    public ApiResponse<UserExerciseAttemptResponse> createUserExerciseAttempt(@RequestBody UserExerciseAttemptCreationRequest attempt) {
        return ApiResponse.<UserExerciseAttemptResponse>builder()
                .result(userExerciseAttemptService.createUserExerciseAttempt(attempt))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<UserExerciseAttemptResponse> updateUserExerciseAttempt(@PathVariable String id, @RequestBody UserExerciseAttemptUpdateRequest attemptDetails) {
        return ApiResponse.<UserExerciseAttemptResponse>builder()
                .result(userExerciseAttemptService.updateUserExerciseAttempt(id, attemptDetails))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteUserExerciseAttempt(@PathVariable String id) {
        userExerciseAttemptService.deleteUserExerciseAttempt(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }
}
