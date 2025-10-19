package com.hideyoshi.notification.controller;

import com.hideyoshi.event.dto.NotificationEvent;
import com.hideyoshi.notification.constant.Channel;
import com.hideyoshi.notification.constant.NotificationType;
import com.hideyoshi.notification.constant.Priority;
import com.hideyoshi.notification.constant.RoleRecipient;
import com.hideyoshi.notification.dto.request.CreateNotificationRequest;
import com.hideyoshi.notification.dto.request.Recipient;
import com.hideyoshi.notification.dto.request.SendEmailRequest;
import com.hideyoshi.notification.service.EmailService;
import com.hideyoshi.notification.service.NotificationService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class NotificationDeliveryController {

    EmailService emailService;
    NotificationService notificationService;

    @KafkaListener(topics = "notification-delivery")
    public void listenNotificationDelivery(NotificationEvent message) {
        log.info("Message received: {}", message);
        emailService.sendEmail(SendEmailRequest.builder()
                .to(Recipient.builder()
                        .email(message.getRecipient())
                        .name(message.getRecipient())
                        .build())
                .subject(message.getSubject())
                .htmlContent(message.getBody())
                .build());
    }

    @KafkaListener(topics = "notification-system")
    public void listenNotificationSystem(NotificationEvent message) {
        log.info("Message for system: {}", message);
        CreateNotificationRequest createNotificationRequest = new CreateNotificationRequest();
        createNotificationRequest.setRecipientUserId(message.getRecipient());
        createNotificationRequest.setTitle(message.getSubject());
        createNotificationRequest.setBody(message.getBody());
        createNotificationRequest.setType(NotificationType.SYSTEM);
        createNotificationRequest.setChannel(Channel.IN_APP);
        createNotificationRequest.setPriority(Priority.NORMAL);
        createNotificationRequest.setRoleRecipient(RoleRecipient.ADMIN);
        notificationService.create(createNotificationRequest);
    }

    @KafkaListener(topics = "notification-user")
    public void listenNotificationAllUser(NotificationEvent message) {
        log.info("Message for all user: {}", message);
        CreateNotificationRequest createNotificationRequest = new CreateNotificationRequest();
        createNotificationRequest.setRecipientUserId(message.getRecipient());
        createNotificationRequest.setTitle(message.getSubject());
        createNotificationRequest.setBody(message.getBody());
        createNotificationRequest.setType(NotificationType.SYSTEM);
        createNotificationRequest.setChannel(Channel.IN_APP);
        createNotificationRequest.setPriority(Priority.NORMAL);
        createNotificationRequest.setRoleRecipient(RoleRecipient.USER);
        notificationService.create(createNotificationRequest);
    }
}
