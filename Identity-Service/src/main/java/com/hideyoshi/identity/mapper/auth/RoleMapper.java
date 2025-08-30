package com.hideyoshi.identity.mapper.auth;

import com.hideyoshi.identity.dto.request.auth.RoleRequest;
import com.hideyoshi.identity.dto.response.auth.RoleResponse;
import com.hideyoshi.identity.entity.auth.Role;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface RoleMapper {
    @Mapping(target = "permissions", ignore = true)
    Role toRole(RoleRequest request);

    RoleResponse toRoleResponse(Role role);
}
