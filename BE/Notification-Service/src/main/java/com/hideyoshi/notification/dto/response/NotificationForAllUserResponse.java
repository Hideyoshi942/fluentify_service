package com.hideyoshi.notification.dto.response;

import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;
import java.util.List;

@Getter
@Setter
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class NotificationForAllUserResponse {
    String id;
    List<String> recipientUserIds;
    String title;
    String body;
    NotificationType type;
    Priority priority;
    Channel channel;
    String linkUrl;
    Instant createdAt;
    Instant deliveredAt;
    Instant readAt;
}
