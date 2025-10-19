package com.hideyoshi.speechvoiceservice.utils.File; // nên viết thường

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.InputStreamResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Component;
import org.springframework.util.DigestUtils;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.Locale;
import java.util.Objects;
import java.util.UUID;

@Component
public class FileRepository {

    @Value("${app.file.storage-dir-image}")
    private String storageDirImage;

    @Value("${app.file.storage-dir-audio}")
    private String storageDirAudio;

    @Value("${app.file.download-prefix}")
    private String urlPrefix;

    public FileInfo storeImage(MultipartFile file) throws IOException {
        return store(file, Paths.get(storageDirImage), true);
    }

    public FileInfo storeAudio(MultipartFile file) throws IOException {
        return store(file, Paths.get(storageDirAudio), true);
    }

    // ====== MỚI: lưu từ byte[] (TTS, xử lý nội bộ) ======
    public FileInfo storeAudioBytes(byte[] data, String fileNameHint) throws IOException {
        Path folder = Paths.get(storageDirAudio);
        ensureDir(folder);

        // Lấy extension từ hint nếu có, default = mp3
        String ext = "mp3";
        if (StringUtils.hasText(fileNameHint)) {
            String fnExt = StringUtils.getFilenameExtension(fileNameHint);
            if (fnExt != null && !fnExt.isBlank()) {
                ext = fnExt.toLowerCase(Locale.ROOT);
            }
        }

        String fileName = UUID.randomUUID() + "." + ext;
        Path filePath = folder.resolve(fileName).normalize().toAbsolutePath();

        // Ghi atomically (đơn giản): tạo mới, nếu trùng thì thử lại 1 lần
        try {
            Files.write(filePath, data, StandardOpenOption.CREATE_NEW);
        } catch (FileAlreadyExistsException e) {
            fileName = UUID.randomUUID() + "." + ext;
            filePath = folder.resolve(fileName).normalize().toAbsolutePath();
            Files.write(filePath, data, StandardOpenOption.CREATE_NEW);
        }

        // MD5 & metadata
        String md5;
        try (InputStream in = Files.newInputStream(filePath, StandardOpenOption.READ)) {
            md5 = DigestUtils.md5DigestAsHex(in);
        }
        long size = Files.size(filePath);

        // Ưu tiên audio/mpeg cho mp3, fallback probe
        String contentType = "audio/mpeg";
        if (!"mp3".equals(ext)) {
            String detected = Files.probeContentType(filePath);
            contentType = (detected != null) ? detected : contentType;
        }

        return FileInfo.builder()
                .name(fileName)
                .size(size)
                .contentType(contentType)
                .md5Checksum(md5)
                .path(filePath.toString())
                .url(buildUrl(fileName))
                .build();
    }

    public Resource read(FileManagement fileMgmt) throws IOException {
        Path path = Paths.get(fileMgmt.getPath()).normalize().toAbsolutePath();
        InputStream in = Files.newInputStream(path, StandardOpenOption.READ);
        return new InputStreamResource(in);
    }

    // =================== helpers ===================

    private FileInfo store(MultipartFile file, Path folder, boolean calcMd5) throws IOException {
        ensureDir(folder);

        String originalName = file.getOriginalFilename();
        String ext = (originalName == null) ? null : StringUtils.getFilenameExtension(originalName);
        ext = (ext == null) ? "" : ext.toLowerCase(Locale.ROOT);

        // (khuyến nghị) whitelist extension theo loại thư mục
        // validateExtension(ext, folder);

        String fileName = ext.isEmpty() ? UUID.randomUUID().toString() : UUID.randomUUID() + "." + ext;
        Path filePath = folder.resolve(fileName).normalize().toAbsolutePath();

        // Copy atomically & replace if duplicates
        try (InputStream in = file.getInputStream()) {
            Files.copy(in, filePath, StandardCopyOption.REPLACE_EXISTING);
        }

        // Tính MD5 từ file đã lưu (ổn định hơn)
        String md5 = null;
        if (calcMd5) {
            try (InputStream in2 = Files.newInputStream(filePath, StandardOpenOption.READ)) {
                md5 = DigestUtils.md5DigestAsHex(in2);
            }
        }

        long size = Files.size(filePath);
        String contentType = probeContentTypeSafe(filePath, file.getContentType());

        return FileInfo.builder()
                .name(fileName)
                .size(size)
                .contentType(contentType)
                .md5Checksum(md5)
                .path(filePath.toString())
                .url(buildUrl(fileName))     // tránh lỗi thiếu/thừa slash
                .build();
    }

    private void ensureDir(Path dir) throws IOException {
        if (!Files.exists(dir)) {
            Files.createDirectories(dir);
        }
        if (!Files.isDirectory(dir)) {
            throw new IOException("Storage path is not a directory: " + dir);
        }
    }

    private String probeContentTypeSafe(Path filePath, String fallback) throws IOException {
        String detected = Files.probeContentType(filePath);
        if (detected != null) return detected;
        return (fallback != null) ? fallback : "application/octet-stream";
    }

    private String buildUrl(String fileName) {
        String prefix = Objects.toString(urlPrefix, "");
        if (!prefix.endsWith("/")) {
            prefix = prefix + "/";
        }
        return prefix + fileName;
    }
}
