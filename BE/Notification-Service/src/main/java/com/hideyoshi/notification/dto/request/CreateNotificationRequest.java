package com.hideyoshi.notification.dto.request;

import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import com.hideyoshi.notification.constant.RoleRecipient;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

@Getter
@Setter
@FieldDefaults(level = AccessLevel.PRIVATE)
public class CreateNotificationRequest {
    String recipientUserId;
    String title;
    String body;
    NotificationType type;  // SYSTEM, COURSE, REMINDER, AI_FEEDBACK
    Channel channel;        // MVP: IN_APP
    Priority priority;        // "LOW" | "NORMAL" | "HIGH" (tùy quy ước)
    RoleRecipient roleRecipient;
    String linkUrl;
    Long ttlSeconds;
}
