//package com.hideyoshi.course.controller;
//
//import com.hideyoshi.course.dto.request.ExerciseQuestionRequest;
//import com.hideyoshi.course.dto.response.ApiResponse;
//import com.hideyoshi.course.dto.response.ExerciseQuestionResponse;
//import com.hideyoshi.course.entity.ExerciseQuestions;
//import com.hideyoshi.course.service.ExerciseQuestionsService;
//import lombok.AccessLevel;
//import lombok.RequiredArgsConstructor;
//import lombok.experimental.FieldDefaults;
//import org.springframework.data.domain.Page;
//import org.springframework.data.domain.PageRequest;
//import org.springframework.data.domain.Pageable;
//import org.springframework.web.bind.annotation.*;
//
//import java.util.List;
//import java.util.stream.Collectors;
//
//@RestController
//@RequestMapping("exercise-questions")
//@RequiredArgsConstructor
//@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
//public class ExerciseQuestionsController {
//
//    ExerciseQuestionsService exerciseQuestionsService;
//
//    @GetMapping
//    public ApiResponse<List<ExerciseQuestionResponse>> getAllExerciseQuestions() {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.getAllExerciseQuestions();
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    @GetMapping("/{id}")
//    public ApiResponse<ExerciseQuestionResponse> getExerciseQuestionById(@PathVariable String id) {
//        ExerciseQuestions question = exerciseQuestionsService.getExerciseQuestionById(id)
//                .orElseThrow(() -> new RuntimeException("Exercise question not found with id: " + id));
//        return ApiResponse.<ExerciseQuestionResponse>builder()
//                .result(mapToResponse(question))
//                .build();
//    }
//
//    @PostMapping("/create")
//    public ApiResponse<ExerciseQuestionResponse> createExerciseQuestion(@RequestBody ExerciseQuestionRequest questionRequest) {
//        ExerciseQuestions question = mapToEntity(questionRequest);
//        ExerciseQuestions createdQuestion = exerciseQuestionsService.createExerciseQuestion(question);
//        return ApiResponse.<ExerciseQuestionResponse>builder()
//                .result(mapToResponse(createdQuestion))
//                .build();
//    }
//
//    @PutMapping("/{id}")
//    public ApiResponse<ExerciseQuestionResponse> updateExerciseQuestion(@PathVariable String id,
//                                                                     @RequestBody ExerciseQuestionRequest questionRequest) {
//        ExerciseQuestions questionDetails = mapToEntity(questionRequest);
//        ExerciseQuestions updatedQuestion = exerciseQuestionsService.updateExerciseQuestion(id, questionDetails);
//        return ApiResponse.<ExerciseQuestionResponse>builder()
//                .result(mapToResponse(updatedQuestion))
//                .build();
//    }
//
//    @DeleteMapping("/{id}")
//    public ApiResponse<Void> deleteExerciseQuestion(@PathVariable String id) {
//        exerciseQuestionsService.deleteExerciseQuestion(id);
//        return ApiResponse.<Void>builder()
//                .result(null)
//                .build();
//    }
//
//    @GetMapping("/exercise/{exerciseId}")
//    public ApiResponse<List<ExerciseQuestionResponse>> getExerciseQuestionsByExerciseId(@PathVariable String exerciseId) {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.getExerciseQuestionsByExerciseId(exerciseId);
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    @GetMapping("/type/{type}")
//    public ApiResponse<List<ExerciseQuestionResponse>> getExerciseQuestionsByType(@PathVariable String type) {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.getExerciseQuestionsByType(type);
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    @GetMapping("/difficulty/{difficulty}")
//    public ApiResponse<List<ExerciseQuestionResponse>> getExerciseQuestionsByDifficulty(@PathVariable String difficulty) {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.getExerciseQuestionsByDifficulty(difficulty);
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    @GetMapping("/search")
//    public ApiResponse<List<ExerciseQuestionResponse>> searchExerciseQuestions(@RequestParam String searchTerm) {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.searchExerciseQuestions(searchTerm);
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    @GetMapping("/paginated")
//    public ApiResponse<Page<ExerciseQuestionResponse>> getExerciseQuestionsPaginated(@RequestParam(defaultValue = "0") int page,
//                                                                                    @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<ExerciseQuestions> questionsPage = exerciseQuestionsService.getAllExerciseQuestionsPaginated(pageable);
//        Page<ExerciseQuestionResponse> questionResponsesPage = questionsPage.map(this::mapToResponse);
//        return ApiResponse.<Page<ExerciseQuestionResponse>>builder()
//                .result(questionResponsesPage)
//                .build();
//    }
//
//    @GetMapping("/exercise/{exerciseId}/paginated")
//    public ApiResponse<Page<ExerciseQuestionResponse>> getExerciseQuestionsByExercisePaginated(@PathVariable String exerciseId,
//                                                                                              @RequestParam(defaultValue = "0") int page,
//                                                                                              @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<ExerciseQuestions> questionsPage = exerciseQuestionsService.getExerciseQuestionsByExercisePaginated(exerciseId, pageable);
//        Page<ExerciseQuestionResponse> questionResponsesPage = questionsPage.map(this::mapToResponse);
//        return ApiResponse.<Page<ExerciseQuestionResponse>>builder()
//                .result(questionResponsesPage)
//                .build();
//    }
//
//    @GetMapping("/random/{exerciseId}")
//    public ApiResponse<List<ExerciseQuestionResponse>> getRandomExerciseQuestions(@PathVariable String exerciseId,
//                                                                                 @RequestParam(defaultValue = "10") int count) {
//        List<ExerciseQuestions> questions = exerciseQuestionsService.getRandomExerciseQuestions(exerciseId, count);
//        List<ExerciseQuestionResponse> questionResponses = questions.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<ExerciseQuestionResponse>>builder()
//                .result(questionResponses)
//                .build();
//    }
//
//    // Helper methods for mapping
//    private ExerciseQuestionResponse mapToResponse(ExerciseQuestions question) {
//        return ExerciseQuestionResponse.builder()
//                .id(question.getId())
//                .questionText(question.getQuestionText())
//                .questionType(question.getQuestionType())
//                .difficulty(question.getDifficulty())
//                .exerciseId(question.getExercise() != null ? question.getExercise().getId() : null)
//                .build();
//    }
//
//    private ExerciseQuestions mapToEntity(ExerciseQuestionRequest request) {
//        return ExerciseQuestions.builder()
//                .questionText(request.getQuestionText())
//                .questionType(request.getQuestionType())
//                .difficulty(request.getDifficulty())
//                .build();
//    }
//}



