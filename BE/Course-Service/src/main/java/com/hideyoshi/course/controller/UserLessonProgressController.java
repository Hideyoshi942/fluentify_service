package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.service.UserLessonProgressService;
import com.hideyoshi.course.dto.request.UserLessonProgressCreationRequest;
import com.hideyoshi.course.dto.response.UserLessonProgressResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("user-lesson-progress")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class UserLessonProgressController {

    UserLessonProgressService userLessonProgressService;

    /**
     * Create or update user lesson progress
     */
    @PostMapping("/create")
    public ApiResponse<UserLessonProgressResponse> createOrUpdateProgress(@RequestBody UserLessonProgressCreationRequest request) {

        UserLessonProgressResponse response = userLessonProgressService.createProgress(request);
        return ApiResponse.<UserLessonProgressResponse>builder().result(response).build();
    }

    @PostMapping("/complete")
    public ApiResponse<UserLessonProgressResponse> completeLesson(@RequestBody UserLessonProgressCreationRequest request) {
        return ApiResponse.<UserLessonProgressResponse>builder().result(userLessonProgressService.completeLesson(request)).build();
    }

    /**
     * Delete progress
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteProgress(@PathVariable String id) {
        log.info("Deleting progress with id: {}", id);
        
        userLessonProgressService.deleteProgress(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/status/{lessonId}")
    public ApiResponse<UserLessonProgressResponse> getUserProgressStatistics(@PathVariable String lessonId) {
        return ApiResponse.<UserLessonProgressResponse>builder().result(userLessonProgressService.getUserProgressStatistics(lessonId)).build();
    }


}
