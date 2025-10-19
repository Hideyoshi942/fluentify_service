package com.hideyoshi.notification.mapper;

import com.hideyoshi.notification.dto.response.NotificationExportResponse;
import com.hideyoshi.notification.entity.NotificationExport;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface NotificationExportMapper {
    NotificationExportResponse toNotificationExportResponse(NotificationExport notificationExport);
}
