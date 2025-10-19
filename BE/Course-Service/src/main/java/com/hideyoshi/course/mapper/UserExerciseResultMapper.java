package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.UserExerciseResultCreationRequest;
import com.hideyoshi.course.dto.request.UserExerciseResultUpdateRequest;
import com.hideyoshi.course.dto.response.UserExerciseResultResponse;
import com.hideyoshi.course.entity.UserExerciseResult;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface UserExerciseResultMapper {
    
    @Mapping(target = "exerciseId", source = "exercise.id")
    @Mapping(target = "userId", source = "user.id")
    @Mapping(target = "lastAttemptId", source = "lastAttempt.id")
    UserExerciseResultResponse toUserExerciseResultResponse(UserExerciseResult userExerciseResult);
    
    @Mapping(target = "exercise.id", source = "exerciseId")
    @Mapping(target = "lastAttempt.id", source = "lastAttemptId")
    UserExerciseResult toUserExerciseResult(UserExerciseResultCreationRequest userExerciseResultResponse);

    void updateUserExerciseResultFromUserExerciseResultUpdateRequest(@MappingTarget UserExerciseResult userExerciseResult, UserExerciseResultUpdateRequest resultDetails);
}
