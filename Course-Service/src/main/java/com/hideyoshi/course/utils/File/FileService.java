package com.hideyoshi.course.utils.File;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.utils.File.FileManagementMapper;
import com.hideyoshi.course.utils.File.FileManagementRepository;
import com.hideyoshi.course.utils.File.FileResponse;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class FileService {
    FileRepository fileRepository;
    FileManagementRepository fileManagementRepository;

    FileManagementMapper fileManagementMapper;

    public FileResponse uploadFile(MultipartFile file, String type) throws IOException {
        // Store file
        FileInfo fileInfo = null;
        if (MediaType.IMAGE.equalsIgnoreCase(type)) {
            fileInfo = fileRepository.storeImage(file);
        }

        if (MediaType.VIDEO.equalsIgnoreCase(type)) {
            fileInfo = fileRepository.storeVideo(file);
        }

        if (MediaType.AUDIO.equalsIgnoreCase(type)) {
            fileInfo = fileRepository.storeAudio(file);
        }

        // Create file management info
        var fileManagement = fileManagementMapper.toFileManagement(fileInfo);
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        fileManagement.setOwnerId(userId);

        fileManagementRepository.save(fileManagement);

        return FileResponse.builder()
                .originalFileName(file.getOriginalFilename())
                .url(fileInfo.getUrl())
                .build();
    }

    public FileData download(String fileName) throws IOException {
        var fileMgmt = fileManagementRepository.findByName(fileName);
        if (fileMgmt == null) {
            throw new AppException(ErrorCode.FILE_NOT_FOUND);
        }

        var resource = fileRepository.read(fileMgmt);

        return new FileData(fileMgmt.getContentType(), resource);
    }
}
