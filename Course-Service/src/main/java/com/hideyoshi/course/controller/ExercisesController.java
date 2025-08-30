package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.ExerciseRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.entity.Exercises;
import com.hideyoshi.course.service.ExercisesService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("exercises")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class ExercisesController {

    ExercisesService exercisesService;

    @GetMapping
    public ApiResponse<Page<ExerciseResponse>> getAllExercises(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int pageNum,
            @RequestParam(defaultValue = "10") int pageSize,
            @RequestParam(defaultValue = "createdAt") String sortField,
            @RequestParam(defaultValue = "DESC") String sortDirection
    ) {
        return ApiResponse.<Page<ExerciseResponse>>builder()
                .result(exercisesService.getAllExercises(keyword, pageNum, pageSize, sortField, sortDirection))
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<ExerciseResponse> getExerciseById(@PathVariable String id) {
        return ApiResponse.<ExerciseResponse>builder()
                .result(exercisesService.getExerciseById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<ExerciseResponse> createExercise(@RequestBody ExerciseRequest exerciseRequest) {
        return ApiResponse.<ExerciseResponse>builder()
                .result(exercisesService.createExercise(exerciseRequest))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<ExerciseResponse> updateExercise(@PathVariable String id,
                                                      @RequestBody ExerciseUpdateRequest exerciseUpdateRequest) {
        return ApiResponse.<ExerciseResponse>builder()
                .result(exercisesService.updateExercise(id, exerciseUpdateRequest))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteExercise(@PathVariable String id) {
        exercisesService.deleteExercise(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/lesson/{lessonId}")
    public ApiResponse<List<ExerciseResponse>> getExercisesByLessonId(@PathVariable String lessonId) {
        return ApiResponse.<List<ExerciseResponse>>builder()
                .result(exercisesService.getExercisesByLessonId(lessonId))
                .build();
    }
}



