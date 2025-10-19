package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.LessonCreationRequest;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.entity.Lesson;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface LessonMapper {

    @Mapping(target = "courseSectionId", source = "courseSection.id")
    LessonResponse toLessonResponse(Lesson lesson);

    @Mapping(target = "courseSection.id", source = "courseSectionId")
    Lesson toLessons(LessonCreationRequest lessonCreationRequest);
}
