package com.hideyoshi.course.service.placement;

import com.hideyoshi.course.dto.request.placement.PlacementDetailCreationRequest;
import com.hideyoshi.course.dto.response.placement.PlacementDetailResponse;
import com.hideyoshi.course.entity.placement.PlacementDetail;
import com.hideyoshi.course.mapper.placement.PlacementDetailMapper;
import com.hideyoshi.course.repository.placement.PlacementDetailRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementDetailService {
    PlacementDetailRepository placementDetailRepository;
    PlacementDetailMapper placementDetailMapper;

    public List<PlacementDetailResponse> getMyPlacementDetail() {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        List<PlacementDetail> placementDetails = placementDetailRepository.findByAttempt_User_Id(userId);
        return placementDetails.stream().map(placementDetailMapper::toPlacementDetailResponse).toList();
    }

    public PlacementDetailResponse createPlacementDetail(PlacementDetailCreationRequest placementDetailCreationRequest) {
        PlacementDetail placementDetail = placementDetailMapper.toPlacementDetail(placementDetailCreationRequest);
        return placementDetailMapper.toPlacementDetailResponse(placementDetailRepository.save(placementDetail));
    }
}
