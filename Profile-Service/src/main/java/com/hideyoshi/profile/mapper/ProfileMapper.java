package com.hideyoshi.profile.mapper;

import com.hideyoshi.profile.dto.request.ProfileCreationRequest;
import com.hideyoshi.profile.dto.request.UpdateProfileRequest;
import com.hideyoshi.profile.dto.response.ProfileResponse;
import com.hideyoshi.profile.entity.UserProfile;
import org.mapstruct.Mapper;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface ProfileMapper {
    UserProfile toUserProfile(ProfileCreationRequest request);

    ProfileResponse toUserProfileResponse(UserProfile entity);

    void update(@MappingTarget UserProfile entity, UpdateProfileRequest request);

}
