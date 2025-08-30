package com.hideyoshi.course.service;

import com.hideyoshi.course.constant.MediaType;
import com.hideyoshi.course.dto.request.CourseRequest;
import com.hideyoshi.course.dto.request.CourseUpdateRequest;
import com.hideyoshi.course.dto.response.CourseResponse;
import com.hideyoshi.course.entity.Courses;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.CoursesMapper;
import com.hideyoshi.course.repository.CoursesRepository;
import com.hideyoshi.course.utils.File.FileService;
import com.hideyoshi.course.utils.File.PageResponse;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseService {

    CoursesRepository coursesRepository;
    CoursesMapper coursesMapper;
    FileService fileService;


    /**
     * Create a new course
     */
    public CourseResponse createCourse(CourseRequest courseRequest, MultipartFile file) throws IOException {
        Courses courseExists = coursesRepository.findByTitle((courseRequest.getTitle()));
        if (courseExists != null) {
            throw new AppException(ErrorCode.COURSE_ALREADY_EXISTS);
        }
        var imageUrl = fileService.uploadFile(file, MediaType.IMAGE);
        courseRequest.setImageUrl(imageUrl.getUrl());
        var course = coursesMapper.toCourse(courseRequest);
        course.setPublished(true);
        Courses courses = coursesRepository.save(course);
        return coursesMapper.toCourseResponse(courses);
    }

    /**
     * Get course by ID
     */
    @Transactional(readOnly = true)
    public CourseResponse getCourseById(String id) {
        Courses course = coursesRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));

        return  coursesMapper.toCourseResponse(course);
    }

    /**
     * Get all courses
     */
    @Transactional(readOnly = true)
    public List<CourseResponse> getAllCourses() {
        List<Courses> courses = coursesRepository.findAll();
        List<CourseResponse> courseResponses = new ArrayList<>();
        for (Courses course : courses) {
            courseResponses.add(coursesMapper.toCourseResponse(course));
        }
        return courseResponses;
    }

    /**
     * Get published courses only
     */
    @Transactional(readOnly = true)
    public List<CourseResponse> getPublishedCourses() {
        List<Courses> courses = coursesRepository.findAll().stream()
                .filter(Courses::isPublished)
                .toList();
        List<CourseResponse> courseResponses = new ArrayList<>();
        for (Courses course : courses) {
            courseResponses.add(coursesMapper.toCourseResponse(course));
        }
        return courseResponses;
    }

    /**
     * Get courses by level
     */
    @Transactional(readOnly = true)
    public PageResponse<CourseResponse> getCoursesByLevel(String level, int page, int size, String sort) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        Sort sortObj = Sort.by(sort, "desc");
        Pageable pageable = PageRequest.of(safePage, safeSize, sortObj);
        Page<Courses> pageData = coursesRepository.findByLevelIgnoreCase(level, pageable);

        List<CourseResponse> items = pageData.getContent()
                .stream()
                .map(coursesMapper::toCourseResponse)
                .toList();

        return PageResponse.<CourseResponse>builder()
                .currentPage(pageData.getNumber())
                .totalPages(pageData.getTotalPages())
                .pageSize(pageData.getSize())
                .totalElements(pageData.getTotalElements())
                .data(items)
                .build();
    }

    /**
     * Update course
     */
    public CourseResponse updateCourse(String id, CourseUpdateRequest courseUpdateRequest, MultipartFile file) throws IOException {
        Courses courseExists = coursesRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));

        courseExists.setTitle(courseUpdateRequest.getTitle());
        courseExists.setDescription(courseUpdateRequest.getDescription());
        courseExists.setLanguage(courseUpdateRequest.getLanguage());
        courseExists.setLevel(courseUpdateRequest.getLevel());
        courseExists.setPublished(courseUpdateRequest.isPublished());
        var imageUrl = fileService.uploadFile(file, MediaType.IMAGE);
        courseExists.setImageUrl(imageUrl.getUrl());
        return coursesMapper.toCourseResponse(coursesRepository.save(courseExists));
    }

    /**
     * Delete course
     */
    public void deleteCourse(String id) {
        if (coursesRepository.existsById(id)) {
            coursesRepository.deleteById(id);
        } else {
            throw new RuntimeException("Course not found with id: " + id);
        }
    }
}





