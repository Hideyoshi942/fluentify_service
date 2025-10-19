package com.hideyoshi.course.mapper.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAnswerCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementAnswerResponse;
import com.hideyoshi.course.entity.placement.PlacementAnswer;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface PlacementAnswerMapper {
    @Mapping(target = "question.id", source = "questionId")
    PlacementAnswer toPlacementAnswer(PlacementAnswerCreationRequest placementAnswerCreationRequest);

    @Mapping(target = "questionId", source = "question.id")
    PlacementAnswerResponse toPlacementAnswerResponse(PlacementAnswer placementAnswerMapper);

    void updatePlacementAnswerFromPlacementAnswerCreationRequest(@MappingTarget PlacementAnswer placementAnswer, PlacementAnswerUpdateRequest placementAnswerUpdateRequest);
}
