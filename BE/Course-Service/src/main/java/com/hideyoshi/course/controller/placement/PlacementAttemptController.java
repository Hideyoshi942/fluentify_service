package com.hideyoshi.course.controller.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAttemptCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAttemptUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.placement.PlacementAttemptResponse;
import com.hideyoshi.course.service.placement.PlacementAttemptService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("placement-attempt")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementAttemptController {
    PlacementAttemptService placementAttemptService;

    @GetMapping("/my-placement-attempt")
    public ApiResponse<PlacementAttemptResponse> getMyPlacementAttempt() {
        return ApiResponse.<PlacementAttemptResponse>builder()
                .result(placementAttemptService.getMyPlacementAttempt())
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<PlacementAttemptResponse> createPlacementAttempt(@RequestBody PlacementAttemptCreationRequest placementAttemptCreationRequest) {
        return ApiResponse.<PlacementAttemptResponse>builder().result(placementAttemptService.createPlacementAttempt(placementAttemptCreationRequest)).build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<PlacementAttemptResponse> updatePlacementAttempt(@PathVariable String id, @RequestBody PlacementAttemptUpdateRequest placementAttemptUpdateRequest) {
        return ApiResponse.<PlacementAttemptResponse>builder().result(placementAttemptService.updatePlacementAttempt(id, placementAttemptUpdateRequest)).build();
    }
}
