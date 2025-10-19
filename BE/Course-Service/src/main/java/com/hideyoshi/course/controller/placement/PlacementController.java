package com.hideyoshi.course.controller.placement;

import com.hideyoshi.course.dto.request.placement.PlacementCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.placement.PlacementResponse;
import com.hideyoshi.course.service.placement.PlacementService;
import org.springframework.web.bind.annotation.RequestBody;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("placement")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementController {
    PlacementService placementService;

    @GetMapping("/all")
    public ApiResponse<Page<PlacementResponse>> getAllPlacement(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<PlacementResponse>>builder()
                .result(placementService.getAllPlacement(keyword, page, size, sort, direction))
                .build();
    }

    @GetMapping("/user")
    public ApiResponse<List<PlacementResponse>> getAllPlacementForUser() {
        return ApiResponse.<List<PlacementResponse>>builder()
                .result(placementService.getAllPlacementForUser())
                .build();
    }

    @GetMapping("/type-test")
    public ApiResponse<List<PlacementResponse>> getAllPlacementTest() {
        return ApiResponse.<List<PlacementResponse>>builder()
                .result(placementService.getAllPlacementTest())
                .build();
    }

    @GetMapping("/first-test")
    public ApiResponse<PlacementResponse> getPlacementTest(String language) {
        return ApiResponse.<PlacementResponse>builder()
                .result(placementService.getPlacementTest(language))
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<PlacementResponse> getPlacementTestById(@PathVariable String id) {
        return ApiResponse.<PlacementResponse>builder()
                .result(placementService.getPlacementTestById(id))
                .build();
    }

    @PostMapping("/create")
    public ApiResponse<PlacementResponse> createPlacementTest(@RequestBody PlacementCreationRequest placementCreationRequest) {
        return ApiResponse.<PlacementResponse>builder().result(placementService.createPlacementTest(placementCreationRequest)).build();

    }

    @PutMapping("/update/{id}")
    public ApiResponse<PlacementResponse> updatePlacementTest(@PathVariable String id, @RequestBody PlacementUpdateRequest placementUpdateRequest) {
        return ApiResponse.<PlacementResponse>builder().result(placementService.updatePlacementTest(id, placementUpdateRequest)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Boolean> deletePlacementTest(@PathVariable String id) {
        return ApiResponse.<Boolean>builder().result(placementService.deletePlacementTest(id)).build();
    }
}
