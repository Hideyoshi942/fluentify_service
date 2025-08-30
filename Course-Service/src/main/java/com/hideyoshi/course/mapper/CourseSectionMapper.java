package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.CourseSectionRequest;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.entity.CourseSection;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface CourseSectionMapper {
    CourseSectionResponse toCourseSectionResponse(CourseSection courseSection);

    CourseSection toCourseSection(CourseSectionRequest courseSectionRequest);
}
