package com.hideyoshi.identity.mapper.auth;

import com.hideyoshi.identity.dto.request.auth.UserCreationRequest;
import com.hideyoshi.identity.dto.request.auth.UserUpdateRequest;
import com.hideyoshi.identity.dto.response.auth.UserResponse;
import com.hideyoshi.identity.entity.auth.User;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;

@Mapper(componentModel = "spring")
public interface UserMapper {
    User toUser(UserCreationRequest request);

    UserResponse toUserResponse(User user);

    @Mapping(target = "roles", ignore = true)
    void updateUser(@MappingTarget User user, UserUpdateRequest request);
}
