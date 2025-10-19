package com.hideyoshi.identity.service.user;

import com.hideyoshi.identity.Utils.File.FileService;
import com.hideyoshi.identity.constant.AccountStatus;
import com.hideyoshi.identity.constant.PredefinedRole;
import com.hideyoshi.identity.dto.request.user.UpdateUserProfileRequest;
import com.hideyoshi.identity.dto.request.user.UserProfileRequest;
import com.hideyoshi.identity.dto.response.user.UpdateAvatarProfileResponse;
import com.hideyoshi.identity.dto.response.user.UserProfileResponse;
import com.hideyoshi.identity.entity.user.UserProfile;
import com.hideyoshi.identity.exception.AppException;
import com.hideyoshi.identity.exception.ErrorCode;
import com.hideyoshi.identity.mapper.user.UserProfileMapper;
import com.hideyoshi.identity.repository.user.UserProfileRepository;
import jakarta.transaction.Transactional;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@Service
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@Slf4j
@RequiredArgsConstructor
public class UserProfileService {

    UserProfileRepository userProfileRepository;

    UserProfileMapper userProfileMapper;

    FileService fileService;

    public UserProfileResponse getUserProfile(String userId) {
        var userProfile = userProfileRepository
                .findByUserId_Id(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        return userProfileMapper.userProfileToUserProfileResponse(userProfile);
    }

    @Transactional
    public UserProfileResponse updateUserProfile(UpdateUserProfileRequest request) {
        var userProfile = userProfileRepository
                .findByEmail(request.getEmail())
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        if (request.getBirthday() != null && request.getBirthday().isAfter(LocalDate.now())) {
            throw new AppException(ErrorCode.INVALID_BIRTHDAY);
        }

        userProfileMapper.update(userProfile, request);

        return userProfileMapper.userProfileToUserProfileResponse(userProfileRepository.save(userProfile));
    }

    public Void deleteUserProfile(String userId) {
        return userProfileRepository.deleteByUserId_Id(userId);
    }

    public UpdateAvatarProfileResponse updateMyAvatarProfile(MultipartFile avatar) throws IOException {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        String userId = authentication.getName();

        var profile = userProfileRepository
                .findByUserId_Id(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        var response = fileService.uploadFile(avatar);

        profile.setAvatarUrl(response.getUrl());

        return userProfileMapper.userProfileToUpdateAvatarProfileResponse(userProfileRepository.save(profile));
    }

    public List<UserProfileResponse> getAllUserProfile() {
        List<UserProfile> userProfileList = userProfileRepository.findAll();
        return userProfileList.stream().map(userProfileMapper::userProfileToUserProfileResponse).toList();
    }

    public UserProfileResponse getMyProfile() {
        var authentication = SecurityContextHolder.getContext().getAuthentication();
        String userId = authentication.getName();

        var profile = userProfileRepository
                .findByUserId_Id(userId)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        return userProfileMapper.userProfileToUserProfileResponse(profile);
    }

    public UpdateAvatarProfileResponse updateUserAvatarProfile(String email, MultipartFile avatar) throws IOException {
        var profile = userProfileRepository
                .findByEmail(email)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_EXISTED));

        var response = fileService.uploadFile(avatar);

        profile.setAvatarUrl(response.getUrl());

        return userProfileMapper.userProfileToUpdateAvatarProfileResponse(userProfileRepository.save(profile));
    }

    public Integer getAccountStatus() {
        String active = AccountStatus.ACTIVE;
        return userProfileRepository.countByAccountStatus(active);
    }
}
