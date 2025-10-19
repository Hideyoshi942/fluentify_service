package com.hideyoshi.course.controller.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAnswerCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAnswerUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.placement.PlacementAnswerResponse;
import com.hideyoshi.course.service.placement.PlacementAnswerService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("placement-answer")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementAnswerController {
    PlacementAnswerService placementAnswerService;

    @GetMapping("/question/{placementQuestionId}")
    public ApiResponse<List<PlacementAnswerResponse>> getPlacementAnswerByPlacementQuestionId(@PathVariable String placementQuestionId) {
        return ApiResponse.<List<PlacementAnswerResponse>>builder().result(placementAnswerService.getPlacementAnswerByPlacementQuestionId(placementQuestionId)).build();
    }

    @PostMapping("/create")
    public ApiResponse<PlacementAnswerResponse> createPlacementAnswer(@RequestBody PlacementAnswerCreationRequest placementAnswerCreationRequest) {
        return ApiResponse.<PlacementAnswerResponse>builder().result(placementAnswerService.createPlacementAnswer(placementAnswerCreationRequest)).build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<PlacementAnswerResponse> updatePlacementAnswer(@PathVariable String id, @RequestBody PlacementAnswerUpdateRequest placementAnswerUpdateRequest) {
        return ApiResponse.<PlacementAnswerResponse>builder().result(placementAnswerService.updatePlacementAnswer(id, placementAnswerUpdateRequest)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Boolean> deletePlacementAnswer(@PathVariable String id) {
        return ApiResponse.<Boolean>builder().result(placementAnswerService.deletePlacementAnswer(id)).build();
    }

    @DeleteMapping("/delete/all/{id}")
    public ApiResponse<Boolean> deleteAllPlacementAnswer(@PathVariable String id) {
        return ApiResponse.<Boolean>builder().result(placementAnswerService.deleteAllPlacementAnswer(id)).build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importAnswers(@RequestParam("file") MultipartFile file, String placementQuestionId) {
        return ApiResponse.<Integer>builder()
                .result(placementAnswerService.importAnswers(file, placementQuestionId))
                .build();
    }
}
