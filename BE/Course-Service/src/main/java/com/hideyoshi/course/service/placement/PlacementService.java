package com.hideyoshi.course.service.placement;

import com.hideyoshi.course.constant.Language;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.constant.PlacementType;
import com.hideyoshi.course.dto.request.placement.PlacementCreationRequest;
import com.hideyoshi.course.dto.request.placement.PlacementUpdateRequest;
import com.hideyoshi.course.dto.response.placement.PlacementResponse;
import com.hideyoshi.course.entity.placement.Placement;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.placement.PlacementMapper;
import com.hideyoshi.course.repository.httpClient.IdentityClient;
import com.hideyoshi.course.repository.placement.PlacementRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PlacementService {
    PlacementRepository placementRepository;
    PlacementMapper placementMapper;
    IdentityClient identityClient;

    public Page<PlacementResponse> getAllPlacement(String keyword, int page, int size, String sort, String direction) {
          keyword = keyword != null ? keyword : "";
          Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
          Page<Placement> placements = placementRepository.findAllPlacement(keyword, pageable);
          return placements.map(placementMapper::toPlacementResponse);
    }


    public PlacementResponse getPlacementTest(String language) {
        Placement placement = placementRepository.pickOneRandomMySql(PlacementType.FIRST_TEST.name(), language).orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_NOT_FOUND));
        return placementMapper.toPlacementResponse(placement);
    }

    public PlacementResponse createPlacementTest(PlacementCreationRequest placementCreationRequest) {
        if (placementRepository.existsByTitle(placementCreationRequest.getTitle())) {
            throw new AppException(ErrorCode.PLACEMENT_ALREADY_EXISTS);
        }
        Placement placement = placementMapper.toPlacement(placementCreationRequest);
        return placementMapper.toPlacementResponse(placementRepository.save(placement));
    }

    public PlacementResponse updatePlacementTest(String id, PlacementUpdateRequest placementUpdateRequest) {
        Placement placement = placementRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_NOT_FOUND));
        placementMapper.updatePlacementFromRequest(placementUpdateRequest, placement);
        return placementMapper.toPlacementResponse(placementRepository.save(placement));
    }

    public Boolean deletePlacementTest(String id) {
        if (placementRepository.existsById(id)) {
            placementRepository.deleteById(id);
            return true;
        }
        return false;
    }

    public PlacementResponse getPlacementTestById(String id) {
        return placementMapper.toPlacementResponse(placementRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.PLACEMENT_NOT_FOUND)));
    }

    public List<PlacementResponse> getAllPlacementTest() {
        List<Placement> placements = placementRepository.findOnePerLanguage(PlacementType.FIRST_TEST);
        return placements.stream().map(placementMapper::toPlacementResponse).toList();
    }

    public List<PlacementResponse> getAllPlacementForUser() {
        var user = identityClient.getMyProfile();
        String language = user.getResult().getTargetLanguage();
        String level = user.getResult().getProficiencyLevel();
        Language languageEnum = Language.valueOf(language);
        LevelTag levelTagEnum = LevelTag.valueOf(level);
        List<Placement> placements = placementRepository.findByLanguageAndLevelTag(languageEnum, levelTagEnum);
        return placements.stream().map(placementMapper::toPlacementResponse).toList();
    }
}
