<template>
  <div class="min-h-screen flex flex-col bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
    <!-- Header -->
    <DashboardHeader
      :user="userProfile"
      :streak="learningStreak"
      :last-study-date="userProfile.lastStudyDate"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />

    <!-- Main Content -->
    <main class="flex-1">
      <!-- Hero Section -->
      <section class="bg-gradient-to-r from-purple-600 to-blue-600 text-white py-12">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="text-center">
            <h1 class="text-4xl font-bold mb-4">Khám phá lộ trình học của bạn</h1>
            <p class="text-xl text-purple-100 mb-8">Khám phá khóa học phù hợp với bạn</p>
            
            <!-- Search Bar -->
            <div class="max-w-2xl mx-auto">
              <div class="relative">
                <input
                  v-model="searchQuery"
                  @keyup.enter="handleSearch"
                  type="text"
                  placeholder="Tìm kiếm khóa học, chủ đề, hoặc kỹ năng..."
                  class="w-full px-6 py-4 text-gray-800 rounded-lg shadow-lg focus:outline-none focus:ring-2 focus:ring-purple-300"
                  :disabled="isLoading"
                />
                <button 
                  @click="handleSearch"
                  class="absolute right-2 top-2 p-2 bg-purple-600 text-white rounded-md hover:bg-purple-700 transition-colors"
                  :disabled="isLoading"
                >
                  <Icon v-if="isLoading" name="SpinnerIcon" icon-class="w-5 h-5 animate-spin" />
                  <Icon v-else name="SearchIcon" icon-class="w-5 h-5" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Featured Courses (1) -->
      <section id="featured" v-if="showFeatured && !isLoading && !error && featuredCourses.length > 0" class="py-12 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-8">
            <h2 class="text-2xl font-bold text-gray-800">Khóa học nổi bật</h2>
            <router-link :to="{ path: '/courses-all', query: { section: 'featured' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">Xem tất cả →</router-link>
          </div>
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <CourseCard
              v-for="course in featuredCourses"
              :key="course.id"
              :course="course"
              :view-mode="'grid'"
              :featured="true"
              @enroll="handleEnroll"
              @resume="handleResume"
              @preview="handlePreview"
            />
          </div>
        </div>
      </section>

      <!-- Course Categories -->
      <section class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold text-gray-800">Danh mục khóa học</h2>
            <button v-if="categories.length > 6" @click="showAllCategories = !showAllCategories" class="text-purple-600 hover:text-purple-700 font-medium">
              {{ showAllCategories ? 'Hiển thị ít hơn' : 'Hiển thị tất cả' }}
            </button>
          </div>
          
          <!-- Loading state for categories -->
          <div v-if="isLoadingCategories" class="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-6 gap-4">
            <div v-for="i in 6" :key="i" class="p-4 bg-white rounded-lg shadow-sm animate-pulse">
              <div class="w-12 h-12 mx-auto mb-3 rounded-lg bg-gray-200"></div>
              <div class="h-4 bg-gray-200 rounded mb-2"></div>
              <div class="h-3 bg-gray-200 rounded w-3/4 mx-auto"></div>
            </div>
          </div>
          
          <!-- Categories grid -->
          <div v-else class="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-6 gap-4">
            <button
              v-for="category in displayedCategories"
              :key="category.id"
              @click="selectCategory(category)"
              class="p-4 bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 text-center"
              :class="{ 'ring-2 ring-purple-500 bg-purple-50': selectedCategory?.id === category.id }"
            >
              <div class="w-12 h-12 mx-auto mb-3 rounded-lg flex items-center justify-center"
                   :class="category.bgColor">
                <Icon :name="category.icon" icon-class="w-6 h-6 text-white" />
              </div>
              <p class="text-sm font-medium text-gray-700">{{ category.name }}</p>
              <p class="text-xs text-gray-500">{{ category.courseCount }} khóa học</p>
            </button>
          </div>
        </div>
      </section>

      <!-- Course Filters -->
      <section class="py-6 bg-white border-b border-gray-100">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex flex-wrap items-center gap-4">
            <div class="flex items-center gap-2">
              <span class="text-sm font-medium text-gray-700">Thời gian tạo:</span>
              <select v-model="selectedDuration" class="px-3 py-1 border border-gray-300 rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-purple-500 appearance-none pr-10">
                <option value="">Bất kỳ</option>
                <option value="short">Trong ngày</option>
                <option value="medium">Trong tuần</option>
                <option value="long">Trong tháng</option>
              </select>
              <div class="relative">
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>
            
            <div class="flex items-center gap-2">
              <span class="text-sm font-medium text-gray-700">Sắp xếp theo:</span>
              <select v-model="sortBy" class="px-3 py-1 border border-gray-300 rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-purple-500 appearance-none pr-10">
                <option value="newest">Mới nhất</option>
                <option value="oldest">Cũ nhất</option>
              </select>
              <div class="relative">
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>
            
            <button 
              v-if="hasActiveFilters"
              @click="clearFilters" 
              class="text-sm text-purple-600 hover:text-purple-700 font-medium"
            >
              Xóa bộ lọc
            </button>
          </div>
        </div>
      </section>

      <!-- Suggested Courses (2) -->
      <section id="suggested" v-if="showSuggested && suggestedCourses.length" class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold text-gray-800">Gợi ý cho bạn</h2>
            <router-link :to="{ path: '/courses-all', query: { section: 'suggested' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">Xem tất cả →</router-link>
          </div>
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <CourseCard
              v-for="course in suggestedCourses"
              :key="course.id"
              :course="course"
              :view-mode="'grid'"
              @resume="handleResume"
              @preview="handlePreview"
            />
          </div>
        </div>
      </section>

      <!-- Course Grid (3: Tất cả khóa học) -->
      <section id="all" v-if="showAll" class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold text-gray-800">
              {{ selectedCategory ? selectedCategory.name : 'Tất cả khóa học' }}
              <span class="text-lg font-normal text-gray-500">({{ filteredCourses.length }} khóa học)</span>
              <span v-if="searchQuery" class="text-sm font-normal text-purple-600 ml-2">
                - Kết quả tìm kiếm cho "{{ searchQuery }}"
              </span>
            </h2>
            <router-link :to="{ path: '/courses-all', query: { section: 'all' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">Xem tất cả →</router-link>
          </div>

          <!-- Loading State -->
          <div v-if="isLoading" class="text-center py-12">
            <div class="w-16 h-16 mx-auto mb-4 border-4 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
            <h3 class="text-xl font-semibold text-gray-700 mb-2">Đang tải khóa học...</h3>
            <p class="text-gray-500">Vui lòng chờ trong giây lát</p>
          </div>

          <!-- Error State -->
          <div v-else-if="error" class="text-center py-12">
            <div class="w-24 h-24 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
              <Icon name="ExclamationTriangleIcon" icon-class="w-12 h-12 text-red-500" />
            </div>
            <h3 class="text-xl font-semibold text-gray-700 mb-2">Có lỗi xảy ra</h3>
            <p class="text-gray-500 mb-6">{{ error }}</p>
            <button @click="fetchCourses" class="px-6 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors">
              Thử lại
            </button>
          </div>

          <!-- Course Cards -->
          <div v-else-if="filteredCourses.length > 0" :class="viewMode === 'grid' ? 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6' : 'space-y-4'">
            <CourseCard
              v-for="course in filteredCourses"
              :key="course.id"
              :course="course"
              :view-mode="viewMode"
              @enroll="handleEnroll"
              @resume="handleResume"
              @preview="handlePreview"
            />
          </div>

          <!-- Empty State -->
          <div v-else class="text-center py-12">
            <div class="w-24 h-24 mx-auto mb-4 bg-gray-100 rounded-full flex items-center justify-center">
              <Icon name="BookOpenIcon" icon-class="w-12 h-12 text-gray-400" />
            </div>
            <h3 class="text-xl font-semibold text-gray-700 mb-2">
              {{ searchQuery ? 'Không tìm thấy khóa học' : 'Không có khóa học' }}
            </h3>
            <p class="text-gray-500 mb-6">
              <span v-if="searchQuery">
                Không tìm thấy khóa học nào phù hợp với từ khóa "{{ searchQuery }}". Hãy thử từ khóa khác.
              </span>
              <span v-else-if="hasActiveFilters">
                Hãy điều chỉnh tìm kiếm hoặc bộ lọc để tìm được khóa học bạn muốn.
              </span>
              <span v-else>
                Hiện tại chưa có khóa học nào. Vui lòng quay lại sau.
              </span>
            </p>
            <div class="flex gap-3 justify-center">
              <button 
                v-if="hasActiveFilters"
                @click="clearFilters" 
                class="px-6 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors"
              >
                Xóa bộ lọc
              </button>
              <button 
                v-if="searchQuery"
                @click="searchQuery = ''; fetchCourses()" 
                class="px-6 py-2 bg-gray-600 text-white rounded-lg hover:bg-gray-700 transition-colors"
              >
                Xóa tìm kiếm
              </button>
            </div>
          </div>
        </div>
      </section>

      <!-- In-Progress Courses (4) -->
      <section id="inprogress" v-if="showInProgress && inProgressCourses.length" class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold text-gray-800">Đang học</h2>
            <router-link :to="{ path: '/courses-all', query: { section: 'inprogress' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">Xem tất cả →</router-link>
          </div>
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <CourseCard
              v-for="course in inProgressCourses"
              :key="course.id"
              :course="course"
              :view-mode="'grid'"
              @resume="handleResume"
              @preview="handlePreview"
            />
          </div>
        </div>
      </section>

      <!-- Completed Courses (5) -->
      <section id="completed" v-if="showCompleted && completedCourses.length" class="py-8 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold text-gray-800">Đã hoàn thành</h2>
            <router-link :to="{ path: '/courses-all', query: { section: 'completed' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">Xem tất cả →</router-link>
          </div>
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <CourseCard
              v-for="course in completedCourses"
              :key="course.id"
              :course="course"
              :view-mode="'grid'"
              @preview="handlePreview"
            />
          </div>
        </div>
      </section>

      
    </main>

    <!-- Footer -->
    <AppFooter />
    
    <!-- Notification Toast -->
    <NotificationToast
      :show="showNotification"
      :type="notificationData.type"
      :title="notificationData.title"
      :message="notificationData.message"
      @close="closeNotification"
    />

    <!-- Course Preview Modal -->
    <CoursePreviewModal
      :show="showPreviewModal"
      :course="selectedCourse"
      @close="closePreviewModal"
      @enroll="handleEnroll"
      @view-detail="handleViewDetail"
    />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import CourseCard from '../components/courses/CourseCard.vue'
import CoursePreviewModal from '../components/courses/CoursePreviewModal.vue'
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getAllCoursesPublic, getAllCategoriesAndCoursesOfCategory, getCourseSectionsByCourseId, enrollCourse, validateEnrollCourse, getInProgressCourses, getCompletedCourses, getSuggestCourses } from '../services/courseService'
import { GetCourseRequest } from '../dto/requests/course/getCourseRequest'

const router = useRouter()
const route = useRoute()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// User profile data - real avatar only, fallback to initials when missing
const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || '',
      level: userStore.userLevel || '',
      xp: userStore.userProgress || 0,
      avatar: userStore.userAvatar || null,
      lastStudyDate: new Date()
    }
  }
  return {
    name: '',
    level: '',
    xp: 0,
    avatar: null,
    lastStudyDate: new Date()
  }
})

// Learning streak - use store data or fallback
const learningStreak = computed(() => userStore.userStreak || 12)

// Search and filters
const searchQuery = ref('')
const section = ref('')
const selectedCategory = ref(null)
const selectedDuration = ref('')
const sortBy = ref('newest')
const viewMode = ref('grid')
const showAllCategories = ref(false)

// API states
const isLoading = ref(false)
const isLoadingCategories = ref(false)
const error = ref(null)

// Preview modal state
const showPreviewModal = ref(false)
const selectedCourse = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Course categories - will be populated from API
const categories = ref([])
const inProgressCourses = ref([])
const completedCourses = ref([])
const suggestedCourses = ref([])

// Fetch categories from API
const fetchCategories = async () => {
  try {
    isLoadingCategories.value = true
    
    const response = await getAllCategoriesAndCoursesOfCategory()
    
    if (response.code === 0 && response.result) {
      // Transform API response to match component structure
      categories.value = response.result.map((category, index) => ({
        id: index + 1,
        name: category.theme || category.name,
        icon: getCategoryIcon(category.theme || category.name),
        bgColor: getCategoryColor(category.theme || category.name),
        courseCount: category.count || 0
      }))
    } else {
      throw new Error('Invalid categories response format')
    }
  } catch (err) {
    console.error('Error fetching categories:', err)
    showErrorNotification('Lỗi tải danh mục', 'Không thể tải danh sách danh mục khóa học.')
  } finally {
    isLoadingCategories.value = false
  }
}

// Helper functions for category icons and colors
const getCategoryIcon = (themeName) => {
  const iconMap = {
    'Grammar': 'BookOpenIcon',
    'Vocabulary': 'BookOpenIcon',
    'Speaking': 'MicrophoneIcon',
    'Listening': 'GlobeAltIcon',
    'Writing': 'DocumentTextIcon',
    'Business': 'ChartBarIcon',
    'Travel': 'GlobeAltIcon',
    'Academic': 'StarIcon'
  }
  return iconMap[themeName] || 'BookOpenIcon'
}

const getCategoryColor = (themeName) => {
  const colorMap = {
    'Grammar': 'bg-blue-500',
    'Vocabulary': 'bg-green-500',
    'Speaking': 'bg-purple-500',
    'Listening': 'bg-orange-500',
    'Writing': 'bg-red-500',
    'Business': 'bg-indigo-500',
    'Travel': 'bg-teal-500',
    'Academic': 'bg-pink-500'
  }
  return colorMap[themeName] || 'bg-gray-500'
}

// Courses data - will be populated from API
const courses = ref([])

// Fetch courses from API
const fetchCourses = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    const request = new GetCourseRequest(
      searchQuery.value, // keyword
      0, // pageNum
      50, // pageSize - increased to get more courses
      'createdAt' // sortField
    )
    
    const response = await getAllCoursesPublic(request)
    
    if (response.code === 0 && response.result?.content) {
      // Transform API response to match component structure
      courses.value = response.result.content.map(course => ({
        id: course.id,
        title: course.title,
        description: course.description,
        image: course.imageUrl,
        category: course.theme,
        level: course.level || 'Beginner',
        tags: [course.theme, course.level, course.language].filter(Boolean), // Filter out null/undefined values
        language: course.language,
        published: course.published,
        createdAt: course.createdAt
      }))
    } else {
      throw new Error('Invalid response format')
    }

    // Check enrollment status for all courses
    await checkEnrollmentStatusForCourses()
  } catch (err) {
    console.error('Error fetching courses:', err)
    error.value = err.message || 'Failed to fetch courses'
    showErrorNotification('Lỗi tải khóa học', 'Không thể tải danh sách khóa học. Vui lòng thử lại.')
  } finally {
    isLoading.value = false
  }
}

// Computed properties
const displayedCategories = computed(() => {
  return showAllCategories.value ? categories.value : categories.value.slice(0, 6)
})

const filteredCourses = computed(() => {
  let filtered = courses.value

  // Search filter
  if (searchQuery.value) {
    const query = searchQuery.value.toLowerCase()
    filtered = filtered.filter(course => 
      course.title.toLowerCase().includes(query) ||
      course.description.toLowerCase().includes(query) ||
      course.tags.some(tag => tag.toLowerCase().includes(query))
    )
  }

  // Category filter
  if (selectedCategory.value) {
    filtered = filtered.filter(course => course.category === selectedCategory.value.name)
  }

  // Time filter
  if (selectedDuration.value) {
    const now = new Date()
    
    switch (selectedDuration.value) {
      case 'short': // Today
        const today = new Date(now.getFullYear(), now.getMonth(), now.getDate())
        filtered = filtered.filter(course => {
          const courseCreated = new Date(course.createdAt)
          return courseCreated >= today
        })
        break
      case 'medium': // This week
        const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000)
        filtered = filtered.filter(course => {
          const courseCreated = new Date(course.createdAt)
          return courseCreated >= weekAgo
        })
        break
      case 'long': // This month
        const monthAgo = new Date(now.getFullYear(), now.getMonth(), 1)
        filtered = filtered.filter(course => {
          const courseCreated = new Date(course.createdAt)
          return courseCreated >= monthAgo
        })
        break
    }
  }

  // Sort courses
  filtered.sort((a, b) => {
    switch (sortBy.value) {
      case 'newest':
        return new Date(b.createdAt) - new Date(a.createdAt)
      case 'oldest':
        return new Date(a.createdAt) - new Date(b.createdAt)
      default:
        return new Date(b.createdAt) - new Date(a.createdAt)
    }
  })

  // Pick up to 3 random courses for display
  if (filtered.length <= 3) return filtered
  const shuffled = [...filtered]
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
  }
  return shuffled.slice(0, 3)
})

const featuredCourses = computed(() => {
  const list = courses.value.filter(course => course.featured)
  if (list.length <= 3) return list
  const shuffled = [...list]
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
  }
  return shuffled.slice(0, 3)
})

// Control which blocks to show based on query `section`
const showFeatured = computed(() => !section.value || section.value === 'featured')
const showSuggested = computed(() => !section.value || section.value === 'suggested')
const showAll = computed(() => !section.value || section.value === 'all')
const showInProgress = computed(() => !section.value || section.value === 'inprogress')
const showCompleted = computed(() => !section.value || section.value === 'completed')

// Check if any filters are active
const hasActiveFilters = computed(() => {
  return !!(
    searchQuery.value ||
    selectedCategory.value ||
    selectedDuration.value ||
    sortBy.value !== 'newest'
  )
})

// Methods
const selectCategory = (category) => {
  selectedCategory.value = selectedCategory.value?.id === category.id ? null : category
}

const checkEnrollmentStatusForCourses = async () => {
  try {
    console.log('🔍 Checking enrollment status for all courses:', courses.value.length)
    // Check enrollment status for all courses
    for (const course of courses.value) {
      try {
        console.log(`🔍 Checking course: ${course.title} (ID: ${course.id})`)
        const enrolled = await validateEnrollCourse(course.id)
        course.enrolled = enrolled
        
        // If enrolled, try to get progress information
        if (enrolled) {
          // You can add progress fetching logic here if available
          course.progress = 0 // Default progress
          course.lessonsCompleted = 0 // Default lessons completed
        }
        
        console.log(`✅ Course ${course.title} enrollment status:`, enrolled)
      } catch (error) {
        console.error(`❌ Error checking enrollment for course ${course.id}:`, error)
        course.enrolled = false
        course.progress = 0
        course.lessonsCompleted = 0
      }
    }
    console.log('🏁 All courses enrollment check completed')
  } catch (error) {
    console.error('❌ Error checking enrollment status for courses:', error)
  }
}

// Validate enrollment for a provided course list (used for suggested)
async function validateEnrollmentForList(list) {
  try {
    const validated = []
    for (const c of list) {
      try {
        const enrolled = await validateEnrollCourse(c.id)
        validated.push({ ...c, enrolled })
      } catch {
        validated.push({ ...c, enrolled: false })
      }
    }
    return validated
  } catch {
    return list.map(c => ({ ...c, enrolled: false }))
  }
}

const clearFilters = () => {
  searchQuery.value = ''
  selectedCategory.value = null
  selectedDuration.value = ''
  sortBy.value = 'newest'
  section.value = '' // Reset to show all sections
  // Refetch courses when clearing filters
  fetchCourses()
}

const handleEnroll = async (course) => {
  try {
    console.log('Enrolling in course:', course.title)
    showSuccessNotification('Đang đăng ký...', `Đang đăng ký khóa học ${course.title}...`)
    
    // Call enroll API
    await enrollCourse(course.id)
    
    // Update local state
    course.enrolled = true
    course.progress = 0
    
    // Show success notification
    showSuccessNotification('Đăng ký thành công!', `Bạn đã đăng ký khóa học ${course.title} thành công.`)
    
    // Navigate to learning page
    router.push({
      name: 'CourseLearning',
      params: { courseId: course.id }
    })
  } catch (error) {
    console.error('Error enrolling in course:', error)
    
    // Show error notification
    const errorMessage = error.response?.data?.message || error.message || 'Có lỗi xảy ra khi đăng ký khóa học'
    showErrorNotification('Lỗi đăng ký', errorMessage)
  }
}

const handleResume = async (course) => {
  try {
    console.log('Resuming course:', course.title)
    showSuccessNotification('Đang đăng ký...', `Đang đăng ký khóa học ${course.title}...`)
    
    // Call enroll API
    await enrollCourse(course.id)
    
    // Show success notification
    showSuccessNotification('Đăng ký thành công!', `Bạn đã đăng ký khóa học ${course.title} thành công.`)
    
    // Navigate to course learning page
    router.push({
      name: 'CourseLearning',
      params: { courseId: course.id }
    })
  } catch (error) {
    console.error('Error enrolling in course:', error)
    
    // Show error notification
    const errorMessage = error.response?.data?.message || error.message || 'Có lỗi xảy ra khi đăng ký khóa học'
    showErrorNotification('Lỗi đăng ký', errorMessage)
  }
}

const handlePreview = (course) => {
  console.log('Previewing course:', course.title)
  selectedCourse.value = course
  showPreviewModal.value = true
}

const handleLogout = () => {
  removeToken()
  userStore.clearUser()
  router.push('/login')
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  notificationStore.markAsRead(notification.id)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read')
  notificationStore.markAllAsRead()
}

const handleViewAllNotifications = () => {
  console.log('View all notifications')
}

const toggleNotifications = () => {
  console.log('Toggle notifications')
}

const showSuccessNotification = (title, message) => {
  notificationData.value = {
    type: 'success',
    title,
    message
  }
  showNotification.value = true
}

const showErrorNotification = (title, message) => {
  notificationData.value = {
    type: 'error',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

const closePreviewModal = () => {
  showPreviewModal.value = false
  selectedCourse.value = null
}

const handleViewDetail = (course) => {
  router.push({
    name: 'CourseDetail',
    params: { id: course.id }
  })
}

const handleSearch = async () => {
  if (searchQuery.value.trim()) {
    // Scroll to the all courses section
    section.value = 'all'
    // Show loading notification
    showSuccessNotification('Đang tìm kiếm...', `Tìm kiếm khóa học với từ khóa: "${searchQuery.value}"`)
    // Fetch courses with the search query
    await fetchCourses()
    // Scroll to the section
    requestAnimationFrame(() => {
      const el = document.getElementById('all')
      if (el) el.scrollIntoView({ behavior: 'smooth' })
    })
  }
}

// Watch for search query changes to refetch courses
const debouncedFetch = ref(null)
const watchSearchQuery = () => {
  if (debouncedFetch.value) {
    clearTimeout(debouncedFetch.value)
  }
  debouncedFetch.value = setTimeout(() => {
    fetchCourses()
  }, 500)
}

// Watch for search query changes
watch(searchQuery, () => {
  watchSearchQuery()
})

// Watch for filter changes
watch([selectedCategory, selectedDuration, sortBy], () => {
  // Filters are applied in computed property, no need to refetch
  // Just scroll to the all courses section if not already there
  if (section.value !== 'all') {
    section.value = 'all'
    requestAnimationFrame(() => {
      const el = document.getElementById('all')
      if (el) el.scrollIntoView({ behavior: 'smooth' })
    })
  }
})

// Lifecycle
onMounted(async () => {
  console.log('Courses page mounted')
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  
  // Fetch categories and courses on mount
  await Promise.all([
    fetchCategories(),
    fetchCourses(),
    fetchAggregates()
  ])
  // Scroll to section if provided via query
  const q = route.query?.section
  if (q) {
    section.value = String(q)
    requestAnimationFrame(() => {
      const el = document.getElementById(section.value)
      if (el) el.scrollIntoView({ behavior: 'smooth' })
    })
  }
})

// React to query param changes while staying on the same page
watch(
  () => route.query?.section,
  (q) => {
    section.value = q ? String(q) : ''
    requestAnimationFrame(() => {
      if (section.value) {
        const el = document.getElementById(section.value)
        if (el) el.scrollIntoView({ behavior: 'smooth' })
      }
    })
  }
)

async function fetchAggregates() {
  try {
    const [inProg, completed, suggest] = await Promise.all([
      getInProgressCourses(),
      getCompletedCourses(),
      getSuggestCourses()
    ])
    const mapCourse = (c, idx, prefix) => ({
      id: c.id || `${prefix}-${idx}`,
      title: c.title || c.theme || 'Untitled',
      description: c.description || '',
      image: c.imageUrl,
      category: c.theme,
      level: c.level || 'Beginner',
      tags: [c.theme, c.level, c.language].filter(Boolean),
      language: c.language,
      createdAt: c.createdAt
    })
    const getList = (resp) => resp?.result?.content || resp?.data?.content || resp?.result || resp?.data || []
    const shufflePick3 = (arr) => {
      const list = [...arr]
      for (let i = list.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1))
        ;[list[i], list[j]] = [list[j], list[i]]
      }
      return list.slice(0, Math.min(3, list.length))
    }

    const inProgList = getList(inProg).map((c, i) => ({ ...mapCourse(c, i, 'inprog'), enrolled: true }))
    const compList = getList(completed).map((c, i) => ({ ...mapCourse(c, i, 'comp'), enrolled: true }))
    const sugList = getList(suggest).map((c, i) => mapCourse(c, i, 'sug'))

    inProgressCourses.value = shufflePick3(inProgList)
    completedCourses.value = shufflePick3(compList)
    suggestedCourses.value = shufflePick3(await validateEnrollmentForList(sugList))
  } catch (e) {
    console.warn('Failed to load aggregates', e)
  }
}
</script>

<style scoped>
/* Custom animations */
@keyframes fade-in {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.animate-fade-in {
  animation: fade-in 0.7s cubic-bezier(0.4,0,0.2,1);
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>

