package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.LessonRequest;
import com.hideyoshi.course.dto.request.LessonUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.entity.Lessons;
import com.hideyoshi.course.service.LessonsService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("lessons")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class LessonsController {

    LessonsService lessonsService;

    @GetMapping
    public ApiResponse<List<LessonResponse>> getAllLessons() {
        return ApiResponse.<List<LessonResponse>>builder()
                .result(lessonsService.getAllLessons())
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<LessonResponse> getLessonById(@PathVariable String id) {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonsService.getLessonById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<LessonResponse> createLesson(@ModelAttribute LessonRequest lessonRequest) throws IOException {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonsService.createLesson(lessonRequest))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<LessonResponse> updateLesson(@PathVariable String id,
                                                    @RequestBody LessonUpdateRequest lessonUpdateRequest) throws IOException {
        return ApiResponse.<LessonResponse>builder()
                .result(lessonsService.updateLesson(id, lessonUpdateRequest))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteLesson(@PathVariable String id) {
        lessonsService.deleteLesson(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/course/{courseId}")
    public ApiResponse<List<LessonResponse>> getLessonsByCourseId(@PathVariable String courseId) {
        return ApiResponse.<List<LessonResponse>>builder()
                .result(lessonsService.getLessonsByCourseId(courseId))
                .build();
    }

    @GetMapping("/section/{sectionId}")
    public ApiResponse<List<LessonResponse>> getLessonsBySectionId(@PathVariable String sectionId) {
        return ApiResponse.<List<LessonResponse>>builder()
                .result(lessonsService.getLessonsByCourseSectionId(sectionId))
                .build();
    }
}



