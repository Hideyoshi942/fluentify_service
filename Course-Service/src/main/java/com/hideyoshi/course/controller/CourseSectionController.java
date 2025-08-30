package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.CourseSectionRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.entity.CourseSection;
import com.hideyoshi.course.service.CourseSectionService;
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
@RequestMapping("course-sections")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseSectionController {

    CourseSectionService courseSectionService;

    @GetMapping
    public ApiResponse<List<CourseSectionResponse>> getAllCourseSections() {
        return ApiResponse.<List<CourseSectionResponse>>builder()
                .result(courseSectionService.getAllCourseSections())
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<CourseSectionResponse> getCourseSectionById(@PathVariable String id) {
        return ApiResponse.<CourseSectionResponse>builder()
                .result(courseSectionService.getCourseSectionById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<CourseSectionResponse> createCourseSection(@RequestBody CourseSectionRequest sectionRequest) {
        return ApiResponse.<CourseSectionResponse>builder()
                .result(courseSectionService.createCourseSection(sectionRequest))
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<CourseSectionResponse> updateCourseSection(@PathVariable String id, 
                                                                @RequestBody CourseSectionRequest sectionRequest) {
        return ApiResponse.<CourseSectionResponse>builder()
                .result(courseSectionService.updateCourseSection(id, sectionRequest))
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deleteCourseSection(@PathVariable String id) {
        courseSectionService.deleteCourseSection(id);
        return ApiResponse.<Void>builder()
                .result(null)
                .build();
    }

    @GetMapping("/course/{courseId}")
    public ApiResponse<List<CourseSectionResponse>> getCourseSectionsByCourseId(@PathVariable String courseId) {
        return ApiResponse.<List<CourseSectionResponse>>builder()
                .result(courseSectionService.getCourseSectionsByCourseId(courseId))
                .build();
    }
}



