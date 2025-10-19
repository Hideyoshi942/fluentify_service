package com.hideyoshi.speechvoiceservice.service;

import com.hideyoshi.speechvoiceservice.dto.request.SpeakingCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.SpeakingUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingResponse;
import com.hideyoshi.speechvoiceservice.entity.Speaking;
import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import com.hideyoshi.speechvoiceservice.entity.User;
import com.hideyoshi.speechvoiceservice.exception.AppException;
import com.hideyoshi.speechvoiceservice.exception.ErrorCode;
import com.hideyoshi.speechvoiceservice.mapper.SpeakingMapper;
import com.hideyoshi.speechvoiceservice.repository.SpeakingRepository;
import com.hideyoshi.speechvoiceservice.repository.SpeakingTurnRepository;
import com.hideyoshi.speechvoiceservice.repository.httpClient.IdentityClient;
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
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class SpeakingService {
    SpeakingRepository speakingRepository;
    SpeakingMapper speakingMapper;
    IdentityClient identityClient;
    SpeakingTurnRepository speakingTurnRepository;

    public Page<SpeakingResponse> getAllSpeakingForAdmin(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword.trim();
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Speaking> speakings = speakingRepository.findAllForAdmin(keyword, pageable);
        return speakings.map(speakingMapper::toSpeakingResponse);
    }

    public List<SpeakingResponse> getAllSpeakingForUser() {
        var userProfile = identityClient.getMyProfile();
        List<Speaking> speakings = speakingRepository.findAllByLevelAndTargetLanguage(userProfile.getResult().getProficiencyLevel(), userProfile.getResult().getTargetLanguage());
        return speakings.stream().map(speakingMapper::toSpeakingResponse).toList();
    }

    public SpeakingResponse createSpeaking(SpeakingCreationRequest speakingCreationRequest) {
        if (speakingRepository.existsByContextAndTheme(speakingCreationRequest.getContext(), speakingCreationRequest.getTheme())) {
            throw new AppException(ErrorCode.SPEAKING_ALREADY_EXISTS);
        }

        Speaking entity = speakingMapper.toSpeaking(speakingCreationRequest);
        entity.setUser(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build());
        Speaking saved  = speakingRepository.save(entity);
        return speakingMapper.toSpeakingResponse(saved);
    }

    public SpeakingResponse updateSpeaking(String id, SpeakingUpdateRequest speakingUpdateRequest) {
        Speaking speaking = speakingRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.SPEAKING_NOT_FOUND));
        speakingMapper.updateSpeakingFromSpeakingUpdateRequest(speaking, speakingUpdateRequest);
        return  speakingMapper.toSpeakingResponse(speakingRepository.save(speaking));
    }

    public Void deleteSpeaking(String id) {
        speakingRepository.deleteById(id);
        return null;
    }

    public SpeakingResponse getSpeakingByIdForUser(String id) {
        Speaking speaking = speakingRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.SPEAKING_NOT_FOUND));
        return speakingMapper.toSpeakingResponse(speaking);
    }

    public List<SpeakingHistoryResponse> getHistorySpeakingForUser(String speakingId) {
        List<SpeakingTurn> speakingTurns = speakingTurnRepository.findAllBySpeakingId(speakingId);
        return speakingTurns.stream().map(speakingMapper::toSpeakingHistoryResponse).toList();
    }

    public SpeakingHistoryResponse getSourceSpeakingForUser(String id) {
        SpeakingTurn speakingTurn = speakingTurnRepository.findById(id)
                .orElseThrow(() -> new AppException(ErrorCode.SPEAKING_TURN_NOT_FOUND));
        return speakingMapper.toSpeakingHistoryResponse(speakingTurn);
    }
}
