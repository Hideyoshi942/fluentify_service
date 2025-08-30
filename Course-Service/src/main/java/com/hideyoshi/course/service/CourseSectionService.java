package com.hideyoshi.course.service;

import com.hideyoshi.course.dto.request.CourseSectionRequest;
import com.hideyoshi.course.dto.response.CourseSectionResponse;
import com.hideyoshi.course.entity.CourseSection;
import com.hideyoshi.course.exception.AppException;
import com.hideyoshi.course.exception.ErrorCode;
import com.hideyoshi.course.mapper.CourseSectionMapper;
import com.hideyoshi.course.repository.CourseSectionRepository;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
@Slf4j
@Transactional
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class CourseSectionService {

    CourseSectionRepository courseSectionRepository;
    CourseSectionMapper courseSectionMapper;

    /**
     * Create a new course section
     */
    public CourseSectionResponse createCourseSection(CourseSectionRequest courseSectionRequest) {
        CourseSection courseSectionExist = courseSectionRepository.findByTitle(courseSectionRequest.getTitle());
        if (courseSectionExist != null) {
            throw new AppException(ErrorCode.COURSE_SECTION_ALREADY_EXISTS);
        }
        CourseSection courseSection = courseSectionMapper.toCourseSection(courseSectionRequest);
        return courseSectionMapper.toCourseSectionResponse(courseSectionRepository.save(courseSection));
    }

    /**
     * Get course section by ID
     */
    @Transactional(readOnly = true)
    public CourseSectionResponse getCourseSectionById(String id) {
        var courseSection = courseSectionRepository.findById(id).orElseThrow(() -> new AppException(ErrorCode.COURSE_SECTION_NOT_FOUND));
        return courseSectionMapper.toCourseSectionResponse(courseSection);
    }

    /**
     * Get all course sections
     */
    @Transactional(readOnly = true)
    public List<CourseSectionResponse> getAllCourseSections() {
        List<CourseSection> courseSections = courseSectionRepository.findAll();
        return courseSections.stream()
                .map(courseSectionMapper::toCourseSectionResponse)
                .toList();
    }

    /**
     * Get all course sections with pagination
     */
    @Transactional(readOnly = true)
    public Page<CourseSection> getAllCourseSectionsPaginated(Pageable pageable) {
        return courseSectionRepository.findAll(pageable);
    }

    /**
     * Update course section
     */
    public CourseSectionResponse updateCourseSection(String id, CourseSectionRequest courseSectionRequest) {
        CourseSection courseSectionExist = courseSectionRepository.findByTitle(courseSectionRequest.getTitle());
        if (courseSectionExist != null) {
            throw new AppException(ErrorCode.COURSE_SECTION_ALREADY_EXISTS);
        }
        CourseSection courseSection = courseSectionMapper.toCourseSection(courseSectionRequest);
        return courseSectionMapper.toCourseSectionResponse(courseSectionRepository.save(courseSection));
    }

    /**
     * Delete course section
     */
    public void deleteCourseSection(String id) {
        if (courseSectionRepository.existsById(id)) {
            courseSectionRepository.deleteById(id);
        } else {
            throw new RuntimeException("Course section not found with id: " + id);
        }
    }

    /**
     * Check if course section exists
     */
    @Transactional(readOnly = true)
    public boolean courseSectionExists(String id) {
        return courseSectionRepository.existsById(id);
    }

    /**
     * Get course sections by title
     */
    @Transactional(readOnly = true)
    public List<CourseSection> getCourseSectionsByTitle(String title) {
        return courseSectionRepository.findAll().stream()
                .filter(section -> section.getTitle().toLowerCase().contains(title.toLowerCase()))
                .toList();
    }

    /**
     * Get course sections ordered by order index
     */
    @Transactional(readOnly = true)
    public List<CourseSection> getCourseSectionsOrdered() {
        return courseSectionRepository.findAll().stream()
                .sorted((s1, s2) -> {
                    try {
                        return Integer.compare(Integer.parseInt(s1.getOrderIndex()), Integer.parseInt(s2.getOrderIndex()));
                    } catch (NumberFormatException e) {
                        return s1.getOrderIndex().compareTo(s2.getOrderIndex());
                    }
                })
                .toList();
    }

    public List<CourseSectionResponse> getCourseSectionsByCourseId(String courseId) {
        List<CourseSection> courseSection = courseSectionRepository.findByCourses_Id((courseId));
        if (courseSection == null) {
            throw new AppException(ErrorCode.COURSE_SECTION_NOT_FOUND);
        }

        return courseSection.stream().map(courseSectionMapper::toCourseSectionResponse).toList();
    }
}





