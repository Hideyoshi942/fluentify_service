package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.dto.request.LessonRequest;
import com.hideyoshi.course.dto.request.LessonUpdateRequest;
import com.hideyoshi.course.dto.response.LessonResponse;
import com.hideyoshi.course.entity.Lessons;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.LessonsMapper;
import com.hideyoshi.course.repository.LessonsRepository;
import com.hideyoshi.course.utils.File.FileService;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;

import java.io.IOException;
import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class LessonsService {

    LessonsRepository lessonsRepository;
    LessonsMapper lessonsMapper;
    FileService fileService;

    public LessonResponse createLesson(LessonRequest lessonRequest) throws IOException {
        lessonsRepository.findByTitle(lessonRequest.getTitle()).orElseThrow(() ->  new AppException(ErrorCode.LESSON_ALREADY_EXISTS));

        Lessons lesson = lessonsMapper.toLessons(lessonRequest);

        var imageUrl = fileService.uploadFile(lessonRequest.getImageFile(), MediaType.IMAGE);
        lesson.setImageUrl(imageUrl.getUrl());

        var videoUrl = fileService.uploadFile(lessonRequest.getImageFile(), MediaType.VIDEO);
        lesson.setVideoUrl(videoUrl.getUrl());

        var audioUrl = fileService.uploadFile(lessonRequest.getImageFile(), MediaType.AUDIO);
        lesson.setAudioUrl(audioUrl.getUrl());


        return lessonsMapper.toLessonResponse(lessonsRepository.save(lesson));
    }

    @Transactional(readOnly = true)
    public LessonResponse getLessonById(String id) {
        Lessons lessons = lessonsRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.LESSON_NOT_FOUND));
        return lessonsMapper.toLessonResponse(lessons);
    }

    @Transactional(readOnly = true)
    public List<LessonResponse> getAllLessons() {
        List<Lessons> lessons = lessonsRepository.findAll();
        return lessons.stream().map(lessonsMapper::toLessonResponse).toList();
    }

    /**
     * Get lessons by course ID
     */
    @Transactional(readOnly = true)
    public List<LessonResponse> getLessonsByCourseId(String courseId) {
        List<Lessons> lessons = lessonsRepository.findByCourses_Id(courseId);
        if (CollectionUtils.isEmpty(lessons)) {
            throw new AppException(ErrorCode.LESSON_NOT_FOUND);
        }
        return lessons.stream().map(lessonsMapper::toLessonResponse).toList();

    }

    /**
     * Get lessons by course section ID
     */
    @Transactional(readOnly = true)
    public List<LessonResponse> getLessonsByCourseSectionId(String courseSectionId) {
        List<Lessons> lessons = lessonsRepository.findByCourseSection_Id(courseSectionId);
        if (CollectionUtils.isEmpty(lessons)) {
            throw new AppException(ErrorCode.LESSON_NOT_FOUND);
        }
        return lessons.stream().map(lessonsMapper::toLessonResponse).toList();
    }

    /**
     * Update lesson
     */
    public LessonResponse updateLesson(String id, LessonUpdateRequest lessonUpdateRequest) throws IOException {
        Lessons lessonExists = lessonsRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.LESSON_NOT_FOUND));

        lessonExists.setTitle(lessonUpdateRequest.getTitle());
        lessonExists.setContent(lessonUpdateRequest.getContent());
        lessonExists.setOrderIndex(lessonUpdateRequest.getOrderIndex());

        var imageUrl = fileService.uploadFile(lessonUpdateRequest.getImageFile(), MediaType.IMAGE);
        lessonExists.setImageUrl(imageUrl.getUrl());

        var videoUrl = fileService.uploadFile(lessonUpdateRequest.getImageFile(), MediaType.VIDEO);
        lessonExists.setVideoUrl(videoUrl.getUrl());

        var audioUrl = fileService.uploadFile(lessonUpdateRequest.getImageFile(), MediaType.AUDIO);
        lessonExists.setAudioUrl(audioUrl.getUrl());

        return lessonsMapper.toLessonResponse(lessonsRepository.save(lessonExists));
    }

    public void deleteLesson(String id) {
        if (lessonsRepository.existsById(id)) {
            lessonsRepository.deleteById(id);
        } else {
            throw new AppException(ErrorCode.LESSON_NOT_FOUND);
        }
    }
}





