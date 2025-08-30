package com.hideyoshi.identity.Utils.File;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface FileManagementMapper {
    FileManagement toFileManagement(FileInfo fileInfo);
}
