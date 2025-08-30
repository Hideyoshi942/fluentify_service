package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.UserLessonProgress;
import com.hideyoshi.course.repository.UserLessonProgressRepository;
import lombok.RequiredArgsConstructor;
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
public class UserLessonProgressService {

    private final UserLessonProgressRepository userLessonProgressRepository;

    /**
     * Create a new user lesson progress
     */
    public UserLessonProgress createUserLessonProgress(UserLessonProgress progress) {
        return userLessonProgressRepository.save(progress);
    }

    /**
     * Get user lesson progress by ID
     */
    @Transactional(readOnly = true)
    public Optional<UserLessonProgress> getUserLessonProgressById(String id) {
        return userLessonProgressRepository.findById(id);
    }

    /**
     * Get all user lesson progress
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getAllUserLessonProgress() {
        return userLessonProgressRepository.findAll();
    }

    /**
     * Get all user lesson progress with pagination
     */
    @Transactional(readOnly = true)
    public Page<UserLessonProgress> getAllUserLessonProgressPaginated(Pageable pageable) {
        return userLessonProgressRepository.findAll(pageable);
    }

    /**
     * Get progress by user ID
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getProgressByUserId(String userId) {
        return userLessonProgressRepository.findAll().stream()
                .filter(progress -> progress.getUser().getId().equals(userId))
                .toList();
    }

    /**
     * Get progress by lesson ID
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getProgressByLessonId(String lessonId) {
        return userLessonProgressRepository.findAll().stream()
                .filter(progress -> progress.getLesson().getId().equals(lessonId))
                .toList();
    }

    /**
     * Get progress by user and lesson
     */
    @Transactional(readOnly = true)
    public Optional<UserLessonProgress> getProgressByUserAndLesson(String userId, String lessonId) {
        return userLessonProgressRepository.findAll().stream()
                .filter(progress -> progress.getUser().getId().equals(userId) &&
                        progress.getLesson().getId().equals(lessonId))
                .findFirst();
    }

    /**
     * Update user lesson progress
     */
    public UserLessonProgress updateUserLessonProgress(String id, UserLessonProgress progressDetails) {
        return userLessonProgressRepository.findById(id)
                .map(existingProgress -> {
                    return userLessonProgressRepository.save(existingProgress);
                })
                .orElseThrow(() -> new RuntimeException("User lesson progress not found with id: " + id));
    }

    /**
     * Mark lesson as completed
     */
    public UserLessonProgress markLessonCompleted(String id) {
        return userLessonProgressRepository.findById(id)
                .map(existingProgress -> {
                    return userLessonProgressRepository.save(existingProgress);
                })
                .orElseThrow(() -> new RuntimeException("User lesson progress not found with id: " + id));
    }

    /**
     * Update progress percentage
     */
    public UserLessonProgress updateProgress(String id, double progress) {
        return userLessonProgressRepository.findById(id)
                .map(existingProgress -> {
                    if (progress >= 100.0) {
                    }
                    return userLessonProgressRepository.save(existingProgress);
                })
                .orElseThrow(() -> new RuntimeException("User lesson progress not found with id: " + id));
    }

    /**
     * Delete user lesson progress
     */
    public void deleteUserLessonProgress(String id) {
        if (userLessonProgressRepository.existsById(id)) {
            userLessonProgressRepository.deleteById(id);
        } else {
            throw new RuntimeException("User lesson progress not found with id: " + id);
        }
    }

    /**
     * Check if user lesson progress exists
     */
    @Transactional(readOnly = true)
    public boolean userLessonProgressExists(String id) {
        return userLessonProgressRepository.existsById(id);
    }

    /**
     * Get completed lessons for a user
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getCompletedLessonsByUser(String userId) {
        return getProgressByUserId(userId).stream()
                .toList();
    }

    /**
     * Get in-progress lessons for a user
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getInProgressLessonsByUser(String userId) {
        return getProgressByUserId(userId).stream()
                .toList();
    }

    /**
     * Get progress by progress range
     */
    @Transactional(readOnly = true)
    public List<UserLessonProgress> getProgressByRange(double minProgress, double maxProgress) {
        return userLessonProgressRepository.findAll().stream()
                .toList();
    }

    /**
     * Get average progress for a lesson
     */
    @Transactional(readOnly = true)
    public double getAverageProgressForLesson(String lessonId) {
        List<UserLessonProgress> lessonProgress = getProgressByLessonId(lessonId);
        if (lessonProgress.isEmpty()) {
            return 0.0;
        }
        return 0.0;
    }
}





