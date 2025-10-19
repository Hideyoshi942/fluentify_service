package com.hideyoshi.speechvoiceservice.service;

import com.hideyoshi.speechvoiceservice.dto.request.PronounceCreationRequest;
import com.hideyoshi.speechvoiceservice.dto.request.PronounceUpdateRequest;
import com.hideyoshi.speechvoiceservice.dto.response.PronounceResponse;
import com.hideyoshi.speechvoiceservice.dto.response.SpeakingHistoryResponse;
import com.hideyoshi.speechvoiceservice.entity.Pronounce;
import com.hideyoshi.speechvoiceservice.entity.SpeakingTurn;
import com.hideyoshi.speechvoiceservice.entity.User;
import com.hideyoshi.speechvoiceservice.exception.AppException;
import com.hideyoshi.speechvoiceservice.exception.ErrorCode;
import com.hideyoshi.speechvoiceservice.mapper.PronounceMapper;
import com.hideyoshi.speechvoiceservice.repository.PronounceRepository;
import com.hideyoshi.speechvoiceservice.repository.SpeakingTurnRepository;
import com.hideyoshi.speechvoiceservice.repository.httpClient.IdentityClient;
import com.hideyoshi.speechvoiceservice.utils.File.FileService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PronounceService {
    PronounceRepository pronounceRepository;
    PronounceMapper pronounceMapper;
    FileService fileService;
    IdentityClient identityClient;
    SpeakingTurnRepository speakingTurnRepository;

    public Page<PronounceResponse> getAllPronounceAdmin(String keyword, int page, int size, String sort, String direction) {
        keyword = (keyword == null ? "" : keyword.trim());
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Pronounce> pronounces = pronounceRepository.findAllForAdmin(keyword, pageable);
        return pronounces.map(pronounceMapper::toPronounceResponse);
    }

    public List<PronounceResponse> getAllPronounceForUser() {
        var profile = identityClient.getMyProfile();

        List<Pronounce> pronounces = pronounceRepository.findAllByLanguageAndLevel(profile.getResult().getTargetLanguage(), profile.getResult().getProficiencyLevel());
        return pronounces.stream().map(pronounceMapper::toPronounceResponse).toList();
    }

    public PronounceResponse createPronounce(PronounceCreationRequest pronounceCreationRequest) throws IOException {
        if (pronounceRepository.existsByText(pronounceCreationRequest.getText())) {
            throw new AppException(ErrorCode.PRONOUNCE_EXISTS);
        }
        Pronounce pronounce = pronounceMapper.toPronounce(pronounceCreationRequest);
        if (pronounceCreationRequest.getMedia() != null && pronounceCreationRequest.getMediaType() != null && StringUtils.isNotBlank(pronounceCreationRequest.getMediaType())) {
            var mediaUrl = fileService.uploadFile(pronounceCreationRequest.getMedia(), pronounceCreationRequest.getMediaType());
            pronounce.setMediaUrl(mediaUrl.getUrl());
        }
        pronounce.setUser(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build());
        Pronounce saved = pronounceRepository.save(pronounce);
        return pronounceMapper.toPronounceResponse(saved);
    }

    public PronounceResponse updatePronounce(String id, PronounceUpdateRequest pronounceUpdateRequest) throws IOException {
        Pronounce pronounce = pronounceRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.PRONOUNCE_NOT_FOUND));
        pronounceMapper.updatePronounceFromRequest(pronounceUpdateRequest, pronounce);
        if (pronounceUpdateRequest.getMedia() != null && pronounceUpdateRequest.getMediaType() != null && StringUtils.isNotBlank(pronounceUpdateRequest.getMediaType())) {
            var mediaUrl = fileService.uploadFile(pronounceUpdateRequest.getMedia(), pronounceUpdateRequest.getMediaType());
            pronounce.setMediaUrl(mediaUrl.getUrl());
        }
        return pronounceMapper.toPronounceResponse(pronounceRepository.save(pronounce));
    }

    public Boolean deletePronounce(String id) {
        if (pronounceRepository.existsById(id)) {
            pronounceRepository.deleteById(id);
            return true;
        }
        return false;
    }

    public PronounceResponse getPronounceById(String id) {
        return pronounceMapper.toPronounceResponse(pronounceRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.PRONOUNCE_NOT_FOUND)));
    }

    public List<SpeakingHistoryResponse> getHistoryPronounceForUser(String speakingId) {
        List<SpeakingTurn> speakingTurn = speakingTurnRepository.findBySpeakingId(speakingId);
        return speakingTurn.stream().map(pronounceMapper::toSpeakingHistoryResponse).toList();
    }

    public SpeakingHistoryResponse getSourcePronounceForUser(String id) {
        SpeakingTurn speakingTurn = speakingTurnRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.SPEAKING_TURN_NOT_FOUND));
        return pronounceMapper.toSpeakingHistoryResponse(speakingTurn);
    }
}
