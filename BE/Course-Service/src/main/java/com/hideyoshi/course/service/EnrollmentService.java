package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.entity.Course;
import com.hideyoshi.course.entity.Enrollment;
import com.hideyoshi.course.mapper.EnrollmentMapper;
import com.hideyoshi.course.repository.EnrollmentRepository;
import com.hideyoshi.course.dto.request.EnrollmentCreationRequest;
import com.hideyoshi.course.dto.response.EnrollmentResponse;
import com.hideyoshi.course.entity.User;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class EnrollmentService {

    EnrollmentRepository enrollmentRepository;
    EnrollmentMapper enrollMapper;

    /**
     * Create a new enrollment
     */
    public EnrollmentResponse createEnrollment(EnrollmentCreationRequest request) {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        Optional<Enrollment> existing = enrollmentRepository.findByUserIdAndCourseId(userId, request.getCourseId());
        if (existing.isPresent()) {
            Enrollment e = existing.get();

            if (e.getStatus() == AttemptStatus.CANCELLED) {
                e.setStatus(AttemptStatus.IN_PROGRESS);
                e = enrollmentRepository.save(e);
            }

            return mapToResponse(e);
        }

        Enrollment enrollment = Enrollment.builder()
                .user(User.builder().id(userId).build())
                .course(Course.builder().id(request.getCourseId()).build())
                .status(AttemptStatus.IN_PROGRESS)
                .enrolledAt(LocalDateTime.now())
                .build();

        Enrollment saved = enrollmentRepository.save(enrollment);

        return mapToResponse(saved);
    }

    /**
     * Get enrollments by course ID
     */
    @Transactional(readOnly = true)
    public List<EnrollmentResponse> getEnrollmentsByCourseId(String courseId) {
        return enrollmentRepository.findByCourseId(courseId)
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    /**
     * Delete enrollment
     */
    public void deleteEnrollment(String id) {
        log.info("Deleting enrollment with id: {}", id);
        enrollmentRepository.deleteById(id);
    }

    /**
     * Map entity to response DTO
     */
    private EnrollmentResponse mapToResponse(Enrollment enrollment) {
        return EnrollmentResponse.builder()
                .id(enrollment.getId())
                .userId(enrollment.getUser().getId())
                .userName(enrollment.getUser().getUsername())
                .courseId(enrollment.getCourse().getId())
                .courseTitle(enrollment.getCourse().getTitle())
                .status(enrollment.getStatus().name())
                .enrolledAt(enrollment.getEnrolledAt())
                .completedAt(enrollment.getCompletedAt())
                .build();
    }

    public List<EnrollmentResponse> getMyEnrollments() {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        List<Enrollment> enrollments = enrollmentRepository.findAllByUser_Id(userId);
        return enrollments.stream().map(this::mapToResponse).toList();
    }

    public Boolean isValidEnrollment(String courseId) {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return enrollmentRepository.findByUserIdAndCourseId(userId, courseId).isPresent();
    }
}









