package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.dto.request.UserExerciseAttemptCreationRequest;
import com.hideyoshi.course.dto.request.UserExerciseAttemptUpdateRequest;
import com.hideyoshi.course.dto.response.UserExerciseAttemptResponse;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.User;
import com.hideyoshi.course.entity.UserExerciseAttempt;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.UserExerciseAttemptMapper;
import com.hideyoshi.course.repository.UserExerciseAttemptRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserExerciseAttemptService {

    private final UserExerciseAttemptRepository userExerciseAttemptRepository;
    private final UserExerciseAttemptMapper userExerciseAttemptMapper;


    /**
     * Create a new user exercise attempt
     */
    public UserExerciseAttemptResponse createUserExerciseAttempt(UserExerciseAttemptCreationRequest attempt) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        UserExerciseAttempt userExerciseAttempt = userExerciseAttemptRepository
                .findByUser_IdAndExercise_Id(userId, attempt.getExerciseId())
                .orElseGet(() -> UserExerciseAttempt.builder()
                        .user(User.builder().id(userId).build())
                        .exercise(Exercise.builder().id(attempt.getExerciseId()).build())
                        .attemptNo(0)
                        .build()
                );
        int currentNo = userExerciseAttempt.getAttemptNo() == 0 ? 0 : userExerciseAttempt.getAttemptNo();
        userExerciseAttempt.setAttemptNo(currentNo + 1);
        userExerciseAttempt.setStatus(AttemptStatus.IN_PROGRESS);
        userExerciseAttempt.setStartedAt(LocalDateTime.now());

        UserExerciseAttempt saved = userExerciseAttemptRepository.save(userExerciseAttempt);
        return userExerciseAttemptMapper.toUserExerciseAttemptResponse(saved);
    }

    /**
     * Update user exercise attempt
     */
    public UserExerciseAttemptResponse updateUserExerciseAttempt(String id, UserExerciseAttemptUpdateRequest userExerciseAttemptUpdateRequest) {
        UserExerciseAttempt userExerciseAttempt = userExerciseAttemptRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_EXERCISE_ATTEMPT_NOT_FOUND));
        userExerciseAttempt.setSubmittedAt(userExerciseAttemptUpdateRequest.getSubmittedAt());
        userExerciseAttempt.setRawScore(userExerciseAttemptUpdateRequest.getRawScore());
        userExerciseAttempt.setStatus(AttemptStatus.SUBMITTED);
        userExerciseAttempt.setDurationSec(userExerciseAttemptUpdateRequest.getDurationSec());
        userExerciseAttemptRepository.save(userExerciseAttempt);
        return userExerciseAttemptMapper.toUserExerciseAttemptResponse(userExerciseAttempt);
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

}












