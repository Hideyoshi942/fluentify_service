package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.dto.request.LessonCreationRequest;
import com.hideyoshi.course.dto.request.LessonUpdateRequest;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.entity.CourseSection;
import com.hideyoshi.course.entity.Lesson;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.LessonMapper;
import com.hideyoshi.course.repository.CourseSectionRepository;
import com.hideyoshi.course.repository.LessonRepository;
import com.hideyoshi.course.utils.File.FileService;
import jakarta.annotation.Nullable;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class LessonService {

    LessonRepository lessonRepository;
    LessonMapper lessonMapper;
    FileService fileService;
    CourseSectionRepository courseSectionRepository;

    public LessonResponse createLesson(LessonCreationRequest lessonCreationRequest) throws IOException {
        if (lessonRepository.existsByTitle(lessonCreationRequest.getTitle())) {
            throw new AppException(ErrorCode.LESSON_ALREADY_EXISTS);
        }
        Lesson lesson = lessonMapper.toLessons(lessonCreationRequest);

        if (lessonCreationRequest.getMedia() != null && lessonCreationRequest.getMediaType() != null && StringUtils.isNotBlank(lessonCreationRequest.getMediaType())) {
            var imageUrl = fileService.uploadFile(lessonCreationRequest.getMedia(), lessonCreationRequest.getMediaType());
            lesson.setMediaUrl(imageUrl.getUrl());
        }
        return lessonMapper.toLessonResponse(lessonRepository.save(lesson));
    }

    /**
     * Get lesson by course section ID
     */
    @Transactional(readOnly = true)
    public List<LessonResponse> getLessonsByCourseSectionId(String courseSectionId) {
        List<Lesson> lessons = lessonRepository.findByCourseSection_Id(courseSectionId);
        if (CollectionUtils.isEmpty(lessons)) {
            return new ArrayList<>();
        }
        return lessons.stream().map(lessonMapper::toLessonResponse).sorted(Comparator.comparing(LessonResponse::getOrderIndex)).toList();
    }

    /**
     * Update lesson
     */
    public LessonResponse updateLesson(String id, LessonUpdateRequest lessonUpdateRequest) throws IOException {
        Lesson lessonExists = lessonRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.LESSON_NOT_FOUND));

        lessonExists.setTitle(lessonUpdateRequest.getTitle());
        lessonExists.setContent(lessonUpdateRequest.getContent());
        lessonExists.setOrderIndex(lessonUpdateRequest.getOrderIndex());

        if (lessonUpdateRequest.getMedia() != null && lessonUpdateRequest.getMediaType() != null && StringUtils.isNotBlank(lessonUpdateRequest.getMediaType())) {
            var imageUrl = fileService.uploadFile(lessonUpdateRequest.getMedia(), lessonUpdateRequest.getMediaType());
            lessonExists.setMediaUrl(imageUrl.getUrl());
        }

        return lessonMapper.toLessonResponse(lessonRepository.save(lessonExists));
    }

    public void deleteLesson(String id) {
        if (lessonRepository.existsById(id)) {
            lessonRepository.deleteById(id);
        } else {
            throw new AppException(ErrorCode.LESSON_NOT_FOUND);
        }
    }

    public LessonResponse getLessonById(String id) {
        Lesson lesson = lessonRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.LESSON_NOT_FOUND));
        return lessonMapper.toLessonResponse(lesson);
    }
}











