package com.hideyoshi.identity.mapper.auth;

import com.hideyoshi.identity.dto.request.auth.PermissionRequest;
import com.hideyoshi.identity.dto.response.auth.PermissionResponse;
import com.hideyoshi.identity.entity.auth.Permission;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface PermissionMapper {
    Permission toPermission(PermissionRequest request);

    PermissionResponse toPermissionResponse(Permission permission);
}
