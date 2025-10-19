package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.ExerciseAnswerCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.ExerciseAnswerResponse;
import com.hideyoshi.course.service.ExerciseAnswerService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("exercise-answers")
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
@RequiredArgsConstructor
public class ExerciseAnswerController {

    ExerciseAnswerService exerciseAnswerService;

    @GetMapping("/{exerciseQuestionId}")
    public ApiResponse<List<ExerciseAnswerResponse>> getExerciseAnswersByExerciseQuestionId(@PathVariable String exerciseQuestionId) {
        return ApiResponse.<List<ExerciseAnswerResponse>>builder().result(exerciseAnswerService.getExerciseAnswersByExerciseQuestionId(exerciseQuestionId)).build();
    }

    @PostMapping("/create")
    public ApiResponse<ExerciseAnswerResponse> createExerciseAnswer(@RequestBody ExerciseAnswerCreationRequest exerciseAnswerCreationRequest) {
        return ApiResponse.<ExerciseAnswerResponse>builder().result(exerciseAnswerService.createExerciseAnswer(exerciseAnswerCreationRequest)).build();
    }

    @PutMapping("/update/{exerciseAnswerId}")
    public ApiResponse<ExerciseAnswerResponse> updateExerciseAnswer(@PathVariable String exerciseAnswerId, @RequestBody ExerciseAnswerUpdateRequest exerciseAnswerUpdateRequest) {
        return ApiResponse.<ExerciseAnswerResponse>builder().result(exerciseAnswerService.updateExerciseAnswer(exerciseAnswerId, exerciseAnswerUpdateRequest)).build();
    }

    @DeleteMapping("/delete/{exerciseAnswerId}")
    public ApiResponse<ExerciseAnswerResponse> deleteExerciseAnswer(@PathVariable String exerciseAnswerId) {
        return ApiResponse.<ExerciseAnswerResponse>builder().result(exerciseAnswerService.deleteExerciseAnswer(exerciseAnswerId)).build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importExerciseAnswers(@RequestParam("exerciseQuestionId") String exerciseQuestionId, @RequestParam("file")MultipartFile file) {
        return ApiResponse.<Integer>builder().result(exerciseAnswerService.importExerciseAnswers(exerciseQuestionId, file)).build();
    }


}
