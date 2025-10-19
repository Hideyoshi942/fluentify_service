package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.request.CourseCreationRequest;
import com.hideyoshi.course.dto.request.CourseUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.dto.response.CourseThemeResponse;
import com.hideyoshi.course.service.CourseService;
import com.hideyoshi.course.utils.File.PageResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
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
public class CourseController {

    CourseService courseService;

    @GetMapping
    public ApiResponse<Page<CourseResponse>> getAllCourses(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<CourseResponse>>builder()
                .result(courseService.getAllCourses(keyword, page, size, sort, direction))
                .build();
    }

    @GetMapping("/isPublished")
    public ApiResponse<Page<CourseResponse>> getAllCoursesPublished(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<CourseResponse>>builder()
                .result(courseService.getAllCoursesPublished(keyword, page, size, sort, direction))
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
    public ApiResponse<CourseResponse> createCourse(@ModelAttribute CourseCreationRequest courseCreationRequest, @RequestPart(value = "file", required = false) MultipartFile file) throws IOException {
        CourseResponse course = courseService.createCourse(courseCreationRequest, file);
        return ApiResponse.<CourseResponse>builder()
                .result(course)
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<CourseResponse> updateCourse(@PathVariable String id, @RequestPart("courseUpdateRequest") CourseUpdateRequest courseUpdateRequest, @RequestPart(required = false) MultipartFile file) throws IOException {
        CourseResponse course = courseService.updateCourse(id, courseUpdateRequest, file);
        return ApiResponse.<CourseResponse>builder()
                .result(course)
                .build();
    }

    @DeleteMapping("/delete/{id}")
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
    public ApiResponse<PageResponse<CourseResponse>> getCoursesByLevel(
            @PathVariable String level,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        var courses = courseService.getCoursesByLevel(level, page, size, sort, direction);
        return ApiResponse.<PageResponse<CourseResponse>>builder().result(courses).build();
    }

    @GetMapping("/categories")
    public ApiResponse<List<CourseThemeResponse>> getAllCategory() {
        return ApiResponse.<List<CourseThemeResponse>>builder().result(courseService.getAllCategory()).build();
    }

    @GetMapping("/admin/categories")
    public ApiResponse<List<CourseThemeResponse>> getAllCategoryForAdmin() {
        return ApiResponse.<List<CourseThemeResponse>>builder().result(courseService.getAllCategoryForAdmin()).build();
    }

    @PutMapping("/publish/{id}")
    public ApiResponse<CourseResponse> publishCourse(@PathVariable String id) {
        return ApiResponse.<CourseResponse>builder().result(courseService.publishCourse(id)).build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importCourses(@RequestParam("file") MultipartFile file, @RequestParam("images") MultipartFile[] images) {
        return ApiResponse.<Integer>builder().result(courseService.importCourses(file, images)).build();
    }

    @GetMapping("/isPublished/in-progress")
    public ApiResponse<Page<CourseResponse>> getAllCoursesInProgress(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "enrolledAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<CourseResponse>>builder()
                .result(courseService.getAllCoursesInProgress(keyword, page, size, sort, direction))
                .build();
    }

    @GetMapping("/isPublished/completed")
    public ApiResponse<Page<CourseResponse>> getAllCoursesCompleted(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "enrolledAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<CourseResponse>>builder()
                .result(courseService.getAllCoursesCompleted(keyword, page, size, sort, direction))
                .build();
    }

    @GetMapping("/isPublished/suggest")
    public ApiResponse<Page<CourseResponse>> getAllCoursesSuggest(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<CourseResponse>>builder()
                .result(courseService.getAllCoursesSuggest(keyword, page, size, sort, direction))
                .build();
    }
}
