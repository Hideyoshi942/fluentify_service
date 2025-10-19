package com.hideyoshi.course.entity;

import com.hideyoshi.course.constant.QuestionType;
import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Setter
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
@Table(name = "exercise_questions")
public class ExerciseQuestion {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(length = 36)
    String id;

    @Column(name = "order_index", nullable = false)
    Integer orderIndex;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 32)
    QuestionType type;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "exercises_id", nullable = false)
    Exercise exercise;

    /**
     * Nội dung câu hỏi (HTML/Markdown/JSON)
     */
    @Column(columnDefinition = "TEXT", nullable = false)
    String questionText;

    /**
     * Dữ liệu bổ sung (ví dụ link audio, hình ảnh, config…)
     */
    @Column(columnDefinition = "TEXT")
    String metadataJson;

    /**
     * Trọng số điểm của câu (null -> quy đổi)
     */
    Integer scoreWeight;

    @OneToMany(mappedBy = "question", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("orderIndex ASC")
    List<ExerciseAnswer> answers = new ArrayList<>();

    @CreationTimestamp
    LocalDateTime createdAt;

    LocalDateTime updatedAt;
}
