package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.ExerciseCreationRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.entity.Exercise;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface ExerciseMapper {

    @Mapping(target = "lessonId", source = "lesson.id")
    ExerciseResponse toExerciseResponse(Exercise exercise);

    @Mapping(target = "lesson.id", source = "lessonId")
    Exercise toExercise(ExerciseCreationRequest exerciseCreationRequest);

    void exerciseUpdateRequestToExercise(ExerciseUpdateRequest exerciseUpdateRequest, @MappingTarget Exercise exercise);
}
