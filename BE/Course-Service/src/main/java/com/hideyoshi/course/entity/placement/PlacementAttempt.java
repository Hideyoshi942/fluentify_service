package com.hideyoshi.course.entity.placement;

import com.hideyoshi.course.constant.AttemptStatus;
import com.hideyoshi.course.constant.LevelTag;
import com.hideyoshi.course.entity.User;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.FieldDefaults;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "placement_attempts")
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementAttempt {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    User user;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    AttemptStatus status;

    // Kết quả cuối cùng
    @Column(name = "score") // 0..100
            Integer score;

    @Enumerated(EnumType.STRING)
    @Column(name = "estimated_level", length = 20)
    LevelTag estimatedLevel;

    @Column(name = "total_questions", nullable = false)
    Integer totalQuestions;

    @Column(name = "answered", nullable = false)
    Integer answered;

    @Column(name = "correct", nullable = false)
    Integer correct;

    @Column(name = "started_at", nullable = false)
    Instant startedAt;

    @Column(name = "finished_at")
    Instant finishedAt;

    @Column(name = "grammar_score")
    Integer grammarScore;
    @Column(name = "vocab_score")
    Integer vocabScore;
    @Column(name = "reading_score")
    Integer readingScore;
    @Column(name = "listening_score")
    Integer listeningScore;

    @OneToMany(mappedBy = "attempt", cascade = CascadeType.ALL, orphanRemoval = true)
    List<PlacementDetail> details = new ArrayList<>();

    @PrePersist
    void prePersist() {
        if (status == null) status = AttemptStatus.IN_PROGRESS;
        if (answered == null) answered = 0;
        if (correct == null) correct = 0;
        if (startedAt == null) startedAt = Instant.now();
    }
}
