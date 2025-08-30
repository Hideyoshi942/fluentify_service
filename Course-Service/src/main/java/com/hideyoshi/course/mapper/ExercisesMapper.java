package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.ExerciseRequest;
import com.hideyoshi.course.dto.request.ExerciseUpdateRequest;
import com.hideyoshi.course.dto.response.ExerciseResponse;
import com.hideyoshi.course.entity.Exercises;
import org.mapstruct.Mapper;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface ExercisesMapper {

    ExerciseResponse toExerciseResponse(Exercises exercises);

    Exercises toExercise(ExerciseRequest exerciseRequest);

    void exerciseUpdateRequestToExercise(@MappingTarget ExerciseUpdateRequest exerciseUpdateRequest, Exercises exercise);
}
