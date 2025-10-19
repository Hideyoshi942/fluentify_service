package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.UserExerciseResultCreationRequest;
import com.hideyoshi.course.dto.request.UserExerciseResultUpdateRequest;
import com.hideyoshi.course.dto.response.UserExerciseResultResponse;
import com.hideyoshi.course.entity.Exercise;
import com.hideyoshi.course.entity.User;
import com.hideyoshi.course.entity.UserExerciseAttempt;
import com.hideyoshi.course.entity.UserExerciseResult;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.UserExerciseResultMapper;
import com.hideyoshi.course.repository.UserExerciseResultRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
public class UserExerciseResultService {

    private final UserExerciseResultRepository userExerciseResultRepository;
    private final UserExerciseResultMapper userExerciseResultMapper;

    /**
     * Create a new user exercise result
     */
    public UserExerciseResultResponse createUserExerciseResult(UserExerciseResultCreationRequest result) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        UserExerciseResult userExerciseResult = userExerciseResultRepository.findByLastAttempt_Id(result.getLastAttemptId())
                .orElseGet(() -> UserExerciseResult.builder()
                .user(User.builder().id(userId).build())
                .exercise(Exercise.builder().id(result.getExerciseId()).build())
                .attemptsCount(0)
                .build()
        );
        // Update các field
        userExerciseResult.setUser(User.builder().id(userId).build());
        userExerciseResult.setExercise(Exercise.builder().id(result.getExerciseId()).build());
        userExerciseResult.setBestScore(result.getScore());
        userExerciseResult.setLastAttempt(UserExerciseAttempt.builder().id(result.getLastAttemptId()).build());
        userExerciseResult.setFeedBackText(result.getFeedBackText());
        userExerciseResult.setSubmittedAt(result.getSubmittedAt());
        userExerciseResult.setAttemptsCount(userExerciseResult.getAttemptsCount() + 1);

        // Lưu lại
        UserExerciseResult saved = userExerciseResultRepository.save(userExerciseResult);
        return userExerciseResultMapper.toUserExerciseResultResponse(saved);
    }

    /**
     * Update user exercise result
     */
    public UserExerciseResultResponse updateUserExerciseResult(String id, UserExerciseResultUpdateRequest resultDetails) {
        UserExerciseResult userExerciseResult = userExerciseResultRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_EXERCISE_RESULT_NOT_FOUND));
        userExerciseResultMapper.updateUserExerciseResultFromUserExerciseResultUpdateRequest(userExerciseResult, resultDetails);
        return userExerciseResultMapper.toUserExerciseResultResponse(userExerciseResultRepository.save(userExerciseResult));
    }

    /**
     * Delete user exercise result
     */
    public void deleteUserExerciseResult(String id) {
        if (userExerciseResultRepository.existsById(id)) {
            userExerciseResultRepository.deleteById(id);
        } else {
            throw new RuntimeException("User exercise result not found with id: " + id);
        }
    }

    public List<UserExerciseResultResponse> getUserExerciseResults() {
        var userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return userExerciseResultRepository.findByUser_Id(userId).stream().map(userExerciseResultMapper::toUserExerciseResultResponse).toList();
    }
}











