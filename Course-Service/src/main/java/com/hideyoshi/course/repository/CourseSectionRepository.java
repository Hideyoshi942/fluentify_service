package com.hideyoshi.course.repository;

import com.hideyoshi.course.entity.CourseSection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;


@Repository
public interface CourseSectionRepository extends JpaRepository<CourseSection, String> {
    CourseSection findByTitle(String title);

    List<CourseSection> findByCourses_Id(String coursesId);
}
