package com.hideyoshi.course.service.placement;

import com.hideyoshi.course.dto.request.placement.PlacementAttemptCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementAttemptUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementAttemptResponse;
import com.hideyoshi.course.entity.placement.PlacementAttempt;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.placement.PlacementAttemptMapper;
import com.hideyoshi.course.repository.placement.PlacementAttemptRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementAttemptService {
    PlacementAttemptRepository placementAttemptRepository;
    PlacementAttemptMapper placementAttemptMapper;

    public PlacementAttemptResponse getMyPlacementAttempt() {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return placementAttemptMapper.toPlacementAttemptResponse(placementAttemptRepository.findByUser_Id(userId).orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_ATTEMPT_NOT_FOUND)));
    }

    @Transactional
    public PlacementAttemptResponse createPlacementAttempt(PlacementAttemptCreationRequest req) {
        // Tìm attempt theo user
        PlacementAttempt attempt = placementAttemptRepository
                .findByUser_Id(req.getUserId())
                .orElseGet(() ->
                        // Tạo mới nếu chưa có
                        placementAttemptMapper.toPlacementAttempt(req));

        PlacementAttempt saved = placementAttemptRepository.save(attempt);
        return placementAttemptMapper.toPlacementAttemptResponse(saved);
    }


    @Transactional
    public PlacementAttemptResponse updatePlacementAttempt(String id, PlacementAttemptUpdateRequest placementAttemptUpdateRequest) {
        PlacementAttempt placementAttempt = placementAttemptRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_ATTEMPT_NOT_FOUND));
        placementAttemptMapper.updatePlacementAttemptFromRequest(placementAttemptUpdateRequest, placementAttempt);
        return placementAttemptMapper.toPlacementAttemptResponse(placementAttemptRepository.save(placementAttempt));
    }
}
