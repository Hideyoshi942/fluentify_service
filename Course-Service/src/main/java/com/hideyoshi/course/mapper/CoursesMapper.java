package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.CourseRequest;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.entity.Courses;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface CoursesMapper {

    CourseResponse toCourseResponse(Courses courses);

    Courses toCourse(CourseRequest courseRequest);
}
