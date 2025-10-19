package com.hideyoshi.speechvoiceservice.utils.File;

import com.hideyoshi.speechvoiceservice.constant.MediaType;
import com.hideyoshi.speechvoiceservice.exception.AppException;
import com.hideyoshi.speechvoiceservice.exception.ErrorCode;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.security.core.Authentication;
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
        } else { // AUDIO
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

    // === MỚI: lưu từ byte[] (ví dụ TTS trả về) ===
    public FileResponse saveAudioBytes(byte[] data, String fileNameHint) throws IOException {
        if (data == null || data.length == 0) {
            throw new AppException(ErrorCode.FILE_EMPTY);
        }
        FileInfo fileInfo = fileRepository.storeAudioBytes(data, fileNameHint);
        persistFileManagement(fileInfo);
        return FileResponse.builder()
                .originalFileName(fileNameHint)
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

    // ===== helpers =====
    private void persistFileManagement(FileInfo fileInfo) {
        var fileManagement = fileManagementMapper.toFileManagement(fileInfo);
        String userId = currentUserIdSafe();
        fileManagement.setOwnerId(userId);
        fileManagementRepository.save(fileManagement);
    }

    private String currentUserIdSafe() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        return (auth != null && auth.getName() != null) ? auth.getName() : "anonymous";
    }
}
