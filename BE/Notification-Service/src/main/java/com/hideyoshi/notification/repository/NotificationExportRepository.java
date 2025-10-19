package com.hideyoshi.notification.repository;

import com.hideyoshi.notification.entity.NotificationExport;
import org.springframework.data.mongodb.repository.MongoRepository;

public interface NotificationExportRepository extends MongoRepository<NotificationExport, String> {
    NotificationExport findByName(String fileName);
}
