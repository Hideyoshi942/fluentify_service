package com.hideyoshi.course.entity.placement;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import com.hideyoshi.course.constant.QuestionType;
import com.hideyoshi.course.constant.Skill;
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
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "placement_questions")
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementQuestion {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "placement_id", nullable = false)
    Placement placement;

    @Enumerated(EnumType.STRING)
    @Column(name = "skill", nullable = false, length = 20)
    Skill skill;

    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 20)
    QuestionType type; // SINGLE_CHOICE | MULTI_CHOICE

    @Enumerated(EnumType.STRING)
    @Column(name = "difficulty", nullable = false)
    ExerciseDifficulty difficulty;

    @Column(name = "stem", nullable = false, columnDefinition = "TEXT")
    String stem;

    @Column(name = "explanation", columnDefinition = "TEXT")
    String explanation;

    String mediaUrl;

    @Column(name = "created_at", nullable = false, updatable = false)
    Instant createdAt;

    @Column(name = "updated_at")
    Instant updatedAt;

    @OneToMany(mappedBy = "question", cascade = CascadeType.ALL, orphanRemoval = true)
    List<PlacementAnswer> answers = new ArrayList<>();

    @PrePersist
    void prePersist() {
        if (difficulty == null) difficulty = ExerciseDifficulty.EASY;
    }
}
