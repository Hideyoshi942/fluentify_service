package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.request.LessonRequest;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.entity.Lessons;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface LessonsMapper {

    LessonResponse toLessonResponse(Lessons lessons);

    @Mapping(target = "imageUrl", ignore = true)
    @Mapping(target = "videoUrl", ignore = true)
    @Mapping(target = "audioUrl", ignore = true)
    Lessons toLessons(LessonRequest lessonRequest);
}
