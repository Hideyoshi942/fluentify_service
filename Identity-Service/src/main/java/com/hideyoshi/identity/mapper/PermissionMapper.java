package com.hideyoshi.identity.mapper;

import com.hideyoshi.identity.dto.request.PermissionRequest;
import com.hideyoshi.identity.dto.response.PermissionResponse;
import com.hideyoshi.identity.entity.Permission;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface PermissionMapper {
    Permission toPermission(PermissionRequest request);

    PermissionResponse toPermissionResponse(Permission permission);
}
