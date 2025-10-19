package com.hideyoshi.speechvoiceservice.utils.File;

import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface FileManagementMapper {
    FileManagement toFileManagement(FileInfo fileInfo);
}
