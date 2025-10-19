package com.hideyoshi.course.entity.placement;

import com.hideyoshi.course.constant.Skill;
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

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Table(name = "placement_details")
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PlacementDetail {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "attempt_id", nullable = false)
    PlacementAttempt attempt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "placement_question_id", nullable = false)
    PlacementQuestion placementQuestion;

    String question;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "placement_answer_id", nullable = false)
    PlacementAnswer placementAnswer;

    String answered;

    String answerCorrect;

    Boolean correctAnswer;

    @Enumerated(EnumType.STRING)
    @Column(name = "skill", nullable = false, length = 20)
    Skill skill;

    @CreationTimestamp
    Instant createdAt;


}
