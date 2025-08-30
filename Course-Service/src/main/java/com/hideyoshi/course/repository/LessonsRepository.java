package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.Lessons;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface LessonsRepository extends JpaRepository<Lessons, String> {
    Optional<Lessons> findByTitle(String title);

    List<Lessons> findByCourses_Id(String coursesId);

    List<Lessons> findByCourseSection_Id(String courseSectionId);
}

