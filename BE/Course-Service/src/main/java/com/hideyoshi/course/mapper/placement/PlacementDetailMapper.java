package com.hideyoshi.course.mapper.placement;

import com.hideyoshi.course.dto.request.placement.PlacementDetailCreationRequest;
import com.hideyoshi.course.dto.response.placement.PlacementDetailResponse;
import com.hideyoshi.course.entity.placement.PlacementDetail;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface PlacementDetailMapper {

    @Mapping(target = "attemptId", source = "attempt.id")
    @Mapping(target = "placementQuestionId", source = "placementQuestion.id")
    @Mapping(target = "placementAnswerId", source = "placementAnswer.id")
    PlacementDetailResponse toPlacementDetailResponse(PlacementDetail placementDetail);

    @Mapping(target = "attempt.id", source = "attemptId")
    @Mapping(target = "placementQuestion.id", source = "placementQuestionId")
    @Mapping(target = "placementAnswer.id", source = "placementAnswerId")
    PlacementDetail toPlacementDetail(PlacementDetailCreationRequest placementDetailCreationRequest);
}
