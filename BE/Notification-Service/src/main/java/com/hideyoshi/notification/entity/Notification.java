package com.hideyoshi.notification.entity;

import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import com.hideyoshi.notification.constant.RoleRecipient;
import org.springframework.data.annotation.Id;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.mongodb.core.index.CompoundIndex;
import org.springframework.data.mongodb.core.index.CompoundIndexes;
import org.springframework.data.mongodb.core.index.Indexed;
import org.springframework.data.mongodb.core.mapping.Document;

import java.time.Instant;

@Document(collection = "notifications")
@CompoundIndexes(
        {
                @CompoundIndex(name = "rid_created_idx", def = "{'recipientUserId': 1, 'createdAt': -1}"),
                @CompoundIndex(name = "rid_read_idx", def = "{'recipientUserId': 1, 'readAt': 1}")
        }
)

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class Notification {
    @Id
    String id;

    /**
     * ID người dùng bên MySQL (Long/UUID) — lưu dạng String cho đơn giản
     */
    @Indexed
    String recipientUserId;

    String title;

    String body;

    NotificationType type;

    Priority priority;

    Channel channel;

    RoleRecipient roleRecipient;

    String linkUrl;

    /**
     * timestamps
     */
    @CreatedDate
    Instant createdAt;
    Instant deliveredAt;
    Instant readAt;

    /**
     * Dùng TTL index nếu muốn tự xoá
     */
    @Indexed(expireAfter = "0s")
    Instant expiresAt;
}
