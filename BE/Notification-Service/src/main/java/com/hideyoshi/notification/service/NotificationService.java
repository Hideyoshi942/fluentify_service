package com.hideyoshi.notification.service;

import com.hideyoshi.notification.constant.RoleRecipient;
import com.hideyoshi.notification.dto.request.CreateNotificationForAllUserRequest;
import com.hideyoshi.notification.dto.request.CreateNotificationRequest;
import com.hideyoshi.notification.dto.response.NotificationExportResponse;
import com.hideyoshi.notification.dto.response.NotificationForAllUserResponse;
import com.hideyoshi.notification.dto.response.NotificationResponse;
import com.hideyoshi.notification.entity.Notification;
import com.hideyoshi.notification.entity.NotificationExport;
import com.hideyoshi.notification.mapper.NotificationMapper;
import com.hideyoshi.notification.repository.NotificationExportRepository;
import com.hideyoshi.notification.repository.NotificationRepository;
import jakarta.validation.Valid;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.experimental.NonFinal;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.streaming.SXSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;

import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
@RequiredArgsConstructor
public class NotificationService {
    NotificationRepository repo;
    NotificationMapper mapper;
    NotificationExportRepository notificationExportRepository;

    @Value("${app.file.storage-dir}")
    @NonFinal
    String storageDir;

    @Value("${app.file.download-prefix}")
    @NonFinal
    String urlPrefix;

    public NotificationResponse create(CreateNotificationRequest req) {
        Notification n = Notification.builder()
                .recipientUserId(req.getRecipientUserId())
                .title(req.getTitle())
                .body(req.getBody())
                .type(req.getType())
                .priority(req.getPriority())
                .channel(req.getChannel())
                .roleRecipient(req.getRoleRecipient())
                .linkUrl(req.getLinkUrl())
                .createdAt(Instant.now())
                .build();

        if (req.getTtlSeconds() != null && req.getTtlSeconds() > 0) {
            n.setExpiresAt(Instant.now().plusSeconds(req.getTtlSeconds()));
        }

        n = repo.save(n);
        // Nếu muốn: mark delivered ngay (MVP)
        n.setDeliveredAt(Instant.now());
        n = repo.save(n);
        return mapper.toNotificationResponse(n);
    }

    public Page<NotificationResponse> feed(int page, int size) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return repo.findByRecipientUserIdAndRoleRecipientOrderByCreatedAtDesc(userId, RoleRecipient.USER, PageRequest.of(page, size)).map(mapper::toNotificationResponse);
    }

    public Page<NotificationResponse> unread(int page, int size) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return repo.findByRecipientUserIdAndReadAtIsNullOrderByCreatedAtDesc(userId, PageRequest.of(page, size))
                .map(mapper::toNotificationResponse);
    }

    public long unreadCount() {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        return repo.countByRecipientUserIdAndReadAtIsNullAndRoleRecipient(userId, RoleRecipient.USER);
    }

    public Void markRead(String id) {
        String userId = SecurityContextHolder.getContext().getAuthentication().getName();
        repo.findByIdAndRecipientUserId(id, userId).ifPresent(n -> {
            if (n.getReadAt() == null) {
                n.setReadAt(Instant.now());
                repo.save(n);
            }
        });
        return null;
    }

    public NotificationForAllUserResponse createAll(@Valid CreateNotificationForAllUserRequest createNotificationForAllUserRequest) {
        for (String userRecipientId : createNotificationForAllUserRequest.getRecipientUserIds()) {
            CreateNotificationRequest req = new CreateNotificationRequest();
            req.setRecipientUserId(userRecipientId);
            req.setTitle(createNotificationForAllUserRequest.getTitle());
            req.setBody(createNotificationForAllUserRequest.getBody());
            req.setType(createNotificationForAllUserRequest.getType());
            req.setChannel(createNotificationForAllUserRequest.getChannel());
            req.setRoleRecipient(RoleRecipient.USER);
            req.setPriority(createNotificationForAllUserRequest.getPriority());
            req.setLinkUrl(createNotificationForAllUserRequest.getLinkUrl());
            req.setTtlSeconds(createNotificationForAllUserRequest.getTtlSeconds());
            create(req);
        }
        return mapper.toNotificationForAllUserResponse(createNotificationForAllUserRequest);
    }

    public Page<NotificationResponse> system(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sort));
        return repo.findNotificationForRole(RoleRecipient.ADMIN, keyword, pageable).map(mapper::toNotificationResponse);
    }

    public Page<NotificationResponse> user(String keyword, int page, int size, String sort, String direction) {
        keyword = keyword == null ? "" : keyword;
        Pageable pageable = PageRequest.of(page, size, Sort.by(direction, sort));
        return repo.findNotificationForRole(RoleRecipient.USER, keyword, pageable).map(mapper::toNotificationResponse);
    }

    public NotificationExportResponse export(String keyword, String sort, String direction) throws IOException {
        Sort.Direction dir;
        try {
            dir = Sort.Direction.fromString(direction); // parse "asc"/"desc"
        } catch (Exception e) {
            dir = Sort.Direction.DESC; // fallback
        }
        Sort sortBy = Sort.by(dir, sort);
        List<NotificationResponse> notifications = repo
                .findNotification(keyword, sortBy)
                .stream().map(mapper::toNotificationResponse)
                .toList();

        // Thư mục để lưu file (có thể cấu hình trong application.yml)
        Path exportDir = Paths.get(storageDir);

        // Đặt tên file
        String fileName = "notifications_" + UUID.randomUUID() + ".xlsx";
        Path filePath = exportDir.resolve(fileName);

        try (SXSSFWorkbook workbook = new SXSSFWorkbook(Math.max(1, notifications.size()));
             FileOutputStream fos = new FileOutputStream(filePath.toFile())) {

            Sheet sheet = workbook.createSheet("Notifications");
            ((org.apache.poi.xssf.streaming.SXSSFSheet) sheet).trackAllColumnsForAutoSizing();

            // Header style
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            // Header row
            String[] headers = {"ID","Recipient User Id","Title","Body","Type","Priority","Channel",
                    "Role Recipient","Link Url","Created At","Delivered At","Read At"};
            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            // Data rows
            int rowIdx = 1;
            for (NotificationResponse n : notifications) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(n.getId());
                row.createCell(1).setCellValue(n.getRecipientUserId());
                row.createCell(2).setCellValue(n.getTitle());
                row.createCell(3).setCellValue(n.getBody());
                row.createCell(4).setCellValue(n.getType() != null ? n.getType().name() : "");
                row.createCell(5).setCellValue(n.getPriority() != null ? n.getPriority().name() : "");
                row.createCell(6).setCellValue(n.getChannel() != null ? n.getChannel().name() : "");
                row.createCell(7).setCellValue(n.getRoleRecipient() != null ? n.getRoleRecipient().name() : "");
                row.createCell(8).setCellValue(n.getLinkUrl());
                row.createCell(9).setCellValue(n.getCreatedAt() != null ? n.getCreatedAt().toString() : "");
                row.createCell(10).setCellValue(n.getDeliveredAt() != null ? n.getDeliveredAt().toString() : "");
                row.createCell(11).setCellValue(n.getReadAt() != null ? n.getReadAt().toString() : "");
            }

            // Auto size
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(fos);
        } catch (IOException e) {
            e.printStackTrace();
        }

        String contentType = Files.probeContentType(filePath);
        long size = Files.size(filePath);
        NotificationExport notificationExport = NotificationExport.builder().name(fileName).path(filePath.toString()).contentType(contentType).size(size).build();
        notificationExportRepository.save(notificationExport);
        // Trả response với tên file và link tải (ví dụ endpoint download)
        String downloadUrl = urlPrefix + fileName;
        return NotificationExportResponse.builder().name(fileName).linkUrl(downloadUrl).build();
    }
}

