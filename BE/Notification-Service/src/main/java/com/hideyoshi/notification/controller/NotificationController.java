package com.hideyoshi.notification.controller;

import com.hideyoshi.notification.dto.request.CreateNotificationForAllUserRequest;
import com.hideyoshi.notification.dto.request.CreateNotificationRequest;
import com.hideyoshi.notification.dto.response.ApiResponse;
import com.hideyoshi.notification.dto.response.NotificationExportResponse;
import com.hideyoshi.notification.dto.response.NotificationForAllUserResponse;
import com.hideyoshi.notification.dto.response.NotificationResponse;
import com.hideyoshi.notification.service.NotificationService;
import jakarta.validation.Valid;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.data.domain.Page;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.io.IOException;

@RestController
@RequestMapping("/notification")
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class NotificationController {
    NotificationService service;

    // Tạo một thông báo mới
    @PostMapping("/create")
    public ApiResponse<NotificationResponse> create(@RequestBody @Valid CreateNotificationRequest req) {
        return ApiResponse.<NotificationResponse>builder().result(service.create(req)).build();
    }

    // Tạo một thông báo mới cho tất cả người dùng
    @PostMapping("/create/all")
    public ApiResponse<NotificationForAllUserResponse> createAll(@RequestBody @Valid CreateNotificationForAllUserRequest req) {
        return ApiResponse.<NotificationForAllUserResponse>builder().result(service.createAll(req)).build();
    }

    // Danh sách thông báo hệ thống cho admin
    @GetMapping("/system")
    public ApiResponse<Page<NotificationResponse>> system(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
            ) {
        return ApiResponse.<Page<NotificationResponse>>builder().result(service.system(keyword, page, size, sort, direction)).build();
    }

    // Nhật ký thông báo hệ thống cho user
    @GetMapping("/system/user")
    public ApiResponse<Page<NotificationResponse>> user(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) {
        return ApiResponse.<Page<NotificationResponse>>builder().result(service.user(keyword, page, size, sort, direction)).build();
    }


    // Danh sách tất cả thông báo (feed)
    @GetMapping("/user")
    public ApiResponse<Page<NotificationResponse>> list(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return ApiResponse.<Page<NotificationResponse>>builder().result(service.feed(page, size)).build();
    }

    // Danh sách các thông báo chưa đọc
    @GetMapping("/unread")
    public ApiResponse<Page<NotificationResponse>> unread(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size) {
        return ApiResponse.<Page<NotificationResponse>>builder().result(service.unread(page, size)).build();
    }

    // Số lượng thông báo chưa đọc (badge)
    @GetMapping("/unread-count")
    public ApiResponse<Long> unreadCount() {
        return ApiResponse.<Long>builder().result(service.unreadCount()).build();
    }

    // Đánh dấu một thông báo là “đã đọc”
    @PostMapping("/read/{id}")
    public ApiResponse<Void> markRead(@PathVariable String id) {
        return ApiResponse.<Void>builder().result(service.markRead(id)).build();
    }

    @GetMapping("/export")
    public ApiResponse<NotificationExportResponse> export(
            @RequestParam(defaultValue = "") String keyword,
            @RequestParam(defaultValue = "createdAt") String sort,
            @RequestParam(defaultValue = "desc") String direction
    ) throws IOException {
        return ApiResponse.<NotificationExportResponse>builder().result(service.export(keyword, sort, direction)).build();
    }
}

