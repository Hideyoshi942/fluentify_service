package com.hideyoshi.notification.dto.request;

import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.util.List;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class CreateNotificationForAllUserRequest {
    List<String> recipientUserIds;
    String title;
    String body;
    NotificationType type;  // SYSTEM, COURSE, REMINDER, AI_FEEDBACK
    Channel channel;        // MVP: IN_APP
    Priority priority;        // "LOW" | "NORMAL" | "HIGH" (tùy quy ước)
    String linkUrl;
    Long ttlSeconds;
}
