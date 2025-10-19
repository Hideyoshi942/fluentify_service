package com.hideyoshi.course.entity;

import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "exercise_answers")
public class ExerciseAnswer {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(length = 36)
    String id;

    @Column(name = "order_index", nullable = false)
    Integer orderIndex;

    @Column(columnDefinition = "TEXT", nullable = false)
    String content;

    @Column(nullable = false)
    boolean correct;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "exercise_questions_id", nullable = false,
            foreignKey = @ForeignKey(name = "fk_answer_question"))
    ExerciseQuestion question;
}
