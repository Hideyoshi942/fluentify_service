package com.hideyoshi.course.entity;

import com.hideyoshi.course.constant.ExerciseDifficulty;
import jakarta.persistence.*;
import lombok.*;
import lombok.experimental.FieldDefaults;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Setter @Getter
@Builder @NoArgsConstructor @AllArgsConstructor
@Entity
@FieldDefaults(level = AccessLevel.PRIVATE)
@Table(name = "exercises")
public class Exercise {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(length = 36)
    String id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    Lesson lesson;

    @Column(nullable = false, length = 180)
    String title;

    @Column(columnDefinition = "TEXT")
    String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 24)
    ExerciseDifficulty difficulty;

    @Column(nullable = false)
    Integer maxScore;

    /** Thời lượng gợi ý (giây), null nếu không giới hạn */
    Integer timeLimitSec;

    /** Thứ tự bài tập trong lesson (nếu cần) */
    @Column(name = "order_index")
    Integer orderIndex;

    @OneToMany(mappedBy = "exercise", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("orderIndex ASC")
    List<ExerciseQuestion> questions = new ArrayList<>();

    @CreationTimestamp
    LocalDateTime createdAt;

    LocalDateTime updatedAt;
}
