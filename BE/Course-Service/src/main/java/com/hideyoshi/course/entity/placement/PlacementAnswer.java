package com.hideyoshi.course.entity.placement;

import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@FieldDefaults(level = AccessLevel.PRIVATE)
@Entity
@Table(
        name = "placement_answers"
)
public class PlacementAnswer {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    String id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "question_id")
    PlacementQuestion question;

    String answer;

    @Column(name = "correct", nullable = false)
    Boolean correct;

    @CreationTimestamp
    Instant createdAt;

    Instant updatedAt;
}

