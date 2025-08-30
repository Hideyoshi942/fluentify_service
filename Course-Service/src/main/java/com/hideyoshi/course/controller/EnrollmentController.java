//package com.hideyoshi.course.controller;
//
//import com.hideyoshi.course.dto.request.EnrollmentRequest;
//import com.hideyoshi.course.dto.response.ApiResponse;
//import com.hideyoshi.course.dto.response.EnrollmentResponse;
//import com.hideyoshi.course.entity.Enrollment;
//import com.hideyoshi.course.service.EnrollmentService;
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
//@RequestMapping("enrollments")
//@RequiredArgsConstructor
//@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
//public class EnrollmentController {
//
//    EnrollmentService enrollmentService;
//
//    @GetMapping
//    public ApiResponse<List<EnrollmentResponse>> getAllEnrollments() {
//        List<Enrollment> enrollments = enrollmentService.getAllEnrollments();
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/{id}")
//    public ApiResponse<EnrollmentResponse> getEnrollmentById(@PathVariable String id) {
//        Enrollment enrollment = enrollmentService.getEnrollmentById(id)
//                .orElseThrow(() -> new RuntimeException("Enrollment not found with id: " + id));
//        return ApiResponse.<EnrollmentResponse>builder()
//                .result(mapToResponse(enrollment))
//                .build();
//    }
//
//    @PostMapping("/create")
//    public ApiResponse<EnrollmentResponse> createEnrollment(@RequestBody EnrollmentRequest enrollmentRequest) {
//        Enrollment enrollment = mapToEntity(enrollmentRequest);
//        Enrollment createdEnrollment = enrollmentService.createEnrollment(enrollment);
//        return ApiResponse.<EnrollmentResponse>builder()
//                .result(mapToResponse(createdEnrollment))
//                .build();
//    }
//
//    @PutMapping("/{id}")
//    public ApiResponse<EnrollmentResponse> updateEnrollment(@PathVariable String id,
//                                                          @RequestBody EnrollmentRequest enrollmentRequest) {
//        Enrollment enrollmentDetails = mapToEntity(enrollmentRequest);
//        Enrollment updatedEnrollment = enrollmentService.updateEnrollment(id, enrollmentDetails);
//        return ApiResponse.<EnrollmentResponse>builder()
//                .result(mapToResponse(updatedEnrollment))
//                .build();
//    }
//
//    @DeleteMapping("/{id}")
//    public ApiResponse<Void> deleteEnrollment(@PathVariable String id) {
//        enrollmentService.deleteEnrollment(id);
//        return ApiResponse.<Void>builder()
//                .result(null)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}")
//    public ApiResponse<List<EnrollmentResponse>> getEnrollmentsByUserId(@PathVariable String userId) {
//        List<Enrollment> enrollments = enrollmentService.getEnrollmentsByUserId(userId);
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/course/{courseId}")
//    public ApiResponse<List<EnrollmentResponse>> getEnrollmentsByCourseId(@PathVariable String courseId) {
//        List<Enrollment> enrollments = enrollmentService.getEnrollmentsByCourseId(courseId);
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}/course/{courseId}")
//    public ApiResponse<EnrollmentResponse> getEnrollmentByUserAndCourse(@PathVariable String userId,
//                                                                       @PathVariable String courseId) {
//        Enrollment enrollment = enrollmentService.getEnrollmentByUserAndCourse(userId, courseId)
//                .orElseThrow(() -> new RuntimeException("Enrollment not found for user: " + userId + " and course: " + courseId));
//        return ApiResponse.<EnrollmentResponse>builder()
//                .result(mapToResponse(enrollment))
//                .build();
//    }
//
//    @GetMapping("/status/{status}")
//    public ApiResponse<List<EnrollmentResponse>> getEnrollmentsByStatus(@PathVariable String status) {
//        List<Enrollment> enrollments = enrollmentService.getEnrollmentsByStatus(status);
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/active")
//    public ApiResponse<List<EnrollmentResponse>> getActiveEnrollments() {
//        List<Enrollment> enrollments = enrollmentService.getActiveEnrollments();
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/completed")
//    public ApiResponse<List<EnrollmentResponse>> getCompletedEnrollments() {
//        List<Enrollment> enrollments = enrollmentService.getCompletedEnrollments();
//        List<EnrollmentResponse> enrollmentResponses = enrollments.stream()
//                .map(this::mapToResponse)
//                .collect(Collectors.toList());
//        return ApiResponse.<List<EnrollmentResponse>>builder()
//                .result(enrollmentResponses)
//                .build();
//    }
//
//    @GetMapping("/paginated")
//    public ApiResponse<Page<EnrollmentResponse>> getEnrollmentsPaginated(@RequestParam(defaultValue = "0") int page,
//                                                                         @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<Enrollment> enrollmentsPage = enrollmentService.getAllEnrollmentsPaginated(pageable);
//        Page<EnrollmentResponse> enrollmentResponsesPage = enrollmentsPage.map(this::mapToResponse);
//        return ApiResponse.<Page<EnrollmentResponse>>builder()
//                .result(enrollmentResponsesPage)
//                .build();
//    }
//
//    @GetMapping("/user/{userId}/paginated")
//    public ApiResponse<Page<EnrollmentResponse>> getUserEnrollmentsPaginated(@PathVariable String userId,
//                                                                             @RequestParam(defaultValue = "0") int page,
//                                                                             @RequestParam(defaultValue = "20") int size) {
//        Pageable pageable = PageRequest.of(page, size);
//        Page<Enrollment> enrollmentsPage = enrollmentService.getUserEnrollmentsPaginated(userId, pageable);
//        Page<EnrollmentResponse> enrollmentResponsesPage = enrollmentsPage.map(this::mapToResponse);
//        return ApiResponse.<Page<EnrollmentResponse>>builder()
//                .result(enrollmentResponsesPage)
//                .build();
//    }
//
//    // Helper methods for mapping
//    private EnrollmentResponse mapToResponse(Enrollment enrollment) {
//        return EnrollmentResponse.builder()
//                .id(enrollment.getId())
//                .userId(enrollment.getUser() != null ? enrollment.getUser().getId() : null)
//                .courseId(enrollment.getCourse() != null ? enrollment.getCourse().getId() : null)
//                .enrollmentDate(enrollment.getEnrollmentDate())
//                .completionDate(enrollment.getCompletionDate())
//                .status(enrollment.getStatus())
//                .build();
//    }
//
//    private Enrollment mapToEntity(EnrollmentRequest request) {
//        return Enrollment.builder()
//                .enrollmentDate(request.getEnrollmentDate())
//                .completionDate(request.getCompletionDate())
//                .status(request.getStatus())
//                .build();
//    }
//}



