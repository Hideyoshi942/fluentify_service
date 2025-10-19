package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.UserQuestionAttemptUpdateRequest;
import com.hideyoshi.course.dto.request.UserQuestionAttemptCreationRequest;
import com.hideyoshi.course.dto.response.UserQuestionAttemptResponse;
import com.hideyoshi.course.entity.UserQuestionAttempt;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.UserQuestionAttemptMapper;
import com.hideyoshi.course.repository.UserQuestionAttemptRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserQuestionAttemptService {

    private final UserQuestionAttemptRepository userQuestionAttemptRepository;
    private final UserQuestionAttemptMapper userQuestionAttemptMapper;

    /**
     * Create a new user question attempt
     */
    public UserQuestionAttemptResponse createUserQuestionAttempt(UserQuestionAttemptCreationRequest attempt) {
        UserQuestionAttempt userQuestionAttempt = userQuestionAttemptMapper.toUserQuestionAttempt(attempt);
        return userQuestionAttemptMapper.toUserQuestionAttemptResponse(userQuestionAttemptRepository.save(userQuestionAttempt));
    }

    /**
     * Update user question attempt
     */
    public UserQuestionAttemptResponse updateUserQuestionAttempt(String id, UserQuestionAttemptUpdateRequest attemptDetails) {
        UserQuestionAttempt userQuestionAttempt = userQuestionAttemptRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_QUESTION_ATTEMPT_NOT_FOUND));
        userQuestionAttemptMapper.updateUserQuestionAttemptFromRequest(attemptDetails, userQuestionAttempt);
        return userQuestionAttemptMapper.toUserQuestionAttemptResponse(userQuestionAttemptRepository.save(userQuestionAttempt));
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
}












