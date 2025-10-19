package com.hideyoshi.course.controller.placement;

import com.hideyoshi.course.dto.request.placement.PlacementDetailCreationRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.placement.PlacementDetailResponse;
import com.hideyoshi.course.service.placement.PlacementDetailService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("placement-detail")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementDetailController {
    PlacementDetailService placementDetailService;

    @GetMapping("/my-placement-detail")
    public ApiResponse<List<PlacementDetailResponse>> getMyPlacementDetail() {
        return ApiResponse.<List<PlacementDetailResponse>>builder()
                .result(placementDetailService.getMyPlacementDetail())
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<PlacementDetailResponse> createPlacementDetail(@RequestBody PlacementDetailCreationRequest placementDetailCreationRequest) {
        return ApiResponse.<PlacementDetailResponse>builder().result(placementDetailService.createPlacementDetail(placementDetailCreationRequest)).build();
    }
}
