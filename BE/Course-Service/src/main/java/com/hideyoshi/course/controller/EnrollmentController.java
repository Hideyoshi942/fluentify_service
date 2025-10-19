package com.hideyoshi.course.controller;

import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.service.EnrollmentService;
import com.hideyoshi.course.dto.request.EnrollmentCreationRequest;
import com.hideyoshi.course.dto.response.EnrollmentResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("enrollments")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class EnrollmentController {

    EnrollmentService enrollmentService;

    /**
     * Create a new enrollment
     */
    @PostMapping("/create")
    public ApiResponse<EnrollmentResponse> createEnrollment(@RequestBody EnrollmentCreationRequest request) {
        return ApiResponse.<EnrollmentResponse>builder().result(enrollmentService.createEnrollment(request)).build();
    }

    /**
     * Get enrollments by user ID
     */
    @GetMapping("/my-enrollment")
    public ApiResponse<List<EnrollmentResponse>> getMyEnrollments() {
        return ApiResponse.<List<EnrollmentResponse>>builder().result(enrollmentService.getMyEnrollments()).build();
    }

    @GetMapping("/validate/{courseId}")
    public ApiResponse<Boolean> isValidEnrollment(@PathVariable  String courseId) {
        return ApiResponse.<Boolean>builder().result(enrollmentService.isValidEnrollment(courseId)).build();
    }

    /**
     * Get enrollments by course ID
     */
    @GetMapping("/course/{courseId}")
    public ResponseEntity<List<EnrollmentResponse>> getEnrollmentsByCourseId(@PathVariable String courseId) {
        log.info("Getting enrollments for course: {}", courseId);
        
        List<EnrollmentResponse> enrollments = enrollmentService.getEnrollmentsByCourseId(courseId);
        return ResponseEntity.ok(enrollments);
    }

    /**
     * Delete enrollment
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteEnrollment(@PathVariable String id) {
        log.info("Deleting enrollment with id: {}", id);
        
        enrollmentService.deleteEnrollment(id);
        return ResponseEntity.noContent().build();
    }

}



