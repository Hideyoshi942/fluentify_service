package com.hideyoshi.notification.dto.response;

import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import com.hideyoshi.notification.constant.RoleRecipient;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class NotificationResponse {
    String id;
    String recipientUserId;
    String title;
    String body;
    NotificationType type;
    Priority priority;
    Channel channel;
    RoleRecipient roleRecipient;
    String linkUrl;
    Instant createdAt;
    Instant deliveredAt;
    Instant readAt;
}
