package com.hideyoshi.speechvoiceservice.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Lob;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;

// entity/SpeakingTurn.java
@Entity
@Table(name = "speaking_turn")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
public class SpeakingTurn {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    String conversationId;

    @Lob
    String userText;        // transcript từ STT
    @Lob
    String assistantText;   // trả lời của AI (đã dạy)
    @Lob
    String audioUserUrl;
    @Lob
    String audioAiUrl;

    String typeSpeaking;

    String speakingId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    User user;

    @CreationTimestamp
    Instant createdAt;
}
