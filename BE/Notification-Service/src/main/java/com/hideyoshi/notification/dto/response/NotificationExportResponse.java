package com.hideyoshi.notification.dto.response;

import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Builder
public class NotificationExportResponse {
    private String name;
    private String linkUrl;
}
