package com.hideyoshi.file.mapper;

import com.hideyoshi.file.dto.request.FileInfo;
import com.hideyoshi.file.entity.FileManagement;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface FileManagementMapper {
    @Mapping(target = "id", source = "name")
    FileManagement toFileManagement(FileInfo fileInfo);
}
