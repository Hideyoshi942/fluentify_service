//package com.hideyoshi.course.controller;
//
//import com.hideyoshi.course.dto.request.UserLessonProgressRequest;
//import com.hideyoshi.course.dto.response.ApiResponse;
//import com.hideyoshi.course.dto.response.UserLessonProgressResponse;
//import com.hideyoshi.course.entity.UserLessonProgress;
//import com.hideyoshi.course.service.UserLessonProgressService;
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
//@RequestMapping("user-lesson-progress")
//@RequiredArgsConstructor
//@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
//public class UserLessonProgressController {
//
//    UserLessonProgressService userLessonProgressService;
//
//    @GetMapping
//    public ApiResponse<List<UserLessonProgressResponse>> getAllUserLessonProgress() {
//        List<UserLessonProgress> progressList = userLessonProgressService.getAllUserLessonProgress();
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/{id}")
//    public ApiResponse<UserLessonProgressResponse> getUserLessonProgressById(@PathVariable String id) {
//        UserLessonProgress progress = userLessonProgressService.getUserLessonProgressById(id)
//                .orElseThrow(() -> new RuntimeException("User lesson progress not found with id: " + id));
//        return ApiResponse.<UserLessonProgressResponse>builder()
//                .result(mapToResponse(progress))
//                .build();
//    }
//
//    @PostMapping("/create")
//    public ApiResponse<UserLessonProgressResponse> createUserLessonProgress(@RequestBody UserLessonProgressRequest progressRequest) {
//        UserLessonProgress progress = mapToEntity(progressRequest);
//        UserLessonProgress createdProgress = userLessonProgressService.createUserLessonProgress(progress);
//        return ApiResponse.<UserLessonProgressResponse>builder()
//                .result(mapToResponse(createdProgress))
//                .build();
//    }
//
//    @PutMapping("/{id}")
//    public ApiResponse<UserLessonProgressResponse> updateUserLessonProgress(@PathVariable String id,
//                                                                          @RequestBody UserLessonProgressRequest progressRequest) {
//        UserLessonProgress progressDetails = mapToEntity(progressRequest);
//        UserLessonProgress updatedProgress = userLessonProgressService.updateUserLessonProgress(id, progressDetails);
//        return ApiResponse.<UserLessonProgressResponse>builder()
//                .result(mapToResponse(updatedProgress))
//                .build();
//    }
//
//    @DeleteMapping("/{id}")
//    public ApiResponse<Void> deleteUserLessonProgress(@PathVariable String id) {
//        userLessonProgressService.deleteUserLessonProgress(id);
//        return ApiResponse.<Void>builder()
//                .result(null)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}")
//    public ApiResponse<List<UserLessonProgressResponse>> getUserLessonProgressByUserId(@PathVariable String userId) {
//        List<UserLessonProgress> progressList = userLessonProgressService.getUserLessonProgressByUserId(userId);
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/lesson/{lessonId}")
//    public ApiResponse<List<UserLessonProgressResponse>> getUserLessonProgressByLessonId(@PathVariable String lessonId) {
//        List<UserLessonProgress> progressList = userLessonProgressService.getUserLessonProgressByLessonId(lessonId);
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}/lesson/{lessonId}")
//    public ApiResponse<UserLessonProgressResponse> getUserLessonProgressByUserAndLesson(@PathVariable String userId,
//                                                                                       @PathVariable String lessonId) {
//        UserLessonProgress progress = userLessonProgressService.getUserLessonProgressByUserAndLesson(userId, lessonId)
//                .orElseThrow(() -> new RuntimeException("User lesson progress not found for user: " + userId + " and lesson: " + lessonId));
//        return ApiResponse.<UserLessonProgressResponse>builder()
//                .result(mapToResponse(progress))
//                .build();
//    }
//
//    @GetMapping("/course/{courseId}")
//    public ApiResponse<List<UserLessonProgressResponse>> getUserLessonProgressByCourseId(@PathVariable String courseId) {
//        List<UserLessonProgress> progressList = userLessonProgressService.getUserLessonProgressByCourseId(courseId);
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}/course/{courseId}")
//    public ApiResponse<List<UserLessonProgressResponse>> getUserLessonProgressByUserAndCourse(@PathVariable String userId,
//                                                                                             @PathVariable String courseId) {
//        List<UserLessonProgress> progressList = userLessonProgressService.getUserLessonProgressByUserAndCourse(userId, courseId);
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/status/{status}")
//    public ApiResponse<List<UserLessonProgressResponse>> getUserLessonProgressByStatus(@PathVariable String status) {
//        List<UserLessonProgress> progressList = userLessonProgressService.getUserLessonProgressByStatus(status);
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/completed")
//    public ApiResponse<List<UserLessonProgressResponse>> getCompletedUserLessonProgress() {
//        List<UserLessonProgress> progressList = userLessonProgressService.getCompletedUserLessonProgress();
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/in-progress")
//    public ApiResponse<List<UserLessonProgressResponse>> getInProgressUserLessonProgress() {
//        List<UserLessonProgress> progressList = userLessonProgressService.getInProgressUserLessonProgress();
//        List<UserLessonProgressResponse> progressResponses = progressList.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<UserLessonProgressResponse>>builder()
//                .result(progressResponses)
//                .build();
//    }
//
//    @GetMapping("/paginated")
//    public ApiResponse<Page<UserLessonProgressResponse>> getUserLessonProgressPaginated(@RequestParam(defaultValue = "0") int page,
//                                                                                       @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<UserLessonProgress> progressPage = userLessonProgressService.getAllUserLessonProgressPaginated(pageable);
//        Page<UserLessonProgressResponse> progressResponsesPage = progressPage.map(this::mapToResponse);
//        return ApiResponse.<Page<UserLessonProgressResponse>>builder()
//                .result(progressResponsesPage)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}/paginated")
//    public ApiResponse<Page<UserLessonProgressResponse>> getUserLessonProgressByUserPaginated(@PathVariable String userId,
//                                                                                             @RequestParam(defaultValue = "0") int page,
//                                                                                             @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<UserLessonProgress> progressPage = userLessonProgressService.getUserLessonProgressByUserPaginated(userId, pageable);
//        Page<UserLessonProgressResponse> progressResponsesPage = progressPage.map(this::mapToResponse);
//        return ApiResponse.<Page<UserLessonProgressResponse>>builder()
//                .result(progressResponsesPage)
//                .build();
//    }
//
//    // Helper methods for mapping
//    private UserLessonProgressResponse mapToResponse(UserLessonProgress progress) {
//        return UserLessonProgressResponse.builder()
//                .id(progress.getId())
//                .userId(progress.getUser() != null ? progress.getUser().getId() : null)
//                .lessonId(progress.getLesson() != null ? progress.getLesson().getId() : null)
//                .courseId(progress.getCourse() != null ? progress.getCourse().getId() : null)
//                .status(progress.getStatus())
//                .progressPercentage(progress.getProgressPercentage())
//                .completedAt(progress.getCompletedAt())
//                .lastAccessedAt(progress.getLastAccessedAt())
//                .build();
//    }
//
//    private UserLessonProgress mapToEntity(UserLessonProgressRequest request) {
//        return UserLessonProgress.builder()
//                .status(request.getStatus())
//                .progressPercentage(request.getProgressPercentage())
//                .completedAt(request.getCompletedAt())
//                .lastAccessedAt(request.getLastAccessedAt())
//                .build();
//    }
//}



