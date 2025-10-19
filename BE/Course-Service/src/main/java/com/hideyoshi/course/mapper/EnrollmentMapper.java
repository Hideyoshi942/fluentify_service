package com.hideyoshi.course.mapper;

import com.hideyoshi.course.dto.response.EnrollmentResponse;
import com.hideyoshi.course.entity.Enrollment;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface EnrollmentMapper {
    EnrollmentResponse toEnrollmentResponse(Enrollment enrollment);
}
