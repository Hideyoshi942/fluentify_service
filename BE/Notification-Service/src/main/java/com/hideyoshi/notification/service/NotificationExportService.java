package com.hideyoshi.notification.service;

import com.hideyoshi.notification.dto.response.FileData;
import com.hideyoshi.notification.entity.NotificationExport;
import com.hideyoshi.notification.exception.AppException;
import com.hideyoshi.notification.exception.ErrorCode;
import com.hideyoshi.notification.repository.NotificationExportRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class NotificationExportService {
    NotificationExportRepository notificationExportRepository;

    public FileData download(String fileName) throws IOException {
        var fileMgmt = notificationExportRepository.findByName(fileName);
        if (fileMgmt == null) {
            throw new AppException(ErrorCode.FILE_NOT_FOUND);
        }

        var resource = read(fileMgmt);

        return new FileData(fileMgmt.getContentType(), resource);
    }

    public Resource read(NotificationExport fileMgmt) throws IOException {
        var data = Files.readAllBytes(Path.of(fileMgmt.getPath()));
        return new ByteArrayResource(data);
    }
}
