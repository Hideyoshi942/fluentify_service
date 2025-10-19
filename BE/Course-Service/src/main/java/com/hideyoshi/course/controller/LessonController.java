package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.LessonCreationRequest;
import com.hideyoshi.course.dto.request.LessonUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.service.LessonService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("lessons")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class LessonController {

    LessonService lessonService;

    @GetMapping("/{id}")
    public ApiResponse<LessonResponse> getLessonById(@PathVariable String id) {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonService.getLessonById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<LessonResponse> createLesson(@ModelAttribute LessonCreationRequest lessonCreationRequest) throws IOException {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonService.createLesson(lessonCreationRequest))
                .build();
    }

    @PutMapping(value = "/update/{id}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<LessonResponse> updateLesson(@PathVariable String id,
                                                    @ModelAttribute LessonUpdateRequest lessonUpdateRequest) throws IOException {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonService.updateLesson(id, lessonUpdateRequest))
                .build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Void> deleteLesson(@PathVariable String id) {
        lessonService.deleteLesson(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/section/{sectionId}")
    public ApiResponse<List<LessonResponse>> getLessonsBySectionId(@PathVariable String sectionId) {
        return ApiResponse.<List<LessonResponse>>builder()
                .result(lessonService.getLessonsByCourseSectionId(sectionId))
                .build();
    }
}










