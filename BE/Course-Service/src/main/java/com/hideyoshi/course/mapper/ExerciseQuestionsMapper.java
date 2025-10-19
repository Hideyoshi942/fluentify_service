package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.ExerciseQuestionCreateRequest;
import com.hideyoshi.course.dto.request.ExerciseQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseQuestionResponse;
import com.hideyoshi.course.entity.ExerciseQuestion;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface ExerciseQuestionsMapper {
    @Mapping(target = "exerciseId", source = "exercise.id")
    ExerciseQuestionResponse toExerciseQuestionResponse(ExerciseQuestion exerciseQuestion);

    @Mapping(target = "exercise.id", source = "exerciseId")
    ExerciseQuestion toExerciseQuestions(ExerciseQuestionCreateRequest exerciseQuestionRequest);

    void updateExerciseQuestionsFromRequest(ExerciseQuestionUpdateRequest exerciseQuestionRequest, @MappingTarget ExerciseQuestion exerciseQuestion);
}
