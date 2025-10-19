package com.hideyoshi.notification.repository;

import com.hideyoshi.notification.constant.RoleRecipient;
import com.hideyoshi.notification.entity.Notification;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.data.mongodb.repository.Query;

import java.util.List;
import java.util.Optional;

public interface NotificationRepository extends MongoRepository<Notification, String> {
    Page<Notification> findByRecipientUserIdAndReadAtIsNullOrderByCreatedAtDesc(String userId, Pageable pageable);
    Optional<Notification> findByIdAndRecipientUserId(String id, String userId);

    @Query("""
            {
                        'roleRecipient': ?0,
                                    '$or': [
                                        { 'title':   { $regex: ?1, $options: 'i' } },
                                        { 'content': { $regex: ?1, $options: 'i' } }
                                      ]
                        }
            """)
    Page<Notification> findNotificationForRole(RoleRecipient roleRecipient, String keyword, Pageable pageable);

    Page<Notification> findByRecipientUserIdAndRoleRecipientOrderByCreatedAtDesc(String userId, RoleRecipient user, PageRequest of);

    long countByRecipientUserIdAndReadAtIsNullAndRoleRecipient(String recipientUserId, RoleRecipient roleRecipient);

    @Query("{ $or: [ " +
            "{ 'title': { $regex: ?0, $options: 'i' } }, " +
            "{ 'content': { $regex: ?0, $options: 'i' } } ] }")
    List<Notification> findNotification(String keyword, Sort sortBy);
}
