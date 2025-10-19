package com.hideyoshi.course.mapper.placement;

import com.hideyoshi.course.dto.request.placement.PlacementQuestionCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementQuestionResponse;
import com.hideyoshi.course.entity.placement.PlacementQuestion;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface PlacementQuestionMapper {
    @Mapping(target = "placement.id", source = "placementId")
    PlacementQuestion toPlacementQuestion(PlacementQuestionCreationRequest placementQuestionCreationRequest);

    @Mapping(target = "placementId", source = "placement.id")
    PlacementQuestionResponse toPlacementQuestionResponse(PlacementQuestion placementQuestion);

    void updatePlacementQuestionFromPlacementQuestionCreationRequest(@MappingTarget PlacementQuestion placementQuestion, PlacementQuestionUpdateRequest placementQuestionUpdateRequest);
}
