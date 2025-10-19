package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.UserExerciseResultCreationRequest;
import com.hideyoshi.course.dto.request.UserExerciseResultUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.UserExerciseResultResponse;
import com.hideyoshi.course.service.UserExerciseResultService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("user-exercise-results")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class UserExerciseResultsController {

    UserExerciseResultService userExerciseResultService;

    @GetMapping("/my-exercise-result")
    public ApiResponse<List<UserExerciseResultResponse>> getUserExerciseResults() {
        return ApiResponse.<List<UserExerciseResultResponse>>builder()
                .result(userExerciseResultService.getUserExerciseResults())
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<UserExerciseResultResponse> createUserExerciseResult(@RequestBody UserExerciseResultCreationRequest result) {
        return ApiResponse.<UserExerciseResultResponse>builder()
                .result(userExerciseResultService.createUserExerciseResult(result))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<UserExerciseResultResponse> updateUserExerciseResult(@PathVariable String id, @RequestBody UserExerciseResultUpdateRequest resultDetails) {
        return ApiResponse.<UserExerciseResultResponse>builder()
                .result(userExerciseResultService.updateUserExerciseResult(id, resultDetails))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteUserExerciseResult(@PathVariable String id) {
        userExerciseResultService.deleteUserExerciseResult(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

}





