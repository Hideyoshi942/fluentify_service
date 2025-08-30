package com.hideyoshi.identity.mapper.user;

import com.hideyoshi.identity.dto.request.auth.UserCreationRequest;
import com.hideyoshi.identity.dto.request.user.UpdateUserProfileRequest;
import com.hideyoshi.identity.dto.request.user.UserProfileRequest;
import com.hideyoshi.identity.dto.response.user.UpdateAvatarProfileResponse;
import com.hideyoshi.identity.dto.response.user.UserProfileResponse;
import com.hideyoshi.identity.entity.auth.User;
import com.hideyoshi.identity.entity.user.UserProfile;
import org.mapstruct.MappingTarget;

@org.mapstruct.Mapper(componentModel = "spring")
public interface UserProfileMapper {

    UserProfileRequest userCreationRequestToUserProfileRequest(UserCreationRequest userCreationRequest);

    UserProfile userProfileRequestToUserProfile(UserProfileRequest userProfileRequest);

    UserProfileResponse userProfileToUserProfileResponse(UserProfile userProfile);

    void update(@MappingTarget UserProfile entity, UpdateUserProfileRequest request);

    UpdateAvatarProfileResponse userProfileToUpdateAvatarProfileResponse(UserProfile save);

    UserProfile userToUserProfile(User user);
}
