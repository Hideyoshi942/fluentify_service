package com.hideyoshi.course.mapper.placement;

import com.hideyoshi.course.dto.request.placement.PlacementCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementResponse;
import com.hideyoshi.course.entity.placement.Placement;
import org.mapstruct.Mapper;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface PlacementMapper {
    Placement toPlacement(PlacementCreationRequest placementCreationRequest);

    PlacementResponse toPlacementResponse(Placement placement);

    void updatePlacementFromRequest(PlacementUpdateRequest placementUpdateRequest, @MappingTarget Placement placement);
}
