package com.hideyoshi.course.utils.File;

import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface FileManagementMapper {
    FileManagement toFileManagement(FileInfo fileInfo);
}
