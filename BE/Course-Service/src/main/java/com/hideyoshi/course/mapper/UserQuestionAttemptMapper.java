package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.UserQuestionAttemptUpdateRequest;
import com.hideyoshi.course.dto.request.UserQuestionAttemptCreationRequest;
import com.hideyoshi.course.dto.response.UserQuestionAttemptResponse;
import com.hideyoshi.course.entity.UserQuestionAttempt;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface UserQuestionAttemptMapper {
    @Mapping(target = "attemptId", source = "attempt.id")
    @Mapping(target = "questionId", source = "question.id")
    UserQuestionAttemptResponse toUserQuestionAttemptResponse(UserQuestionAttempt userQuestionAttempt);

    @Mapping(target = "attempt.id", source = "attemptId")
    @Mapping(target = "question.id", source = "questionId")
    UserQuestionAttempt toUserQuestionAttempt(UserQuestionAttemptCreationRequest userQuestionAttemptCreationRequest);

    void updateUserQuestionAttemptFromRequest(UserQuestionAttemptUpdateRequest attemptDetails, @MappingTarget UserQuestionAttempt userQuestionAttempt);
}
