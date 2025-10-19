package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.ExerciseAnswerCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseAnswerResponse;
import com.hideyoshi.course.entity.ExerciseAnswer;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface ExerciseAnswerMapper {
    @Mapping(target = "questionId", source = "question.id")
    ExerciseAnswerResponse toExerciseAnswerResponse(ExerciseAnswer exerciseAnswer);

    @Mapping(target = "question.id", source = "questionId")
    ExerciseAnswer toExerciseAnswer(ExerciseAnswerCreationRequest exerciseAnswerCreationRequest);

    void updateExerciseAnswerFromRequest(ExerciseAnswerUpdateRequest request, @MappingTarget ExerciseAnswer exerciseAnswer);
}
