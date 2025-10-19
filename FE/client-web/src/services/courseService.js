import httpClient from "../configurations/httpClient";
import { API_CONFIG } from "../configurations/configuration";
import { GetCourseRequest } from "../dto/requests/course/getCourseRequest";

export const getAllCourses = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.GET_ALL_COURSES);
        return response.data;
    } catch (error) {
        console.error("Error getting all courses:", error);
        throw error;
    }
}

// In-progress courses for Home "Tiếp tục học"
export const getInProgressCourses = async (params = {}) => {
  try {
    const response = await httpClient.courseServiceClient.get(API_CONFIG.IN_PROGRESS_COURSE, { params })
    return response.data
  } catch (error) {
    console.error('Error getting in-progress courses:', error)
    throw error
  }
}

// Suggested courses for Home recommendations
export const getSuggestCourses = async (params = {}) => {
  try {
    const response = await httpClient.courseServiceClient.get(API_CONFIG.SUGGEST_COURSE, { params })
    return response.data
  } catch (error) {
    console.error('Error getting suggested courses:', error)
    throw error
  }
}

// Completed courses
export const getCompletedCourses = async (params = {}) => {
  try {
    const response = await httpClient.courseServiceClient.get(API_CONFIG.COMPLETED_COURSE, { params })
    return response.data
  } catch (error) {
    console.error('Error getting completed courses:', error)
    throw error
  }
}

export const getAllCoursesPublic = async (getCourseRequest) => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.GET_ALL_COURSES_PUBLIC, { params: getCourseRequest.toQueryParams() });
        return response.data;
    } catch (error) {
        console.error("Error getting all courses public:", error);
        throw error;
    }
}

export const getAllCategoriesAndCoursesOfCategory = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.GET_ALL_CATEGORIES_AND_COURSES_OF_CATEGORY);
        return response.data;
    } catch (error) {
        console.error("Error getting all categories and courses of category:", error);
        throw error;
    }
}

export const getAdminCategories = async () => {
    try {
        const response = await httpClient.courseServiceClient.get(API_CONFIG.GET_ADMIN_CATEGORIES);
        return response.data;
    } catch (error) {
        console.error("Error getting admin categories:", error);
        throw error;
    }
}

export const getCourseSectionsByCourseId = async (courseId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_COURSE_SECTIONS_BY_COURSE_ID}/${courseId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting course sections by course ID:", error);
        throw error;
    }
}

export const getLessonsBySectionId = async (sectionId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_LESSONS_BY_SECTION_ID}/${sectionId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting lessons by section ID:", error);
        throw error;
    }
}

export const getLessonById = async (lessonId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_LESSON_BY_ID}/${lessonId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting lesson by ID:", error);
        throw error;
    }
}

export const getExercisesByLessonId = async (lessonId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_EXERCISES_BY_LESSON_ID}/${lessonId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting exercises by lesson ID:", error);
        throw error;
    }
}

export const getExerciseQuestions = async (exerciseId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_EXERCISE_QUESTIONS}/${exerciseId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting exercise questions:", error);
        throw error;
    }
}

export const getExerciseAnswers = async (questionId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_EXERCISE_ANSWERS}/${questionId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting exercise answers:", error);
        throw error;
    }
}

export const getCourseById = async (courseId) => {
    try {
        const response = await httpClient.courseServiceClient.get(`${API_CONFIG.GET_COURSE_BY_ID}/${courseId}`);
        return response.data;
    } catch (error) {
        console.error("Error getting course by ID:", error);
        throw error;
    }
}

export const deleteCourse = async (courseId) => {
    try {
        const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_COURSE}/${courseId}`);
        return response.data;
    } catch (error) {
        console.error("Error deleting course:", error);
        throw error;
    }
}

export const publishCourse = async (courseId) => {
    try {
        const response = await httpClient.courseServiceClient.put(`${API_CONFIG.PUBLISH_COURSE}/${courseId}`);
        return response.data;
    } catch (error) {
        console.error("Error publishing course:", error);
        throw error;
    }
}

export const unpublishCourse = async (courseId) => {
    try {
        const response = await httpClient.courseServiceClient.put(`${API_CONFIG.PUBLISH_COURSE}/${courseId}`);
        return response.data;
    } catch (error) {
        console.error("Error unpublishing course:", error);
        throw error;
    }
}

export const deleteCourseSection = async (sectionId) => {
  try {
    const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_COURSE_SECTION}/${sectionId}`)
    return response.data
  } catch (error) {
    console.error('Error deleting course section:', error)
    throw error
  }
}


export const deleteLesson = async (lessonId) => {
  try {
    const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_LESSON}/${lessonId}`)
    return response.data
  } catch (error) {
    console.error('Error deleting lesson:', error)
    throw error
  }
}


export const deleteExercise = async (exerciseId) => {
  try {
    const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_EXERCISE}/${exerciseId}`)
    return response.data
  } catch (error) {
    console.error('Error deleting exercise:', error)
    throw error
  }
}


export const deleteExerciseQuestion = async (questionId) => {
  try {
    const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_EXERCISE_QUESTION}/${questionId}`)
    return response.data
  } catch (error) {
    console.error('Error deleting exercise question:', error)
    throw error
  }
}


export const deleteExerciseAnswer = async (answerId) => {
  try {
    const response = await httpClient.courseServiceClient.delete(`${API_CONFIG.DELETE_EXERCISE_ANSWER}/${answerId}`)
    return response.data
  } catch (error) {
    console.error('Error deleting exercise answer:', error)
    throw error
  }
}


export const createCourse = async (courseData, file = null) => {
  try {
    let requestData
    
    // Thử các endpoint khác nhau
    const endpoints = [
      API_CONFIG.CREATE_COURSE,
      API_CONFIG.CREATE_COURSE_ALT,
      API_CONFIG.CREATE_COURSE_ADMIN
    ]
    
    console.log('Course data:', courseData)
    console.log('File:', file)
    
    // ALWAYS use FormData for @ModelAttribute compatibility on BE
    const formData = new FormData()
    
    // Thêm các field của course (@ModelAttribute maps form fields)
    Object.keys(courseData || {}).forEach(key => {
      const value = courseData[key]
      if (value !== null && value !== undefined) {
        formData.append(key, value)
      }
    })
    
    // Thêm file nếu có (BE: @RequestPart(value = "file", required = false))
    if (file) {
      formData.append('file', file)
    }
    
    requestData = formData
    console.log('Using multipart/form-data with FormData')
    
    console.log('Request data:', requestData)
    
    // Thử từng endpoint
    for (const endpoint of endpoints) {
      try {
        console.log('Trying endpoint:', endpoint)
        
        const response = await httpClient.courseServiceClient.post(endpoint, requestData, {
          headers: {
            'Content-Type': 'multipart/form-data'
          }
        })
        
        console.log('Success with endpoint:', endpoint)
        console.log('Response:', response)
        return response.data
        
      } catch (endpointError) {
        console.log(`Failed with endpoint ${endpoint}:`, endpointError.message)
        if (endpointError.response?.status === 405) {
          console.log('Method not allowed, trying next endpoint...')
          continue
        }
        // Nếu lỗi khác 405, throw luôn
        throw endpointError
      }
    }
    
    // Nếu tất cả endpoint đều thất bại
    throw new Error('All endpoints failed. Please check backend configuration.')
    
  } catch (error) {
    console.error('Error creating course:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const createExercise = async (exerciseData) => {
  try {
    const response = await httpClient.courseServiceClient.post(API_CONFIG.CREATE_EXERCISE, exerciseData)
    return response.data
  } catch (error) {
    console.error('Error creating exercise:', error)
    throw error
  }
}


export const createExerciseQuestion = async (questionData) => {
  try {
    const formData = new FormData()
    
    // Append required fields
    formData.append('type', questionData.type)
    formData.append('questionText', questionData.questionText)
    formData.append('exerciseId', questionData.exerciseId)
    
    // Append scoreWeight (always present with default value)
    formData.append('scoreWeight', questionData.scoreWeight.toString())
    
    // Append orderIndex (always present)
    formData.append('orderIndex', questionData.orderIndex.toString())
    
    // Always append media and mediaType (even if empty)
    if (questionData.media) {
      formData.append('media', questionData.media)
    } else {
      // Create an empty File object for multipart compatibility
      const emptyFile = new File([''], 'empty.txt', { type: 'text/plain' })
      formData.append('media', emptyFile)
    }
    
    // Always append mediaType
    formData.append('mediaType', questionData.mediaType || '')
    
    // Use axios directly to ensure proper multipart/form-data handling
    const response = await httpClient.courseServiceClient.post(API_CONFIG.CREATE_EXERCISE_QUESTION, formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      },
      transformRequest: [(data) => data] // Prevent axios from transforming FormData
    })
    return response.data
  } catch (error) {
    console.error('Error creating exercise question:', error)
    throw error
  }
}


export const createExerciseAnswer = async (answerData) => {
  try {
    const response = await httpClient.courseServiceClient.post(API_CONFIG.CREATE_EXERCISE_ANSWER, answerData)
    return response.data
  } catch (error) {
    console.error('Error creating exercise answer:', error)
    throw error
  }
}


export const updateExerciseAnswer = async (answerId, answerData) => {
  try {
    const response = await httpClient.courseServiceClient.put(`${API_CONFIG.UPDATE_EXERCISE_ANSWER}/${answerId}`, answerData)
    return response.data
  } catch (error) {
    console.error('Error updating exercise answer:', error)
    throw error
  }
}


export const createCourseSection = async (sectionData) => {
  try {
    const response = await httpClient.courseServiceClient.post(API_CONFIG.CREATE_COURSE_SECTION, sectionData)
    return response.data
  } catch (error) {
    console.error('Error creating course section:', error)
    throw error
  }
}


export const createLesson = async (lessonData, media = null, mediaType = null) => {
  try {

    // Always send multipart/form-data to match LessonCreateRequest (Spring expects Multipart)
    const formData = new FormData()
    
    // Add lesson data fields - @ModelAttribute requires all fields to be present
    formData.append('title', lessonData.title || '')
    formData.append('content', lessonData.content || '')
    formData.append('orderIndex', String(lessonData.orderIndex || 1))
    formData.append('durationSec', String(lessonData.durationSec || ''))
    formData.append('courseSectionId', lessonData.courseSectionId || '')
    
    // Add media file and type ONLY when provided
    if (media && media instanceof File) {
      formData.append('media', media)
      // Append mediaType only when media exists or mediaType provided
      if (mediaType) {
        formData.append('mediaType', mediaType)
      }
    } else if (mediaType) {
      // In case BE allows mediaType without file
      formData.append('mediaType', mediaType)
    }

    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.CREATE_LESSON,
      formData,
      { headers: { 'Content-Type': 'multipart/form-data' } }
    )
    console.log('Lesson created successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error creating lesson:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateCourse = async (courseId, courseData, file = null) => {
  try {
    // Build payload aligned with CourseUpdateRequest
    const payload = {
      title: courseData.title ?? '',
      description: courseData.description ?? '',
      language: courseData.language ?? '',
      imageUrl: courseData.imageUrl ?? '',
      level: courseData.level ?? '',
      isPublished: !!courseData.isPublished
    }

    // Always use multipart/form-data because of @RequestPart on BE
    const formData = new FormData()
    const jsonBlob = new Blob([JSON.stringify(payload)], { type: 'application/json' })
    formData.append('courseUpdateRequest', jsonBlob)
    if (file instanceof File) {
      formData.append('file', file)
    }
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_COURSE}/${courseId}`,
      formData,
      { headers: { 'Content-Type': 'multipart/form-data' } }
    )

    return response.data
  } catch (error) {
    console.error('Error updating course:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateCourseSection = async (sectionId, sectionData) => {
  try {
    console.log('Updating course section:', sectionId, sectionData)
    
    // Gọi API PUT để cập nhật course section
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_COURSE_SECTION}/${sectionId}`, 
      sectionData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('Course section updated successfully:', response)
    return response.data
    
  } catch (error) {
    console.error('Error updating course section:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateLesson = async (lessonId, lessonData, media = null, mediaType = null) => {
  try {
    console.log('Updating lesson with data:', {
      lessonId,
      lessonData,
      media: media ? `${media.name} (${media.size} bytes)` : 'null',
      mediaType
    })

    const title = lessonData?.title ?? ''
    const content = lessonData?.content ?? ''
    const orderIndex = lessonData?.orderIndex != null ? String(lessonData.orderIndex) : ''
    const durationSec = lessonData?.durationSec != null ? lessonData.durationSec : null

    // Always send multipart/form-data to match LessonUpdateRequest (Spring expects Multipart)
    const formData = new FormData()
    
    // Add all required fields for @ModelAttribute based on LessonUpdateRequest DTO
    formData.append('title', title)
    formData.append('content', content || '')
    formData.append('orderIndex', orderIndex)
    
    // durationSec should be sent as integer or null, not string
    if (durationSec !== null && durationSec !== undefined) {
      formData.append('durationSec', durationSec.toString())
    } else {
      formData.append('durationSec', '')
    }
    
    // Add media file and type - ensure proper multipart format
    if (media && media instanceof File) {
      formData.append('media', media)
      console.log('Adding media file:', media.name, 'Type:', media.type)
    } else {
      // Send empty file for @ModelAttribute compatibility when no new media
      const emptyFile = new File([''], '', { type: 'application/octet-stream' })
      formData.append('media', emptyFile)
      console.log('No new media file, sending empty file')
    }
    
    // Always append mediaType (empty string if no new media selected)
    formData.append('mediaType', mediaType || '')
    console.log('Adding mediaType:', mediaType || 'empty string')

    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_LESSON}/${lessonId}`,
      formData,
      { headers: { 'Content-Type': 'multipart/form-data' } }
    )
    console.log('Lesson updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error updating lesson:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateExercise = async (exerciseId, exerciseData) => {
  try {
    console.log('Updating exercise:', exerciseId, exerciseData)
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_EXERCISE}/${exerciseId}`,
      exerciseData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    console.log('Exercise updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error updating exercise:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateExerciseQuestion = async (questionId, questionData) => {
  try {
    console.log('Updating exercise question:', questionId, questionData)
    
    const formData = new FormData()
    
    // Append required fields
    formData.append('type', questionData.type)
    formData.append('questionText', questionData.questionText)
    
    // Append scoreWeight (always present with default value)
    formData.append('scoreWeight', questionData.scoreWeight.toString())
    
    // Append orderIndex (always present)
    formData.append('orderIndex', questionData.orderIndex.toString())
    
    // Always append media and mediaType (even if empty)
    if (questionData.media) {
      formData.append('media', questionData.media)
    } else {
      // Create an empty File object for multipart compatibility
      const emptyFile = new File([''], 'empty.txt', { type: 'text/plain' })
      formData.append('media', emptyFile)
    }
    
    // Always append mediaType
    formData.append('mediaType', questionData.mediaType || '')
    
    // Use axios directly to ensure proper multipart/form-data handling
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_EXERCISE_QUESTION}/${questionId}`,
      formData,
      {
        headers: {
          'Content-Type': 'multipart/form-data'
        },
        transformRequest: [(data) => data] // Prevent axios from transforming FormData
      }
    )
    console.log('Exercise question updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error updating exercise question:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const updateExerciseQuestionWithMedia = async (questionId, formData) => {
  try {
    console.log('Updating exercise question with media:', questionId)
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.UPDATE_EXERCISE_QUESTION_WITH_MEDIA}/${questionId}/with-media`,
      formData,
      {
        headers: {
          'Content-Type': 'multipart/form-data'
        }
      }
    )
    console.log('Exercise question with media updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error updating exercise question with media:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const enrollCourse = async (courseId) => {
  try {
    console.log('Enrolling in course:', courseId)
    
    const enrollmentRequest = {
      courseId: courseId
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.ENROLL_COURSE,
      enrollmentRequest,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('Course enrolled successfully:', response)
    return response.data
  } catch (error) {
    console.error('Error enrolling in course:', error)
    console.error('Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const validateEnrollCourse = async (courseId) => {
  try {
    console.log('🔍 Validating enrollment for course:', courseId)
    
    const response = await httpClient.courseServiceClient.get(
      `${API_CONFIG.VALIDATE_ENROLL_COURSE}/${courseId}`,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('📋 Enrollment validation response:', response)
    console.log('📋 Response data:', response.data)
    
    // Handle different possible response formats
    if (response.data) {
      // Format 1: { code: 0, result: boolean }
      if (response.data.code === 0 && typeof response.data.result === 'boolean') {
        console.log('✅ Format 1 - result:', response.data.result)
        return response.data.result
      }
      
      // Format 2: { code: 0, data: boolean }
      if (response.data.code === 0 && typeof response.data.data === 'boolean') {
        console.log('✅ Format 2 - data:', response.data.data)
        return response.data.data
      }
      
      // Format 3: Direct boolean response
      if (typeof response.data === 'boolean') {
        console.log('✅ Format 3 - direct boolean:', response.data)
        return response.data
      }
      
      // Format 4: { enrolled: boolean }
      if (typeof response.data.enrolled === 'boolean') {
        console.log('✅ Format 4 - enrolled:', response.data.enrolled)
        return response.data.enrolled
      }
      
      // Format 5: { isEnrolled: boolean }
      if (typeof response.data.isEnrolled === 'boolean') {
        console.log('✅ Format 5 - isEnrolled:', response.data.isEnrolled)
        return response.data.isEnrolled
      }
      
      console.warn('⚠️ Unknown response format:', response.data)
      return false
    }
    
    throw new Error('Invalid response format')
  } catch (error) {
    console.error('❌ Error validating enrollment:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    
    // Return false by default if there's an error
    return false
  }
}

// Lesson Progress APIs
export const createLessonProgress = async (lessonId) => {
  try {
    console.log('🎯 Creating lesson progress for lesson:', lessonId)
    
    const requestData = {
      lessonId: lessonId
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.CREATE_LESSON_PROGRESS,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ Lesson progress created successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error creating lesson progress:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const completeLessonProgress = async (lessonId) => {
  try {
    console.log('🏁 Completing lesson progress for lesson:', lessonId)
    
    const requestData = {
      lessonId: lessonId
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.COMPLETE_LESSON_PROGRESS,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ Lesson progress completed successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error completing lesson progress:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const getLessonProgressStatus = async (lessonId) => {
  try {
    console.log('🔍 Getting lesson progress status for lesson:', lessonId)
    
    const response = await httpClient.courseServiceClient.get(
      `${API_CONFIG.STATUS_LESSON_PROGRESS}/${lessonId}`,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ Lesson progress status retrieved successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error getting lesson progress status:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const createUserExerciseAttempt = async (exerciseId) => {
  try {
    console.log('🎯 Creating user exercise attempt for exercise:', exerciseId)
    
    const requestData = {
      exerciseId: exerciseId
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.USER_EXERCISE_ATTEMPT_CREATE,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User exercise attempt created successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error creating user exercise attempt:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const updateUserExerciseAttempt = async (userExerciseAttemptId, submittedAt, rawScore, durationSec) => {
  try {
    console.log('📝 Updating user exercise attempt:', userExerciseAttemptId)
    
    const requestData = {
      submittedAt: submittedAt,
      rawScore: rawScore,
      durationSec: durationSec
    }
    
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.USER_EXERCISE_ATTEMPT_UPDATE}/${userExerciseAttemptId}`,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User exercise attempt updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error updating user exercise attempt:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const createUserExerciseResult = async (exerciseId, score, feedBackText, lastAttemptId, attemptsCount = 1) => {
  try {
    console.log('🏆 Creating user exercise result for exercise:', exerciseId)
    
    const requestData = {
      exerciseId: exerciseId,
      score: score,
      feedBackText: feedBackText || null,
      lastAttemptId: lastAttemptId || null,
      attemptsCount: attemptsCount
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.USER_EXERCISE_RESULT_CREATE,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User exercise result created successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error creating user exercise result:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const updateUserExerciseResult = async (userExerciseResultId, score, feedBackText, lastAttemptId, attemptsCount = 1) => {
  try {
    console.log('📊 Updating user exercise result:', userExerciseResultId)
    
    const requestData = {
      score: score,
      feedBackText: feedBackText || null,
      lastAttemptId: lastAttemptId || null,
      attemptsCount: attemptsCount
    }
    
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.USER_EXERCISE_RESULT_UPDATE}/${userExerciseResultId}`,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User exercise result updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error updating user exercise result:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const createUserQuestionAttempt = async (attemptId, questionId, userAnswerText, correct, scoreEarned, feedbackText = null) => {
  try {
    console.log('❓ Creating user question attempt for question:', questionId)
    
    const requestData = {
      attemptId: attemptId,
      questionId: questionId,
      userAnswerText: userAnswerText,
      correct: correct,
      scoreEarned: scoreEarned,
      feedbackText: feedbackText || null
    }
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.USER_QUESTION_ATTEMPT_CREATE,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User question attempt created successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error creating user question attempt:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

export const updateUserQuestionAttempt = async (userQuestionAttemptId, userAnswerText, correct, scoreEarned, feedbackText = null) => {
  try {
    console.log('📝 Updating user question attempt:', userQuestionAttemptId)
    
    const requestData = {
      userAnswerText: userAnswerText,
      correct: correct,
      scoreEarned: scoreEarned,
      feedbackText: feedbackText || null
    }
    
    const response = await httpClient.courseServiceClient.put(
      `${API_CONFIG.USER_QUESTION_ATTEMPT_UPDATE}/${userQuestionAttemptId}`,
      requestData,
      {
        headers: {
          'Content-Type': 'application/json'
        }
      }
    )
    
    console.log('✅ User question attempt updated successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error updating user question attempt:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}


export const importExerciseQuestions = async (exerciseId, file) => {
  try {
    console.log('📥 Importing exercise questions for exercise:', exerciseId)
    console.log('📁 File details:', {
      name: file.name,
      size: file.size,
      type: file.type
    })
    
    const formData = new FormData()
    formData.append('file', file)
    
    const response = await httpClient.courseServiceClient.post(
      API_CONFIG.CREATE_IMPORT_EXERCISE_QUESTION,
      formData,
      {
        params: {
          exerciseId: exerciseId
        },
        headers: {
          'Content-Type': 'multipart/form-data'
        }
      }
    )
    
    console.log('✅ Exercise questions imported successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error importing exercise questions:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

// Get my exercise results
export const getMyExerciseResults = async () => {
  try {
    console.log('🔄 Getting my exercise results...')
    
    const response = await httpClient.courseServiceClient.get(
      API_CONFIG.USER_EXERCISE_GET_MY_EXERCISE_RESULT
    )
    
    console.log('✅ My exercise results retrieved successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error getting my exercise results:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

// Get my enrolled courses
export const getMyEnrolledCourses = async () => {
  try {
    console.log('🔄 Getting my enrolled courses...')
    
    const response = await httpClient.courseServiceClient.get(
      API_CONFIG.My_ENROLL_COURSE
    )
    
    console.log('✅ My enrolled courses retrieved successfully:', response)
    return response.data
  } catch (error) {
    console.error('❌ Error getting my enrolled courses:', error)
    console.error('❌ Error details:', {
      message: error.message,
      status: error.response?.status,
      statusText: error.response?.statusText,
      data: error.response?.data,
      config: error.config
    })
    throw error
  }
}

