package com.hideyoshi.identity.mapper;

import com.hideyoshi.identity.dto.request.RoleRequest;
import com.hideyoshi.identity.dto.response.RoleResponse;
import com.hideyoshi.identity.entity.Role;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface RoleMapper {
    @Mapping(target = "permissions", ignore = true)
    Role toRole(RoleRequest request);

    RoleResponse toRoleResponse(Role role);
}
