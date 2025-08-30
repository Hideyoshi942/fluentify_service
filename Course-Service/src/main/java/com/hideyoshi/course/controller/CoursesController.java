package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.CourseRequest;
import com.hideyoshi.course.dto.request.CourseUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.service.CourseService;
import com.hideyoshi.course.utils.File.PageResponse;
import jakarta.websocket.server.PathParam;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("courses")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CoursesController {

    CourseService courseService;

    @GetMapping
    public ApiResponse<List<CourseResponse>> getAllCourses() {
        List<CourseResponse> courses = courseService.getAllCourses();
        return ApiResponse.<List<CourseResponse>>builder()
                .result(courses)
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<CourseResponse> getCourseById(@PathVariable String id) {
        CourseResponse course = courseService.getCourseById(id);
        return ApiResponse.<CourseResponse>builder()
                .result(course)
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<CourseResponse> createCourse(@RequestBody CourseRequest courseRequest, MultipartFile file) throws IOException {
        CourseResponse course = courseService.createCourse(courseRequest, file);
        return ApiResponse.<CourseResponse>builder()
                .result(course)
                .build();
    }

    @PutMapping("/{id}")
    public ApiResponse<CourseResponse> updateCourse(@PathVariable String id, @RequestBody CourseUpdateRequest courseUpdateRequest, @RequestPart(required = false) MultipartFile file) throws IOException {
        CourseResponse course = courseService.updateCourse(id, courseUpdateRequest, file);
        return ApiResponse.<CourseResponse>builder()
                .result(course)
                .build();
    }

    @DeleteMapping("/{id}")
    public ApiResponse<CourseResponse> deleteCourse(@PathVariable String id) {
        courseService.deleteCourse(id);
        return ApiResponse.<CourseResponse>builder()
                .result(null)
                .build();
    }

    @GetMapping("/published")
    public ApiResponse<List<CourseResponse>> getPublishedCourses() {
        List<CourseResponse> courses = courseService.getPublishedCourses();
        return ApiResponse.<List<CourseResponse>>builder()
                .result(courses)
                .build();
    }

    @GetMapping("/level/{level}")
    public ApiResponse<PageResponse<CourseResponse>> getCoursesByLevel(@PathVariable String level,
                                                               @RequestParam(defaultValue = "0") int page,
                                                               @RequestParam(defaultValue = "20") int size,
                                                               @RequestParam(defaultValue = "createAt") String sort
                                                               ) {
        var courses = courseService.getCoursesByLevel(level, page, size, sort);
        return ApiResponse.<PageResponse<CourseResponse>>builder().result(courses).build();
    }
}
