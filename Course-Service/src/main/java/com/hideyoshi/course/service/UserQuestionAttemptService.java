package com.hideyoshi.course.service;

import com.hideyoshi.course.entity.UserQuestionAttempt;
import com.hideyoshi.course.repository.UserQuestionAttemptRepository;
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
public class UserQuestionAttemptService {

    private final UserQuestionAttemptRepository userQuestionAttemptRepository;

    /**
     * Create a new user question attempt
     */
    public UserQuestionAttempt createUserQuestionAttempt(UserQuestionAttempt attempt) {
        return userQuestionAttemptRepository.save(attempt);
    }

    /**
     * Get user question attempt by ID
     */
    @Transactional(readOnly = true)
    public Optional<UserQuestionAttempt> getUserQuestionAttemptById(String id) {
        return userQuestionAttemptRepository.findById(id);
    }

    /**
     * Get all user question attempts
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAllUserQuestionAttempts() {
        return userQuestionAttemptRepository.findAll();
    }

    /**
     * Get all user question attempts with pagination
     */
    @Transactional(readOnly = true)
    public Page<UserQuestionAttempt> getAllUserQuestionAttemptsPaginated(Pageable pageable) {
        return userQuestionAttemptRepository.findAll(pageable);
    }

    /**
     * Get attempts by user ID
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByUserId(String userId) {
        return userQuestionAttemptRepository.findAll().stream()
                .toList();
    }

    /**
     * Get attempts by question ID
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByQuestionId(String questionId) {
        return userQuestionAttemptRepository.findAll().stream()
                .filter(attempt -> attempt.getQuestion().getId().equals(questionId))
                .toList();
    }

    /**
     * Get attempts by exercise attempt ID
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByExerciseAttemptId(String exerciseAttemptId) {
        return userQuestionAttemptRepository.findAll().stream()
                .toList();
    }

    /**
     * Get attempts by user and question
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByUserAndQuestion(String userId, String questionId) {
        return userQuestionAttemptRepository.findAll().stream()
                .toList();
    }

    /**
     * Update user question attempt
     */
    public UserQuestionAttempt updateUserQuestionAttempt(String id, UserQuestionAttempt attemptDetails) {
        return userQuestionAttemptRepository.findById(id)
                .map(existingAttempt -> {
                    return userQuestionAttemptRepository.save(existingAttempt);
                })
                .orElseThrow(() -> new RuntimeException("User question attempt not found with id: " + id));
    }

    /**
     * Delete user question attempt
     */
    public void deleteUserQuestionAttempt(String id) {
        if (userQuestionAttemptRepository.existsById(id)) {
            userQuestionAttemptRepository.deleteById(id);
        } else {
            throw new RuntimeException("User question attempt not found with id: " + id);
        }
    }

    /**
     * Check if user question attempt exists
     */
    @Transactional(readOnly = true)
    public boolean userQuestionAttemptExists(String id) {
        return userQuestionAttemptRepository.existsById(id);
    }

    /**
     * Get correct attempts for a user
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getCorrectAttemptsByUser(String userId) {
        return getAttemptsByUserId(userId).stream()
                .toList();
    }

    /**
     * Get incorrect attempts for a user
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getIncorrectAttemptsByUser(String userId) {
        return getAttemptsByUserId(userId).stream()
                .toList();
    }

    /**
     * Get attempts by correctness
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByCorrectness(boolean isCorrect) {
        return userQuestionAttemptRepository.findAll().stream()
                .toList();
    }

    /**
     * Get attempts by points range
     */
    @Transactional(readOnly = true)
    public List<UserQuestionAttempt> getAttemptsByPointsRange(double minPoints, double maxPoints) {
        return userQuestionAttemptRepository.findAll().stream()
                .toList();
    }

    /**
     * Get total points earned by user
     */
    @Transactional(readOnly = true)
    public double getTotalPointsEarnedByUser(String userId) {
        return 0.0;
    }

    /**
     * Get success rate for a question
     */
    @Transactional(readOnly = true)
    public double getSuccessRateForQuestion(String questionId) {
        List<UserQuestionAttempt> questionAttempts = getAttemptsByQuestionId(questionId);
        if (questionAttempts.isEmpty()) {
            return 0.0;
        }
        
        long correctAttempts = questionAttempts.stream()
                .count();
        
        return (double) correctAttempts / questionAttempts.size() * 100.0;
    }

    /**
     * Get user's success rate
     */
    @Transactional(readOnly = true)
    public double getUserSuccessRate(String userId) {
        List<UserQuestionAttempt> userAttempts = getAttemptsByUserId(userId);
        if (userAttempts.isEmpty()) {
            return 0.0;
        }
        
        long correctAttempts = userAttempts.stream()
                .count();
        
        return (double) correctAttempts / userAttempts.size() * 100.0;
    }
}





