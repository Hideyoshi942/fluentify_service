package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.Enrollment;
import com.hideyoshi.course.repository.EnrollmentRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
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

    /**
     * Create a new enrollment
     */
    public Enrollment createEnrollment(Enrollment enrollment) {
        enrollment.setEnrolledAt(LocalDateTime.now());
        return enrollmentRepository.save(enrollment);
    }

    /**
     * Get enrollment by ID
     */
    @Transactional(readOnly = true)
    public Optional<Enrollment> getEnrollmentById(String id) {
        return enrollmentRepository.findById(id);
    }

    /**
     * Get all enrollments
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getAllEnrollments() {
        return enrollmentRepository.findAll();
    }

    /**
     * Get all enrollments with pagination
     */
    @Transactional(readOnly = true)
    public Page<Enrollment> getAllEnrollmentsPaginated(Pageable pageable) {
        return enrollmentRepository.findAll(pageable);
    }

    /**
     * Get enrollments by user ID
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getEnrollmentsByUserId(String userId) {
        return enrollmentRepository.findAll().stream()
                .filter(enrollment -> enrollment.getUser().getId().equals(userId))
                .toList();
    }

    /**
     * Get enrollments by course ID
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getEnrollmentsByCourseId(String courseId) {
        return enrollmentRepository.findAll().stream()
                .filter(enrollment -> enrollment.getCourse().getId().equals(courseId))
                .toList();
    }

    /**
     * Check if user is enrolled in course
     */
    @Transactional(readOnly = true)
    public boolean isUserEnrolledInCourse(String userId, String courseId) {
        return enrollmentRepository.findAll().stream()
                .anyMatch(enrollment -> enrollment.getUser().getId().equals(userId) &&
                        enrollment.getCourse().getId().equals(courseId));
    }

    /**
     * Update enrollment
     */
    public Enrollment updateEnrollment(String id, Enrollment enrollmentDetails) {
        return enrollmentRepository.findById(id)
                .map(existingEnrollment -> {
                    existingEnrollment.setCompletedAt(enrollmentDetails.getCompletedAt());
                    return enrollmentRepository.save(existingEnrollment);
                })
                .orElseThrow(() -> new RuntimeException("Enrollment not found with id: " + id));
    }

    /**
     * Mark enrollment as completed
     */
    public Enrollment markEnrollmentCompleted(String id) {
        return enrollmentRepository.findById(id)
                .map(existingEnrollment -> {
                    existingEnrollment.setCompletedAt(LocalDateTime.now());
                    return enrollmentRepository.save(existingEnrollment);
                })
                .orElseThrow(() -> new RuntimeException("Enrollment not found with id: " + id));
    }

    /**
     * Update enrollment progress
     */
    public Enrollment updateEnrollmentProgress(String id, double progress) {
        return enrollmentRepository.findById(id)
                .map(existingEnrollment -> {
                    if (progress >= 100.0) {
                        existingEnrollment.setCompletedAt(LocalDateTime.now());
                    }
                    return enrollmentRepository.save(existingEnrollment);
                })
                .orElseThrow(() -> new RuntimeException("Enrollment not found with id: " + id));
    }

    /**
     * Delete enrollment
     */
    public void deleteEnrollment(String id) {
        if (enrollmentRepository.existsById(id)) {
            enrollmentRepository.deleteById(id);
        } else {
            throw new RuntimeException("Enrollment not found with id: " + id);
        }
    }

    /**
     * Check if enrollment exists
     */
    @Transactional(readOnly = true)
    public boolean enrollmentExists(String id) {
        return enrollmentRepository.existsById(id);
    }

    /**
     * Get completed enrollments
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getCompletedEnrollments() {
        return enrollmentRepository.findAll().stream()
                .filter(enrollment -> enrollment.getCompletedAt() != null)
                .toList();
    }

    /**
     * Get active enrollments (not completed)
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getActiveEnrollments() {
        return enrollmentRepository.findAll().stream()
                .filter(enrollment -> enrollment.getCompletedAt() == null)
                .toList();
    }

    /**
     * Get enrollments by progress range
     */
    @Transactional(readOnly = true)
    public List<Enrollment> getEnrollmentsByProgressRange(double minProgress, double maxProgress) {
        return enrollmentRepository.findAll().stream()
                .toList();
    }

    /**
     * Get enrollment count by course
     */
    @Transactional(readOnly = true)
    public long getEnrollmentCountByCourse(String courseId) {
        return enrollmentRepository.findAll().stream()
                .filter(enrollment -> enrollment.getCourse().getId().equals(courseId))
                .count();
    }
}





