package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.response.UserExerciseAttemptResponse;
import com.hideyoshi.course.entity.UserExerciseAttempt;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface UserExerciseAttemptMapper {
    @Mapping(target = "userId", source = "user.id")
    @Mapping(target = "exerciseId", source = "exercise.id")
    UserExerciseAttemptResponse toUserExerciseAttemptResponse(UserExerciseAttempt userExerciseAttempt);
}
