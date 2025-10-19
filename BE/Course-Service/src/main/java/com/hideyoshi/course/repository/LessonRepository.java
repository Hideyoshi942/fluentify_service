package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.Lesson;
import jakarta.validation.constraints.NotBlank;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LessonRepository extends JpaRepository<Lesson, String> {
    Optional<Lesson> findByTitle(String title);

    List<Lesson> findByCourseSection_Id(String courseSectionId);

    boolean existsByTitle(@NotBlank(message = "Title is required") String title);
}

