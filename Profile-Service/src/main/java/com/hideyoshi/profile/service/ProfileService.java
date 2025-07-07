package com.hideyoshi.profile.service;

import com.hideyoshi.profile.dto.request.ProfileCreationRequest;
import com.hideyoshi.profile.dto.request.UpdateProfileRequest;
import com.hideyoshi.profile.dto.response.ProfileResponse;
import com.hideyoshi.profile.entity.UserProfile;
import com.hideyoshi.profile.exception.AppException;
import com.hideyoshi.profile.exception.ErrorCode;
import com.hideyoshi.profile.mapper.ProfileMapper;
import com.hideyoshi.profile.repository.ProfileRepository;
import com.hideyoshi.profile.repository.httpclient.FileClient;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
public class ProfileService {
    ProfileRepository profileRepository;

    ProfileMapper profileMapper;

    FileClient fileClient;

    public ProfileResponse createProfile(ProfileCreationRequest request) {
        UserProfile userProfile = profileMapper.toUserProfile(request);
        userProfile = profileRepository.save(userProfile);

        return profileMapper.toUserProfileResponse(userProfile);
    }

    public ProfileResponse getByUserId(String userId) {
        UserProfile userProfile = profileRepository
                .findByUserId(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        return profileMapper.toUserProfileResponse(userProfile);
    }

    public ProfileResponse getProfile(String id) {
        UserProfile userProfile =
                profileRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        return profileMapper.toUserProfileResponse(userProfile);
    }

    @PreAuthorize("hasRole('ADMIN')")
    public List<ProfileResponse> getAllProfiles() {
        var profiles = profileRepository.findAll();

        return profiles.stream().map(profileMapper::toUserProfileResponse).toList();
    }

    public ProfileResponse getMyProfile() {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        String userId = authentication.getName();

        var profile = profileRepository
                .findByUserId(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        return profileMapper.toUserProfileResponse(profile);
    }

    public ProfileResponse updateMyProfile(UpdateProfileRequest request) {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        String userId = authentication.getName();

        var profile = profileRepository
                .findByUserId(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        profileMapper.update(profile, request);

        return profileMapper.toUserProfileResponse(profileRepository.save(profile));
    }

    public ProfileResponse updateAvatar(MultipartFile file) {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        String userId = authentication.getName();

        var profile = profileRepository
                .findByUserId(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        var response = fileClient.uploadMedia(file);

        profile.setAvatarUrl(response.getResult().getUrl());

        return profileMapper.toUserProfileResponse(profileRepository.save(profile));
    }
}
