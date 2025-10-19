package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.CourseSectionCreationRequest;
import com.hideyoshi.course.dto.request.CourseSectionUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.service.CourseSectionService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("course-sections")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseSectionController {

    CourseSectionService courseSectionService;

    @PostMapping("/create")
    public ApiResponse<CourseSectionResponse> createCourseSection(@RequestBody CourseSectionCreationRequest sectionRequest) {
        return ApiResponse.<CourseSectionResponse>builder()
                .result(courseSectionService.createCourseSection(sectionRequest))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<CourseSectionResponse> updateCourseSection(@PathVariable String id, 
                                                                @RequestBody CourseSectionUpdateRequest courseSectionUpdateRequest) {
        return ApiResponse.<CourseSectionResponse>builder()
                .result(courseSectionService.updateCourseSection(id, courseSectionUpdateRequest))
                .build();
    }

    @DeleteMapping("/delete/{id}")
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

    @PostMapping("/create/import")
    public ApiResponse<Integer> importCourseSections(@RequestParam("file") MultipartFile file, @RequestParam("courseId") String courseId) {
        return ApiResponse.<Integer>builder()
                .result(courseSectionService.importCourseSections(file, courseId))
                .build();
    }
}










