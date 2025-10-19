package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.Exercise;
import feign.Param;
import jakarta.validation.constraints.NotBlank;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ExerciseRepository extends JpaRepository<Exercise, String> {
    Page<Exercise> findByTitleContainingIgnoreCase(String keyword, Pageable pageable);

    Optional<Exercise> findByTitle(String title);

    List<Exercise> findByLesson_Id(String lessonId);

    boolean existsByTitle(@NotBlank(message = "Title is required") String title);

    @Query("select coalesce(max(e.orderIndex), 0) from Exercise e where e.lesson.id = :lessonId")
    Optional<Integer> findMaxOrderIndexByLessonId(@Param("lessonId") String lessonId);

}

