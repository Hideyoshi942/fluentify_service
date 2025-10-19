package com.hideyoshi.aiassistantservice.service;

import com.hideyoshi.aiassistantservice.constant.MediaType;
import com.hideyoshi.aiassistantservice.dto.request.WritingCreateRequest;
import com.hideyoshi.aiassistantservice.dto.request.WritingUpdateRequest;
import com.hideyoshi.aiassistantservice.dto.response.WritingResponse;
import com.hideyoshi.aiassistantservice.dto.response.WritingTurnResponse;
import com.hideyoshi.aiassistantservice.entity.User;
import com.hideyoshi.aiassistantservice.entity.Writing;
import com.hideyoshi.aiassistantservice.entity.WritingTurn;
import com.hideyoshi.aiassistantservice.exception.AppException;
import com.hideyoshi.aiassistantservice.exception.ErrorCode;
import com.hideyoshi.aiassistantservice.mapper.WritingMapper;
import com.hideyoshi.aiassistantservice.repository.WritingRepository;
import com.hideyoshi.aiassistantservice.repository.WritingTurnRepository;
import com.hideyoshi.aiassistantservice.repository.httpClient.IdentityClient;
import com.hideyoshi.aiassistantservice.utils.File.FileService;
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

import java.io.IOException;
import java.util.List;

@Service
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class WritingService {

    WritingRepository writingRepository;
    WritingMapper writingMapper;
    FileService fileService;
    WritingTurnRepository writingTurnRepository;
    IdentityClient identityClient;

    public List<WritingResponse> getAllWriting() {
        var userProfile = identityClient.getMyProfile();
        List<Writing> writings = writingRepository.findAllByTargetLanguage(userProfile.getResult().getTargetLanguage());
        return writings.stream().map(writingMapper::toWritingResponse).toList();
    }


    public WritingResponse createWriting(WritingCreateRequest request) throws IOException {
        Writing writing = writingMapper.toWriting(request);
        if (request.getImage() != null) {
            var imageUrl = fileService.uploadFile(request.getImage(), MediaType.IMAGE);
            writing.setImageUrl(imageUrl.getUrl());
        }
        writing.setUser(User.builder().id(SecurityContextHolder.getContext().getAuthentication().getName()).build());
        Writing savedWriting = writingRepository.save(writing);
        return writingMapper.toWritingResponse(savedWriting);
    }

    public WritingResponse updateWriting(String id, WritingUpdateRequest request) throws IOException {
        Writing existingWriting = writingRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.WRITING_NOT_FOUND));
        writingMapper.updateWritingFromWritingUpdateRequest(existingWriting, request);
        if (request.getImage() != null) {
            var imageUrl = fileService.uploadFile(request.getImage(), MediaType.IMAGE);
            existingWriting.setImageUrl(imageUrl.getUrl());
        }
        Writing savedWriting = writingRepository.save(existingWriting);
        return writingMapper.toWritingResponse(savedWriting);
    }

    public Void deleteWriting(String id) {
        try {
            writingRepository.deleteById(id);
        } catch (Exception e) {
            throw new AppException(ErrorCode.WRITING_NOT_FOUND);
        }
        return null;
    }

    public WritingResponse getWritingById(String id) {
        return writingMapper.toWritingResponse(writingRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.WRITING_NOT_FOUND)));
    }

    public Page<WritingResponse> getAllWritingAdmin(String keyword, int page, int size, String sort, String direction) {
        keyword = (keyword == null ? "" : keyword.trim());
        Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.fromString(direction), sort));
        Page<Writing> writings = writingRepository.findAllForAdmin(keyword, pageable);
        return writings.map(writingMapper::toWritingResponse);
    }

    public List<WritingTurnResponse> getAllWritingTurn(String writingId) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        List<WritingTurn> writings = writingTurnRepository.findAllByUser_IdAndWriting_Id(userId, writingId);
        return writings.stream().map(writingMapper::toWritingTurnResponse).toList();
    }

    public WritingTurnResponse getWritingTurn(String id) {
        return writingMapper.toWritingTurnResponse(writingTurnRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.WRITING_TURN_NOT_FOUND)));
    }
}
