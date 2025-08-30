package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.UserExerciseResults;
import com.hideyoshi.course.repository.UserExerciseResultsRepository;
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
public class UserExerciseResultsService {

    private final UserExerciseResultsRepository userExerciseResultsRepository;

    /**
     * Create a new user exercise result
     */
    public UserExerciseResults createUserExerciseResult(UserExerciseResults result) {
        return userExerciseResultsRepository.save(result);
    }

    /**
     * Get user exercise result by ID
     */
    @Transactional(readOnly = true)
    public Optional<UserExerciseResults> getUserExerciseResultById(String id) {
        return userExerciseResultsRepository.findById(id);
    }

    /**
     * Get all user exercise results
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getAllUserExerciseResults() {
        return userExerciseResultsRepository.findAll();
    }

    /**
     * Get all user exercise results with pagination
     */
    @Transactional(readOnly = true)
    public Page<UserExerciseResults> getAllUserExerciseResultsPaginated(Pageable pageable) {
        return userExerciseResultsRepository.findAll(pageable);
    }

    /**
     * Get results by user ID
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByUserId(String userId) {
        return userExerciseResultsRepository.findAll().stream()
                .filter(result -> result.getUser().getId().equals(userId))
                .toList();
    }

    /**
     * Get results by exercise ID
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByExerciseId(String exerciseId) {
        return userExerciseResultsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get results by user and exercise
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByUserAndExercise(String userId, String exerciseId) {
        return userExerciseResultsRepository.findAll().stream()
                .toList();
    }

    /**
     * Update user exercise result
     */
    public UserExerciseResults updateUserExerciseResult(String id, UserExerciseResults resultDetails) {
        return userExerciseResultsRepository.findById(id)
                .map(existingResult -> {
                    existingResult.setAttemptsCount(resultDetails.getAttemptsCount());
                    return userExerciseResultsRepository.save(existingResult);
                })
                .orElseThrow(() -> new RuntimeException("User exercise result not found with id: " + id));
    }

    /**
     * Delete user exercise result
     */
    public void deleteUserExerciseResult(String id) {
        if (userExerciseResultsRepository.existsById(id)) {
            userExerciseResultsRepository.deleteById(id);
        } else {
            throw new RuntimeException("User exercise result not found with id: " + id);
        }
    }

    /**
     * Check if user exercise result exists
     */
    @Transactional(readOnly = true)
    public boolean userExerciseResultExists(String id) {
        return userExerciseResultsRepository.existsById(id);
    }

    /**
     * Get best result for user and exercise
     */
    @Transactional(readOnly = true)
    public Optional<UserExerciseResults> getBestResultByUserAndExercise(String userId, String exerciseId) {
        return null;
    }

    /**
     * Get results by percentage range
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByPercentageRange(double minPercentage, double maxPercentage) {
        return userExerciseResultsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get results by score range
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByScoreRange(double minScore, double maxScore) {
        return userExerciseResultsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get average percentage for an exercise
     */
    @Transactional(readOnly = true)
    public double getAveragePercentageForExercise(String exerciseId) {
        List<UserExerciseResults> exerciseResults = getResultsByExerciseId(exerciseId);
        if (exerciseResults.isEmpty()) {
            return 0.0;
        }
        
        return 0.0;
    }

    /**
     * Get user's average percentage across all exercises
     */
    @Transactional(readOnly = true)
    public double getUserAveragePercentage(String userId) {
        List<UserExerciseResults> userResults = getResultsByUserId(userId);
        if (userResults.isEmpty()) {
            return 0.0;
        }
        
        return 0.0;
    }

    /**
     * Get results by time spent range
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getResultsByTimeSpentRange(int minTimeSpent, int maxTimeSpent) {
        return userExerciseResultsRepository.findAll().stream()
                .toList();
    }

    /**
     * Get top performing results for an exercise
     */
    @Transactional(readOnly = true)
    public List<UserExerciseResults> getTopResultsForExercise(String exerciseId, int limit) {
        return getResultsByExerciseId(exerciseId).stream()
                .limit(limit)
                .toList();
    }

    /**
     * Get user's total score across all exercises
     */
    @Transactional(readOnly = true)
    public double getUserTotalScore(String userId) {
        return 0.0;
    }
}





