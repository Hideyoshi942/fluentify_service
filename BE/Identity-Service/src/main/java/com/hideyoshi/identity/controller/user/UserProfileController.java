package com.hideyoshi.identity.controller.user;

import com.hideyoshi.identity.dto.request.user.UpdateUserProfileRequest;
import com.hideyoshi.identity.dto.response.auth.ApiResponse;
import com.hideyoshi.identity.dto.response.user.UpdateAvatarProfileResponse;
import com.hideyoshi.identity.dto.response.user.UserProfileResponse;
import com.hideyoshi.identity.service.user.UserProfileService;
import jakarta.validation.Valid;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/profile")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class UserProfileController {

    UserProfileService userProfileService;

    @GetMapping
    public ApiResponse<List<UserProfileResponse>> getAllUserProfile() {
        return ApiResponse.<List<UserProfileResponse>>builder()
                .result(userProfileService.getAllUserProfile())
                .build();
    }

    @GetMapping("/my-profile")
    public ApiResponse<UserProfileResponse> getMyProfile() {
        return ApiResponse.<UserProfileResponse>builder()
                .result(userProfileService.getMyProfile())
                .build();
    }

    @GetMapping("/{userId}")
    public ApiResponse<UserProfileResponse> getUserProfile(@PathVariable("userId") String userId) {
        return ApiResponse.<UserProfileResponse>builder()
                .result(userProfileService.getUserProfile(userId))
                .build();
    }

    @PutMapping("/update")
    public ApiResponse<UserProfileResponse> updateUserProfile(@RequestBody UpdateUserProfileRequest request) {
        return ApiResponse.<UserProfileResponse>builder()
                .result(userProfileService.updateUserProfile(request))
                .build();
    }

    @PutMapping("update/avatar/{email}")
    public ApiResponse<UpdateAvatarProfileResponse> updateUserAvatar(@PathVariable("email") String email, @RequestParam("avatar") MultipartFile avatar) throws IOException {
        return ApiResponse.<UpdateAvatarProfileResponse>builder()
                .result(userProfileService.updateUserAvatarProfile(email, avatar))
                .build();
    }

    @PutMapping("update/avatar")
    public ApiResponse<UpdateAvatarProfileResponse> updateMyAvatar(@RequestParam("avatar") MultipartFile avatar) throws IOException {
        return ApiResponse.<UpdateAvatarProfileResponse>builder()
                .result(userProfileService.updateMyAvatarProfile(avatar))
                .build();
    }

    @DeleteMapping("/delete")
    public ApiResponse<Void> deleteUserProfile(@Valid @RequestBody String userId) {
        return ApiResponse.<Void>builder()
                .result(userProfileService.deleteUserProfile(userId))
                .build();
    }

    @GetMapping("/account-status")
    public ApiResponse<Integer> getAccountStatus() {
        return ApiResponse.<Integer>builder()
                .result(userProfileService.getAccountStatus())
                .build();
    }
}
