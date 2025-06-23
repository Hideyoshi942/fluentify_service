package com.hideyoshi.identity.mapper;

import com.hideyoshi.identity.dto.request.UserCreationRequest;
//import com.hideyoshi.identity.dto.request.UserUpdateRequest;
import com.hideyoshi.identity.dto.response.UserResponse;
import com.hideyoshi.identity.entity.User;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface UserMapper {
    User toUser(UserCreationRequest request);

    UserResponse toUserResponse(User user);

//    @Mapping(target = "roles", ignore = true)
//    void updateUser(@MappingTarget User user, UserUpdateRequest request);
}
