package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.ExerciseCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.service.ExerciseService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("exercises")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class ExerciseController {

    ExerciseService exerciseService;

    @PostMapping("/create")
    public ApiResponse<ExerciseResponse> createExercise(@RequestBody ExerciseCreationRequest exerciseCreationRequest) {
        return ApiResponse.<ExerciseResponse>builder()
                .result(exerciseService.createExercise(exerciseCreationRequest))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<ExerciseResponse> updateExercise(@PathVariable String id,
                                                      @RequestBody ExerciseUpdateRequest exerciseUpdateRequest) {
        return ApiResponse.<ExerciseResponse>builder()
                .result(exerciseService.updateExercise(id, exerciseUpdateRequest))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteExercise(@PathVariable String id) {
        exerciseService.deleteExercise(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/lesson/{lessonId}")
    public ApiResponse<List<ExerciseResponse>> getExercisesByLessonId(@PathVariable String lessonId) {
        return ApiResponse.<List<ExerciseResponse>>builder()
                .result(exerciseService.getExercisesByLessonId(lessonId))
                .build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importExercise(String lessonId, @RequestParam("file") MultipartFile file) {
        return ApiResponse.<Integer>builder().result(exerciseService.importExercise(lessonId, file)).build();
    }
}










