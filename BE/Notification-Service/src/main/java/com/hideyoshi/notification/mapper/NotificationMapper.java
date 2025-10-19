package com.hideyoshi.notification.mapper;

import com.hideyoshi.notification.dto.request.CreateNotificationForAllUserRequest;
import com.hideyoshi.notification.dto.response.NotificationForAllUserResponse;
import com.hideyoshi.notification.dto.response.NotificationResponse;
import com.hideyoshi.notification.entity.Notification;
import jakarta.validation.Valid;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface NotificationMapper {
    NotificationResponse toNotificationResponse(Notification notification);

    NotificationForAllUserResponse toNotificationForAllUserResponse(@Valid CreateNotificationForAllUserRequest createNotificationForAllUserRequest);
}
