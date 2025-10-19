package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.CourseSectionCreationRequest;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.entity.CourseSection;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface CourseSectionMapper {

    @Mapping(target = "courseId", source = "course.id")
    CourseSectionResponse toCourseSectionResponse(CourseSection courseSection);

    CourseSection toCourseSection(CourseSectionCreationRequest courseSectionCreationRequest);
}
