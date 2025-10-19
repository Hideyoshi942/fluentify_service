package com.hideyoshi.course.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Index;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Lob;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "user_question_attempts",
        indexes = @Index(name = "idx_attempt_q", columnList = "attempt_id,question_id"))
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserQuestionAttempt {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private String id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "attempt_id")
    private UserExerciseAttempt attempt;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "question_id")
    private ExerciseQuestion question;

    @Lob
    @Column(name = "user_answer_text")
    private String userAnswerText;


    @Column(name = "is_correct")
    private Boolean correct;

    @Column(name = "score_earned")
    private Integer scoreEarned;

    @Lob
    @Column(name = "feedback_text")
    private String feedbackText;

    @Column(name = "responded_at", nullable = false)
    private LocalDateTime respondedAt;
}
