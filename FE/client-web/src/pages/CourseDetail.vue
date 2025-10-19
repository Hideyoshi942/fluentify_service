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
      <!-- Loading State -->
      <div v-if="isLoading" class="flex items-center justify-center min-h-screen">
        <div class="text-center">
          <div class="w-16 h-16 mx-auto mb-4 border-4 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
          <h3 class="text-xl font-semibold text-gray-700 mb-2">Đang tải thông tin khóa học...</h3>
          <p class="text-gray-500">Vui lòng chờ trong giây lát</p>
        </div>
      </div>

      <!-- Error State -->
      <div v-else-if="error" class="flex items-center justify-center min-h-screen">
        <div class="text-center">
          <div class="w-24 h-24 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
            <Icon name="ExclamationTriangleIcon" icon-class="w-12 h-12 text-red-500" />
          </div>
          <h3 class="text-xl font-semibold text-gray-700 mb-2">Có lỗi xảy ra</h3>
          <p class="text-gray-500 mb-6">{{ error }}</p>
          <button @click="fetchCourseDetail" class="px-6 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors">
            Thử lại
          </button>
        </div>
      </div>

      <!-- Course Content -->
      <div v-else-if="course" class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <!-- Breadcrumb -->
        <nav class="flex mb-8" aria-label="Breadcrumb">
          <ol class="inline-flex items-center space-x-1 md:space-x-3">
            <li class="inline-flex items-center">
              <router-link to="/courses" class="inline-flex items-center text-sm font-medium text-gray-700 hover:text-purple-600">
                <Icon name="CourseIcon" icon-class="w-4 h-4 mr-2" />
                Khóa học
              </router-link>
            </li>
            <li>
              <div class="flex items-center">
                <Icon name="ChevronRightIcon" icon-class="w-4 h-4 text-gray-400" />
                <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">{{ course.title }}</span>
              </div>
            </li>
          </ol>
        </nav>

        <!-- Course Header -->
        <div class="bg-white rounded-xl shadow-sm overflow-hidden mb-8">
          <div class="grid grid-cols-1 lg:grid-cols-3 gap-0">
            <!-- Course Image -->
            <div class="lg:col-span-1">
              <img :src="course.image" :alt="course.title" class="w-full h-64 lg:h-full object-cover" />
            </div>

            <!-- Course Info -->
            <div class="lg:col-span-2 p-8">
              <div class="flex items-start justify-between mb-4">
                <div class="flex-1">
                  <h1 class="text-3xl font-bold text-gray-900 mb-2">{{ course.title }}</h1>
                  <p class="text-lg text-gray-600 mb-4">{{ course.description }}</p>
                </div>
                <div class="ml-4">
                  <span class="bg-green-500 text-white text-sm font-semibold px-4 py-2 rounded-full">
                    Miễn phí
                  </span>
                </div>
              </div>

                             <!-- Course Meta -->
               <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
                 <div class="text-center">
                   <div class="text-2xl font-bold text-purple-600">{{ courseSections.length }}</div>
                   <div class="text-sm text-gray-600">Phần học</div>
                 </div>
                 <div class="text-center">
                   <div class="text-2xl font-bold text-purple-600">3</div>
                   <div class="text-sm text-gray-600">Giờ học</div>
                 </div>
                 <div class="text-center">
                   <div class="text-2xl font-bold text-purple-600">4.8</div>
                   <div class="text-sm text-gray-600">Đánh giá</div>
                 </div>
                 <div class="text-center">
                   <div class="text-2xl font-bold text-purple-600">1.2k</div>
                   <div class="text-sm text-gray-600">Học viên</div>
                 </div>
               </div>

              <!-- Course Tags -->
              <div class="flex flex-wrap gap-2 mb-6">
                <span v-for="tag in course.tags" :key="tag" 
                      class="px-3 py-1 bg-purple-100 text-purple-700 text-sm rounded-full">
                  {{ tag }}
                </span>
              </div>

              <!-- Action Buttons -->
              <div class="flex gap-4">
                <button 
                  @click="handleEnroll"
                  :disabled="isCheckingEnrollment"
                  class="flex-1 bg-purple-600 text-white py-3 px-6 rounded-lg hover:bg-purple-700 transition-colors font-medium disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  <div class="flex items-center justify-center gap-2">
                    <div v-if="isCheckingEnrollment" class="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                    <Icon v-else name="PlayIcon" icon-class="w-5 h-5" />
                    {{ isEnrolled ? 'Tiếp tục học' : 'Bắt đầu học ngay' }}
                  </div>
                </button>
                
                <button 
                  @click="toggleFavorite"
                  class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
                  :class="{ 'bg-red-50 border-red-300 text-red-700': isFavorite }"
                >
                  <Icon :name="isFavorite ? 'HeartIcon' : 'HeartOutlineIcon'" icon-class="w-5 h-5" />
                </button>
                <button 
                  @click="shareCourse"
                  class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
                >
                  <Icon name="ShareIcon" icon-class="w-5 h-5" />
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Course Content Tabs -->
        <div class="bg-white rounded-xl shadow-sm overflow-hidden">
          <!-- Tab Navigation -->
          <div class="border-b border-gray-200">
            <nav class="flex space-x-8 px-8" aria-label="Tabs">
              <button
                v-for="tab in tabs"
                :key="tab.id"
                @click="activeTab = tab.id"
                class="py-4 px-1 border-b-2 font-medium text-sm transition-colors"
                :class="activeTab === tab.id 
                  ? 'border-purple-500 text-purple-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'"
              >
                {{ tab.name }}
              </button>
            </nav>
          </div>

          <!-- Tab Content -->
          <div class="p-8">
            <!-- Overview Tab -->
            <div v-if="activeTab === 'overview'" class="space-y-6">
              <div>
                <h3 class="text-xl font-semibold text-gray-900 mb-4">Tổng quan khóa học</h3>
                <p class="text-gray-600 leading-relaxed">
                  Khóa học này sẽ giúp bạn nắm vững 12 thì cơ bản trong tiếng Anh thông qua các bài học tương tác, 
                  bài tập thực hành và kiểm tra kiến thức. Bạn sẽ học cách sử dụng đúng ngữ pháp trong các tình huống 
                  giao tiếp thực tế.
                </p>
              </div>
            </div>

                         <!-- Curriculum Tab -->
             <div v-if="activeTab === 'curriculum'" class="space-y-6">
               <div class="flex items-center justify-between mb-6">
                 <h3 class="text-xl font-semibold text-gray-900">Nội dung khóa học</h3>
                 <div class="text-sm text-gray-500">{{ courseSections.length }} phần học</div>
               </div>

               <!-- Course Sections List -->
               <div class="space-y-4">
                 <div v-for="section in courseSections" :key="section.id" 
                      class="border border-gray-200 rounded-lg p-4 hover:border-purple-300 transition-colors cursor-pointer"
                      @click="previewSection(section)">
                   <div class="flex items-center justify-between">
                     <div class="flex items-center gap-4">
                       <div class="w-8 h-8 bg-purple-100 text-purple-600 rounded-full flex items-center justify-center text-sm font-medium">
                         {{ section.orderIndex }}
                       </div>
                       <div class="flex-1">
                         <h4 class="font-medium text-gray-900">{{ section.title }}</h4>
                         <p class="text-sm text-gray-600 mt-1">Phần học {{ section.orderIndex }}</p>
                       </div>
                     </div>
                     <div class="flex items-center gap-3">
                       <button 
                         @click.stop="previewSection(section)"
                         class="text-purple-600 hover:text-purple-700 transition-colors p-2 rounded-full hover:bg-purple-50"
                       >
                         <Icon name="PlayIcon" icon-class="w-5 h-5" />
                       </button>
                       <Icon name="ChevronRightIcon" icon-class="w-4 h-4 text-gray-400" />
                     </div>
                   </div>
                 </div>
               </div>
             </div>

            
          </div>
        </div>
      </div>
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
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getCourseSectionsByCourseId, getCourseById, enrollCourse, validateEnrollCourse } from '../services/courseService'

const router = useRouter()
const route = useRoute()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// Course data
const course = ref(null)
const isLoading = ref(false)
const error = ref(null)
const isFavorite = ref(false)

// Tab management
const activeTab = ref('overview')
const tabs = [
  { id: 'overview', name: 'Tổng quan' },
  { id: 'curriculum', name: 'Nội dung' }
]

// Course sections data
const courseSections = ref([])

// Enrollment status
const isEnrolled = ref(false)
const isCheckingEnrollment = ref(false)

// Mock data for reviews
const reviews = ref([
  {
    id: 1,
    name: 'Nguyễn Văn A',
    avatar: 'https://randomuser.me/api/portraits/men/1.jpg',
    rating: 5,
    comment: 'Khóa học rất hay và dễ hiểu. Giảng viên giải thích rõ ràng và có nhiều ví dụ thực tế.',
    date: '2024-01-15T10:30:00'
  },
  {
    id: 2,
    name: 'Trần Thị B',
    avatar: 'https://randomuser.me/api/portraits/women/2.jpg',
    rating: 4,
    comment: 'Nội dung khóa học phù hợp với người mới bắt đầu. Bài tập thực hành rất hữu ích.',
    date: '2024-01-14T14:20:00'
  },
  {
    id: 3,
    name: 'Lê Văn C',
    avatar: 'https://randomuser.me/api/portraits/men/3.jpg',
    rating: 5,
    comment: 'Khóa học giúp tôi hiểu rõ hơn về ngữ pháp tiếng Anh. Rất đáng để học!',
    date: '2024-01-13T09:15:00'
  }
])

// User profile data
const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || 'User',
      level: userStore.userLevel || 'Beginner',
      xp: userStore.userProgress || 0,
      avatar: userStore.userAvatar || null,
      lastStudyDate: new Date()
    }
  }
  return {
    name: 'Alex Johnson',
    level: 'Intermediate',
    xp: 2840,
    avatar: null,
    lastStudyDate: new Date()
  }
})

const learningStreak = computed(() => userStore.userStreak || 12)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Methods
const fetchCourseDetail = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    // Fetch course data from API
    const courseResponse = await getCourseById(route.params.id)
    
    if (courseResponse.code === 0 && courseResponse.result) {
      const courseData = courseResponse.result
      course.value = {
        id: courseData.id,
        title: courseData.title,
        description: courseData.description,
        image: courseData.imageUrl,
        category: courseData.theme,
        level: courseData.level || 'Beginner',
        language: courseData.language,
        tags: [courseData.theme, courseData.level, courseData.language].filter(Boolean),
        published: courseData.published,
        createdAt: courseData.createdAt
      }
    } else {
      throw new Error('Invalid course response format')
    }

    // Fetch course sections from API
    try {
      const sectionsResponse = await getCourseSectionsByCourseId(route.params.id)
      if (sectionsResponse.code === 0 && sectionsResponse.result) {
        courseSections.value = sectionsResponse.result.map(section => ({
          id: section.id,
          title: section.title,
          orderIndex: parseInt(section.orderIndex)
        }))
        // Sort by orderIndex to ensure proper order
        courseSections.value.sort((a, b) => a.orderIndex - b.orderIndex)
      }
    } catch (sectionError) {
      console.error('Error fetching course sections:', sectionError)
      // Keep empty array as fallback
      courseSections.value = []
    }

    // Check enrollment status
    await checkEnrollmentStatus()
  } catch (err) {
    console.error('Error fetching course detail:', err)
    error.value = 'Không thể tải thông tin khóa học'
  } finally {
    isLoading.value = false
  }
}

const checkEnrollmentStatus = async () => {
  try {
    console.log('🔍 Checking enrollment status for course:', course.value?.id)

    isCheckingEnrollment.value = true
    const enrolled = await validateEnrollCourse(course.value.id)
    isEnrolled.value = enrolled
    console.log('✅ Enrollment status result:', enrolled)
    console.log('✅ isEnrolled state updated to:', isEnrolled.value)
  } catch (error) {
    console.error('❌ Error checking enrollment status:', error)
    // Default to not enrolled if check fails
    isEnrolled.value = false
    console.log('❌ isEnrolled set to false due to error')
  } finally {
    isCheckingEnrollment.value = false
    console.log('🏁 Enrollment check completed. Final isEnrolled:', isEnrolled.value)
  }
}

const handleEnroll = async () => {
  try {
    // Show loading state
    showSuccessNotification('Đang đăng ký...', 'Vui lòng chờ trong giây lát')
    
    // Call enroll API
    await enrollCourse(course.value.id)
    
    // Update enrollment status
    isEnrolled.value = true
    
    // Show success notification
    showSuccessNotification('Đăng ký thành công!', 'Bạn đã đăng ký khóa học thành công.')
    
    // Navigate to learning page
    router.push(`/course/${course.value.id}/learn`)
  } catch (error) {
    console.error('Error enrolling in course:', error)
    
    // Show error notification
    const errorMessage = error.response?.data?.message || error.message || 'Có lỗi xảy ra khi đăng ký khóa học'
    showErrorNotification('Lỗi đăng ký', errorMessage)
  }
}

const toggleFavorite = () => {
  isFavorite.value = !isFavorite.value
  const message = isFavorite.value ? 'Đã thêm vào yêu thích' : 'Đã xóa khỏi yêu thích'
  showSuccessNotification('Yêu thích', message)
}

const shareCourse = () => {
  if (navigator.share) {
    navigator.share({
      title: course.value.title,
      text: course.value.description,
      url: window.location.href
    })
  } else {
    // Fallback: copy to clipboard
    navigator.clipboard.writeText(window.location.href)
    showSuccessNotification('Chia sẻ', 'Đã sao chép link khóa học')
  }
}

const previewSection = (section) => {
  // Navigate to course learning page with section parameter
  router.push({
    path: `/course/${course.value.id}/learn`,
    query: { sectionId: section.id }
  })
  showSuccessNotification('Chuyển đến học tập', `Đang mở phần học: ${section.title}`)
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

const closeNotification = () => {
  showNotification.value = false
}

const formatDuration = (createdAt) => {
  const created = new Date(createdAt)
  const now = new Date()
  const diffMs = now - created
  const diffMins = Math.floor(diffMs / (1000 * 60))
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60))
  const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24))

  if (diffMins < 60) {
    return `${diffMins} phút trước`
  } else if (diffHours < 24) {
    return `${diffHours} giờ trước`
  } else {
    return `${diffDays} ngày trước`
  }
}

// Lifecycle
onMounted(async () => {
  console.log('Course detail page mounted')
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  
  // Fetch course detail
  await fetchCourseDetail()
})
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
