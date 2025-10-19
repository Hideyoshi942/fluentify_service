package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.ExerciseQuestionCreateRequest;
import com.hideyoshi.course.dto.request.ExerciseQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.ExerciseQuestionResponse;
import com.hideyoshi.course.service.ExerciseQuestionService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("exercise-questions")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class ExerciseQuestionController {

    ExerciseQuestionService exerciseQuestionService;

    @GetMapping("/{id}")
    public ApiResponse<ExerciseQuestionResponse> getExerciseQuestionById(@PathVariable String id) {
        return ApiResponse.<ExerciseQuestionResponse>builder()
                .result(exerciseQuestionService.getExerciseQuestionById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<ExerciseQuestionResponse> createExerciseQuestion(@ModelAttribute ExerciseQuestionCreateRequest request) throws IOException {
        return ApiResponse.<ExerciseQuestionResponse>builder()
                .result(exerciseQuestionService.createExerciseQuestion(request))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<ExerciseQuestionResponse> updateExerciseQuestion(@PathVariable String id, @ModelAttribute ExerciseQuestionUpdateRequest questionRequest) throws IOException {
        return ApiResponse.<ExerciseQuestionResponse>builder()
                .result(exerciseQuestionService.updateExerciseQuestion(id, questionRequest))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteExerciseQuestion(@PathVariable String id) {
        exerciseQuestionService.deleteExerciseQuestion(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/exercise/{exerciseId}")
    public ApiResponse<List<ExerciseQuestionResponse>> getExerciseQuestionsByExerciseId(@PathVariable String exerciseId) {
        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
                .result(exerciseQuestionService.getExerciseQuestionsByExerciseId(exerciseId))
                .build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importExerciseQuestions(@RequestParam String exerciseId, @RequestParam MultipartFile file) {
        return ApiResponse.<Integer>builder()
                .result(exerciseQuestionService.importExerciseQuestions(exerciseId, file))
                .build();
    }
}










