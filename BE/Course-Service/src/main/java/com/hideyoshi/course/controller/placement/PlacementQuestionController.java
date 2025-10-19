package com.hideyoshi.course.controller.placement;

import com.hideyoshi.course.dto.request.placement.PlacementQuestionCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementQuestionUpdateRequest;
import com.hideyoshi.course.dto.response.ApiResponse;
import com.hideyoshi.course.dto.response.placement.PlacementQuestionResponse;
import com.hideyoshi.course.service.placement.PlacementQuestionService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("placement-question")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementQuestionController {
    PlacementQuestionService placementQuestionService;

    @GetMapping
    public ApiResponse<List<PlacementQuestionResponse>> getAllPlacementQuestions() {
        return ApiResponse.<List<PlacementQuestionResponse>>builder()
                .result(placementQuestionService.getAllPlacementQuestions())
                .build();
    }

    @GetMapping("/admin")
    public ApiResponse<Page<PlacementQuestionResponse>> getAllPlacementQuestionsAdmin(
            @RequestParam String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<PlacementQuestionResponse>>builder()
                .result(placementQuestionService.getAllPlacementQuestionsAdmin(keyword, page, size, sort, direction))
                .build();
    }

    @GetMapping("/{id}")
    public ApiResponse<PlacementQuestionResponse> getPlacementQuestionById(@PathVariable String id) {
        return ApiResponse.<PlacementQuestionResponse>builder()
                .result(placementQuestionService.getPlacementQuestionById(id))
                .build();
    }

    @PostMapping(value = "/create", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<PlacementQuestionResponse> createPlacementQuestion(
            @RequestPart("data") PlacementQuestionCreationRequest placementQuestionCreationRequest,
            @RequestPart("file") MultipartFile file) throws IOException {
        return ApiResponse.<PlacementQuestionResponse>builder()
                .result(placementQuestionService.createPlacementQuestion(placementQuestionCreationRequest, file))
                .build();
    }

    @PutMapping("/update/{id}")
    public ApiResponse<PlacementQuestionResponse> updatePlacementQuestion(@PathVariable String id, @RequestPart("placementQuestionUpdateRequest") PlacementQuestionUpdateRequest placementQuestionUpdateRequest, @RequestPart("file") MultipartFile file) throws IOException {
        return ApiResponse.<PlacementQuestionResponse>builder().result(placementQuestionService.updatePlacementQuestion(id, placementQuestionUpdateRequest, file)).build();
    }

    @DeleteMapping("/delete/{id}")
    public ApiResponse<Boolean> deletePlacementQuestion(@PathVariable String id) {
        return ApiResponse.<Boolean>builder().result(placementQuestionService.deletePlacementQuestion(id)).build();
    }

    @DeleteMapping("/delete/all")
    public ApiResponse<Boolean> deleteAllPlacementQuestion() {
        return ApiResponse.<Boolean>builder().result(placementQuestionService.deleteAllPlacementQuestion()).build();
    }

    @PostMapping("/create/import")
    public ApiResponse<Integer> importPlacementQuestions(@RequestParam("file") MultipartFile file) {
        return ApiResponse.<Integer>builder()
                .result(placementQuestionService.importPlacementQuestions(file))
                .build();
    }
}
