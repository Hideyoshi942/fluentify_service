package com.hideyoshi.aiassistantservice.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.RequiredArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;

@Entity
@Getter
@Setter
@Builder
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
@AllArgsConstructor
public class WritingTurn {
    @GeneratedValue(strategy = GenerationType.UUID)
    @Id
    String id;

    String conversationId;

    @Column(columnDefinition = "TEXT")
    String context;

    @Column(columnDefinition = "TEXT")
    String message;

    String imageUrl;

    String score;         // tuỳ format (có thể rỗng nếu đã có level)

    String level;         // tuỳ format (có thể rỗng nếu đã có score)

    @Column(columnDefinition = "TEXT")
    String feedback;      // strengths & weaknesses

    @Column(columnDefinition = "TEXT")
    String corrections;   // liệt kê lỗi & giải thích ngắn

    @Column(columnDefinition = "TEXT")
    String rewritten;     // bản viết lại tự nhiên hơn

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "writing_id", nullable = false)
    Writing writing;

    @CreationTimestamp
    LocalDateTime createdAt;
}
