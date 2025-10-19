package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.CourseCreationRequest;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.entity.Course;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface CourseMapper {

    CourseResponse toCourseResponse(Course course);

    Course toCourse(CourseCreationRequest courseCreationRequest);
}
