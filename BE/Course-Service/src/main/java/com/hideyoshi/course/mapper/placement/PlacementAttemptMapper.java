package com.hideyoshi.course.mapper.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAttemptCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAttemptUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementAttemptResponse;
import com.hideyoshi.course.entity.placement.PlacementAttempt;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface PlacementAttemptMapper {
    @Mapping(target = "user.id", source = "userId")
    PlacementAttempt toPlacementAttempt(PlacementAttemptCreationRequest placementAttemptCreationRequest);

    @Mapping(target = "userId", source = "user.id")
    PlacementAttemptResponse toPlacementAttemptResponse(PlacementAttempt placementAttempt);

    void updatePlacementAttemptFromPlacementAttemptCreationRequest(@MappingTarget PlacementAttempt placementAttempt, PlacementAttemptUpdateRequest placementAttemptUpdateRequest);

    void updatePlacementAttemptFromRequest(PlacementAttemptUpdateRequest placementAttemptUpdateRequest, @MappingTarget PlacementAttempt placementAttempt);
}
