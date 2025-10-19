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
      <section class="bg-gradient-to-r from-purple-600 to-blue-600 text-white py-16">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="text-center">
            <div class="mb-6">
              <div class="inline-flex items-center justify-center w-16 h-16 bg-white bg-opacity-20 rounded-full mb-4">
                <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                </svg>
              </div>
            </div>
            
            <h1 class="text-4xl md:text-5xl font-bold mb-6">Trung tâm đánh giá trình độ</h1>
            <p class="text-xl text-purple-100 mb-8 max-w-3xl mx-auto leading-relaxed">
              Khám phá trình độ ngôn ngữ của bạn với các bài thi placement chuyên nghiệp. 
              Đánh giá chính xác kỹ năng tiếng Anh và tiếng Nhật để tìm ra lộ trình học tập phù hợp nhất.
            </p>
            
            <!-- Features -->
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 max-w-4xl mx-auto mt-12">
              <div class="bg-white bg-opacity-10 rounded-xl p-6 backdrop-blur-sm border border-white border-opacity-20">
                <div class="w-12 h-12 bg-white bg-opacity-20 rounded-lg flex items-center justify-center mx-auto mb-4">
                  <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
                  </svg>
                </div>
                <h3 class="text-lg font-semibold mb-2">Đánh giá nhanh</h3>
                <p class="text-sm text-purple-100">Kiểm tra trình độ trong 15-30 phút với kết quả tức thì</p>
              </div>
              
              <div class="bg-white bg-opacity-10 rounded-xl p-6 backdrop-blur-sm border border-white border-opacity-20">
                <div class="w-12 h-12 bg-white bg-opacity-20 rounded-lg flex items-center justify-center mx-auto mb-4">
                  <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
                  </svg>
                </div>
                <h3 class="text-lg font-semibold mb-2">Chuẩn quốc tế</h3>
                <p class="text-sm text-purple-100">IELTS, TOEIC, JLPT, NAT-TEST theo tiêu chuẩn quốc tế</p>
              </div>
              
              <div class="bg-white bg-opacity-10 rounded-xl p-6 backdrop-blur-sm border border-white border-opacity-20">
                <div class="w-12 h-12 bg-white bg-opacity-20 rounded-lg flex items-center justify-center mx-auto mb-4">
                  <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                  </svg>
                </div>
                <h3 class="text-lg font-semibold mb-2">Lộ trình cá nhân</h3>
                <p class="text-sm text-purple-100">Nhận gợi ý khóa học phù hợp dựa trên kết quả đánh giá</p>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Exam Categories -->
      <section class="py-12">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="text-center mb-12">
            <h2 class="text-3xl font-bold text-gray-800 mb-4">Chọn loại bài thi</h2>
            <p class="text-lg text-gray-600">Chọn từ danh sách các bài thi chuyên ngành ngôn ngữ đa dạng</p>
          </div>

          <!-- Loading State -->
          <div v-if="isLoadingPlacements" class="flex justify-center items-center py-12">
            <div class="flex items-center space-x-3">
              <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-purple-600"></div>
              <span class="text-gray-600">Đang tải bài thi...</span>
            </div>
          </div>

          <!-- English Tests -->
          <div v-else-if="examCategories.english.length > 0" class="mb-12">
            <h3 class="text-xl font-semibold text-gray-800 mb-6">Bài thi tiếng Anh</h3>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              <ExamCategoryCard
                v-for="test in examCategories.english"
                :key="test.id"
                :category="test"
                @start="startPlacementExam(test)"
                @practice="startPlacementPractice(test)"
              />
            </div>
          </div>

          <!-- Japanese Tests -->
          <div v-if="examCategories.japanese.length > 0" class="mb-12">
            <h3 class="text-xl font-semibold text-gray-800 mb-6">Bài thi tiếng Nhật</h3>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
              <ExamCategoryCard
                v-for="test in examCategories.japanese"
                :key="test.id"
                :category="test"
                @start="startPlacementExam(test)"
                @practice="startPlacementPractice(test)"
              />
            </div>
          </div>

          <!-- Empty State -->
          <div v-else-if="!isLoadingPlacements && placementTests.length === 0" class="text-center py-12">
            <div class="w-24 h-24 mx-auto mb-4 rounded-full bg-gray-100 flex items-center justify-center">
              <svg class="w-12 h-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
            </div>
            <h3 class="text-lg font-semibold text-gray-800 mb-2">Chưa có bài thi nào</h3>
            <p class="text-gray-600">Hiện tại chưa có bài thi placement nào khả dụng.</p>
          </div>
        </div>
      </section>

      <!-- Mẹo và chiến lược thi -->
      <section class="py-12 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="text-center mb-12">
            <h2 class="text-3xl font-bold text-gray-800 mb-4">Mẹo và chiến lược thi</h2>
            <p class="text-lg text-gray-600 max-w-2xl mx-auto">
              Những lời khuyên hữu ích để giúp bạn đạt kết quả tốt nhất trong các bài thi
            </p>
          </div>
          
          <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 max-w-6xl mx-auto items-stretch">
            <ExamTipCard
              v-for="tip in displayedExamTips"
              :key="tip.id"
              :tip="tip"
              class="h-full"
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
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import ExamCategoryCard from '../components/exams/ExamCategoryCard.vue'
import ExamTipCard from '../components/exams/ExamTipCard.vue'
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getPlacementListForUser } from '../services/placementService'

const router = useRouter()  
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// User profile data - real avatar only; fallback to initials when missing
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


// Real data from API
const placementTests = ref([])
const isLoadingPlacements = ref(false)

// Processed exam categories based on API data
const examCategories = computed(() => {
  const categories = {
    english: [],
    japanese: []
  }
  
  placementTests.value.forEach(test => {
    const categoryData = {
      id: test.id,
      name: test.title,
      description: test.description || 'Không có mô tả',
      duration: `${test.duration} phút`,
      placementType: test.placementType,
      difficulty: test.levelTag,
      language: test.language,
      createdAt: test.createdAt,
      updatedAt: test.updatedAt,
      questionsCount: Array.isArray(test.questions) ? test.questions.length : 0
    }
    
    // Add appropriate styling based on placement type
    if (test.placementType === 'IELTS') {
      categoryData.icon = 'DocumentTextIcon'
      categoryData.bgColor = 'bg-blue-500'
      categoryData.gradient = 'from-blue-500 to-blue-600'
      categoryData.difficulty = categoryData.difficulty || 'Advanced'
    } else if (test.placementType === 'TOEIC') {
      categoryData.icon = 'GlobeAltIcon'
      categoryData.bgColor = 'bg-green-500'
      categoryData.gradient = 'from-green-500 to-green-600'
      categoryData.difficulty = categoryData.difficulty || 'Advanced'
    } else if (test.placementType === 'JLPT') {
      categoryData.icon = 'StarIcon'
      categoryData.bgColor = 'bg-purple-500'
      categoryData.gradient = 'from-purple-500 to-purple-600'
      categoryData.difficulty = categoryData.difficulty || 'Intermediate'
    } else if (test.placementType === 'NAT_TEST') {
      categoryData.icon = 'TrophyIcon'
      categoryData.bgColor = 'bg-teal-500'
      categoryData.gradient = 'from-teal-500 to-teal-600'
      categoryData.difficulty = categoryData.difficulty || 'Intermediate'
    }
    
    // Group by language
    if (test.language === 'ENGLISH') {
      categories.english.push(categoryData)
    } else if (test.language === 'JAPANESE') {
      categories.japanese.push(categoryData)
    }
  })
  
  return categories
})


// Exam Tips
const examTips = ref([
  {
    id: 1,
    title: 'Quản lý thời gian',
    description: 'Luyện tập với các phần có thời gian để cải thiện tốc độ và đảm bảo hoàn thành tất cả câu hỏi.',
    icon: 'ClockIcon',
    bgColor: 'bg-blue-100',
    textColor: 'text-blue-700'
  },
  {
    id: 2,
    title: 'Chiến lược đọc',
    description: 'Đọc nhanh, sau đó đọc chi tiết. Tìm các từ khóa và ý chính trong mỗi đoạn.',
    icon: 'DocumentTextIcon',
    bgColor: 'bg-green-100',
    textColor: 'text-green-700'
  },
  {
    id: 3,
    title: 'Cấu trúc viết',
    description: 'Lập kế hoạch cho bài viết với giới thiệu rõ ràng, đoạn văn và kết luận.',
    icon: 'BookOpenIcon',
    bgColor: 'bg-purple-100',
    textColor: 'text-purple-700'
  },
  {
    id: 4,
    title: 'Ôn tập lặp lại',
    description: 'Áp dụng lặp lại ngắt quãng để củng cố kiến thức sau mỗi bài luyện.',
    icon: 'ArrowPathIcon',
    bgColor: 'bg-yellow-100',
    textColor: 'text-yellow-700'
  },
  {
    id: 5,
    title: 'Kiểm tra mô phỏng',
    description: 'Làm thử đề mô phỏng để quen với áp lực thời gian và cấu trúc đề.',
    icon: 'ClipboardDocumentCheckIcon',
    bgColor: 'bg-red-100',
    textColor: 'text-red-700'
  },
  {
    id: 6,
    title: 'Nghỉ giữa giờ hợp lý',
    description: 'Giữa các bài luyện dài, nghỉ ngắn 3-5 phút để duy trì hiệu suất.',
    icon: 'BoltIcon',
    bgColor: 'bg-teal-100',
    textColor: 'text-teal-700'
  }
])

const displayedExamTips = computed(() => {
  const list = [...examTips.value]
  for (let i = list.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[list[i], list[j]] = [list[j], list[i]]
  }
  return list.slice(0, 3)
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Load placement tests from API
const loadPlacementTests = async () => {
  isLoadingPlacements.value = true
  try {
    const response = await getPlacementListForUser()
    console.log('Placement tests response:', response)
    
    // Handle API response structure: { code: 0, result: [...] }
    if (response && response.code === 0 && response.result) {
      placementTests.value = Array.isArray(response.result) ? response.result : [response.result]
    } else if (response && response.data) {
      placementTests.value = response.data
    } else if (Array.isArray(response)) {
      placementTests.value = response
    } else {
      console.warn('Unexpected response structure:', response)
      placementTests.value = []
    }
    
  } catch (error) {
    console.error('Error loading placement tests:', error)
    showErrorNotification('Lỗi', 'Không thể tải danh sách bài thi')
    
    // Fallback to mock data if API fails
    placementTests.value = [
      {
        id: '1',
        title: 'IELTS Academic',
        description: 'Bài thi IELTS Academic để đánh giá trình độ tiếng Anh học thuật',
        duration: 165,
        levelTag: 'ADVANCED',
        language: 'ENGLISH',
        placementType: 'IELTS',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
        questions: []
      },
      {
        id: '2',
        title: 'TOEIC Listening & Reading',
        description: 'Bài thi TOEIC để đánh giá kỹ năng nghe và đọc tiếng Anh',
        duration: 120,
        levelTag: 'INTERMEDIATE',
        language: 'ENGLISH',
        placementType: 'TOEIC',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
        questions: []
      }
    ]
  } finally {
    isLoadingPlacements.value = false
  }
}

// Methods for placement tests
const startPlacementExam = (test) => {
  console.log('Starting placement exam:', test.name || test.title)
  showSuccessNotification('Bắt đầu thi', `Đang chuyển đến bài thi ${test.name || test.title}...`)
  // Navigate to placement test detail page
  router.push(`/placement-test/${test.id}`)
}

const startPlacementPractice = (test) => {
  console.log('Starting placement practice:', test.name || test.title)
  showSuccessNotification('Bắt đầu luyện tập', `Đang chuyển đến bài luyện tập ${test.name || test.title}...`)
  // Navigate to placement test detail page in practice mode
  router.push({ path: `/placement-test/${test.id}`, query: { mode: 'practice' } })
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

// Lifecycle
onMounted(async () => {
  console.log('Exams page mounted')
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  
  // Load placement tests from API
  await loadPlacementTests()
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
