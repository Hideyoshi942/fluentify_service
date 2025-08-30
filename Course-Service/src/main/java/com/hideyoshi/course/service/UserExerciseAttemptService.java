package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.UserExerciseAttempt;
import com.hideyoshi.course.repository.UserExerciseAttemptRepository;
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
public class UserExerciseAttemptService {

    private final UserExerciseAttemptRepository userExerciseAttemptRepository;

    /**
     * Create a new user exercise attempt
     */
    public UserExerciseAttempt createUserExerciseAttempt(UserExerciseAttempt attempt) {
        attempt.setStartedAt(LocalDateTime.now());
        return userExerciseAttemptRepository.save(attempt);
    }

    /**
     * Get user exercise attempt by ID
     */
    @Transactional(readOnly = true)
    public Optional<UserExerciseAttempt> getUserExerciseAttemptById(String id) {
        return userExerciseAttemptRepository.findById(id);
    }

    /**
     * Get all user exercise attempts
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getAllUserExerciseAttempts() {
        return userExerciseAttemptRepository.findAll();
    }

    /**
     * Get all user exercise attempts with pagination
     */
    @Transactional(readOnly = true)
    public Page<UserExerciseAttempt> getAllUserExerciseAttemptsPaginated(Pageable pageable) {
        return userExerciseAttemptRepository.findAll(pageable);
    }

    /**
     * Get attempts by user ID
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getAttemptsByUserId(String userId) {
        return userExerciseAttemptRepository.findAll().stream()
                .filter(attempt -> attempt.getUser().getId().equals(userId))
                .toList();
    }

    /**
     * Get attempts by exercise ID
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getAttemptsByExerciseId(String exerciseId) {
        return userExerciseAttemptRepository.findAll().stream()
                .filter(attempt -> attempt.getExercise().getId().equals(exerciseId))
                .toList();
    }

    /**
     * Get attempts by user and exercise
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getAttemptsByUserAndExercise(String userId, String exerciseId) {
        return userExerciseAttemptRepository.findAll().stream()
                .filter(attempt -> attempt.getUser().getId().equals(userId) &&
                        attempt.getExercise().getId().equals(exerciseId))
                .toList();
    }

    /**
     * Update user exercise attempt
     */
    public UserExerciseAttempt updateUserExerciseAttempt(String id, UserExerciseAttempt attemptDetails) {
        return userExerciseAttemptRepository.findById(id)
                .map(existingAttempt -> {
                    existingAttempt.setStatus(attemptDetails.getStatus());
                    return userExerciseAttemptRepository.save(existingAttempt);
                })
                .orElseThrow(() -> new RuntimeException("User exercise attempt not found with id: " + id));
    }

    /**
     * Complete exercise attempt
     */
    public UserExerciseAttempt completeExerciseAttempt(String id, double score) {
        return userExerciseAttemptRepository.findById(id)
                .map(existingAttempt -> {
                    return userExerciseAttemptRepository.save(existingAttempt);
                })
                .orElseThrow(() -> new RuntimeException("User exercise attempt not found with id: " + id));
    }

    /**
     * Delete user exercise attempt
     */
    public void deleteUserExerciseAttempt(String id) {
        if (userExerciseAttemptRepository.existsById(id)) {
            userExerciseAttemptRepository.deleteById(id);
        } else {
            throw new RuntimeException("User exercise attempt not found with id: " + id);
        }
    }

    /**
     * Check if user exercise attempt exists
     */
    @Transactional(readOnly = true)
    public boolean userExerciseAttemptExists(String id) {
        return userExerciseAttemptRepository.existsById(id);
    }

    /**
     * Get completed attempts for a user
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getCompletedAttemptsByUser(String userId) {
        return getAttemptsByUserId(userId).stream()
                .filter(attempt -> "COMPLETED".equals(attempt.getStatus()))
                .toList();
    }

    /**
     * Get in-progress attempts for a user
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getInProgressAttemptsByUser(String userId) {
        return getAttemptsByUserId(userId).stream()
                .filter(attempt -> "IN_PROGRESS".equals(attempt.getStatus()))
                .toList();
    }

    /**
     * Get attempts by score range
     */
    @Transactional(readOnly = true)
    public List<UserExerciseAttempt> getAttemptsByScoreRange(double minScore, double maxScore) {
        return null;
    }

    /**
     * Get best attempt for user and exercise
     */
    @Transactional(readOnly = true)
    public Optional<UserExerciseAttempt> getBestAttemptByUserAndExercise(String userId, String exerciseId) {
        return null;

    }

    /**
     * Get average score for an exercise
     */
    @Transactional(readOnly = true)
    public double getAverageScoreForExercise(String exerciseId) {
        List<UserExerciseAttempt> exerciseAttempts = getAttemptsByExerciseId(exerciseId).stream()
                .filter(attempt -> "COMPLETED".equals(attempt.getStatus()))
                .toList();
        
        if (exerciseAttempts.isEmpty()) {
            return 0.0;
        }

        return 0.0;
    }

    /**
     * Get attempt count for user and exercise
     */
    @Transactional(readOnly = true)
    public long getAttemptCountByUserAndExercise(String userId, String exerciseId) {
        return getAttemptsByUserAndExercise(userId, exerciseId).size();
    }
}





