<template>
  <div class="space-y-6">
    <!-- Page Header -->
    <div class="flex justify-between items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Tổng quan hệ thống</h1>
        <p class="text-gray-600">Theo dõi hiệu suất và trạng thái hệ thống</p>
      </div>
      <div class="flex items-center space-x-4">
        <button 
          @click="fetchSystemStats" 
          :disabled="isLoadingStats"
          class="text-sm text-teal-600 hover:text-teal-700 font-medium disabled:opacity-50"
        >
          {{ isLoadingStats ? 'Đang tải...' : 'Làm mới' }}
        </button>
        <div class="text-sm text-gray-500">
          Cập nhật lần cuối: {{ new Date().toLocaleString('vi-VN') }}
        </div>
      </div>
    </div>
    
    <!-- Error Display -->
    <div v-if="statsError" class="mb-4 p-4 bg-red-50 border border-red-200 rounded-md">
      <div class="flex">
        <div class="flex-shrink-0">
          <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
            <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
          </svg>
        </div>
        <div class="ml-3">
          <h3 class="text-sm font-medium text-red-800">Lỗi tải dữ liệu</h3>
          <div class="mt-2 text-sm text-red-700">
            <p>{{ statsError }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Stats Grid -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <!-- Total Users -->
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-blue-100 rounded-lg">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197m13.5-9a2.5 2.5 0 11-5 0 2.5 2.5 0 015 0z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng người dùng</p>
            <p class="text-2xl font-bold text-gray-900">{{ systemStats.totalUsers.toLocaleString() }}</p>
            <p class="text-xs text-gray-500">Dữ liệu từ hệ thống</p>
          </div>
        </div>
      </div>
      
      <!-- Active Courses -->
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-green-100 rounded-lg">
            <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng khóa học</p>
            <p class="text-2xl font-bold text-gray-900">{{ systemStats.totalCourses }}</p>
            <p class="text-xs text-green-600">{{ systemStats.activeCourses }} khóa học đang hoạt động</p>
          </div>
        </div>
      </div>
      
      <!-- System Health -->
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-yellow-100 rounded-lg">
            <svg class="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Hiệu suất hệ thống</p>
            <p class="text-2xl font-bold text-gray-900">{{ systemStats.systemHealth }}%</p>
            <p :class="getSystemHealthStatus().class">{{ getSystemHealthStatus().text }}</p>
          </div>
        </div>
      </div>
      
      <!-- Active Sessions -->
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-purple-100 rounded-lg">
            <svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Phiên đang hoạt động</p>
            <p class="text-2xl font-bold text-gray-900">{{ systemStats.activeSessions }}</p>
            <p class="text-xs text-green-600">Hoạt động bình thường</p>
          </div>
        </div>
      </div>
    </div>
    
    <!-- Recent Activities -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Hoạt động gần đây</h2>
      </div>
      <div class="p-6">
        <!-- Overview Charts 2x2 -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
          <!-- Total Users Line -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Tổng người dùng (theo thời gian)</h3>
              <div class="flex items-center gap-3">
                <select v-model="timeGranularity" class="text-xs border border-gray-200 rounded px-2 py-1 text-gray-600 bg-white">
                  <option value="day">Ngày</option>
                  <option value="week">Tuần</option>
                </select>
                <span class="text-xs text-gray-500">cập nhật khi Làm mới</span>
              </div>
            </div>
            <div class="h-56">
              <Line :key="'users-'+timeGranularity+'-'+usersAggregated.labels.length" :data="usersAreaData" :options="usersAreaOptions" />
            </div>
            <div class="mt-2 text-xs text-gray-600">
              Tổng 7 ngày gần nhất: 
              <span class="text-green-600 font-medium">
                {{ usersDelta }} người dùng mới
              </span>
            </div>
          </div>
          <!-- Courses Line -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Tổng khóa học (theo thời gian)</h3>
              <div class="flex items-center gap-3">
                <select v-model="timeGranularity" class="text-xs border border-gray-200 rounded px-2 py-1 text-gray-600 bg-white">
                  <option value="day">Ngày</option>
                  <option value="week">Tuần</option>
                </select>
                <span class="text-xs text-gray-500">cập nhật khi Làm mới</span>
              </div>
            </div>
            <div class="h-56">
              <Line :key="'courses-'+timeGranularity+'-'+coursesAggregated.labels.length" :data="coursesAreaData" :options="coursesAreaOptions" />
            </div>
            <div class="mt-2 text-xs text-gray-600">
              Tổng 7 ngày gần nhất: 
              <span class="text-purple-600 font-medium">
                {{ coursesDelta }} khóa học mới
              </span>
            </div>
          </div>
          <!-- System Health Doughnut -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Hiệu suất hệ thống</h3>
              <span class="text-xs text-gray-500">UP/DOWN/UNKNOWN</span>
            </div>
            <div class="h-56 flex items-center justify-center">
              <Doughnut :key="'health-'+systemStats.systemHealth+'-'+Object.values(healthStatus).join('')" :data="healthDonutData" :options="healthDonutOptions" style="max-height: 200px;" />
            </div>
            <!-- Services breakdown legend -->
            <div class="mt-4 grid grid-cols-1 sm:grid-cols-2 gap-2">
              <div 
                v-for="(status, service) in healthStatus" 
                :key="'legend-'+service" 
                class="flex items-center justify-between rounded-md border border-gray-100 px-3 py-2"
              >
                <div class="flex items-center gap-2">
                  <span 
                    :class="[
                      'inline-block w-2 h-2 rounded-full',
                      status === 'UP' ? 'bg-green-500' : (status === 'DOWN' ? 'bg-red-500' : 'bg-yellow-500')
                    ]"
                  ></span>
                  <span class="text-xs text-gray-700">{{ getServiceName(service) }}</span>
                </div>
                <span :class="`text-[10px] uppercase tracking-wide px-2 py-0.5 rounded ${getServiceStatus(service).class}`">
                  {{ getServiceStatus(service).text }}
                </span>
              </div>
            </div>
          </div>
          <!-- Active Sessions Line -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Phiên đang hoạt động (theo thời gian)</h3>
              <span class="text-xs text-gray-500">cập nhật khi Làm mới</span>
            </div>
            <div class="h-56">
              <Line :key="'sessions-'+activeSessionsLabels.length" :data="sessionsLineData" :options="sessionsLineOptions" />
            </div>
          </div>
          <!-- Users Delta Bar (7 ngày gần nhất) -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Người dùng mới (7 ngày gần nhất)</h3>
              <span class="text-xs text-gray-500">{{ usersDeltaMonthYear }}</span>
        </div>
            <div class="h-56">
              <Bar :key="'users-delta-7days'" :data="usersDeltaBarData" :options="deltaBarOptions" />
            </div>
          </div>
          <!-- Courses Delta Bar (7 ngày gần nhất) -->
          <div class="bg-white border border-gray-200 rounded-lg p-4">
            <div class="flex items-center justify-between mb-3">
              <h3 class="text-sm font-medium text-gray-700">Khóa học mới (7 ngày gần nhất)</h3>
              <span class="text-xs text-gray-500">{{ coursesDeltaMonthYear }}</span>
        </div>
            <div class="h-56">
              <Bar :key="'courses-delta-7days'" :data="coursesDeltaBarData" :options="deltaBarOptions" />
        </div>
          </div>
        </div>
      </div>
    </div>

    <!-- System Status (removed server status panel) -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <!-- Quick Actions -->
      <div class="bg-white rounded-lg shadow-sm border border-gray-200">
        <div class="px-6 py-4 border-b border-gray-200">
          <h2 class="text-lg font-semibold text-gray-900">Thao tác nhanh</h2>
        </div>
        <div class="p-6">
          <div class="space-y-3">
            <button @click="handleQuickCreateCourse" class="w-full text-left px-4 py-3 text-sm text-gray-700 hover:bg-gray-50 rounded-lg transition-colors">
              <div class="flex items-center">
                <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                </svg>
                Tạo khóa học mới
              </div>
            </button>
            <button @click="handleQuickUserManagement" class="w-full text-left px-4 py-3 text-sm text-gray-700 hover:bg-gray-50 rounded-lg transition-colors">
              <div class="flex items-center">
                <svg class="w-5 h-5 mr-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
                </svg>
                Quản lý người dùng
              </div>
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>

  <!-- Notification Toast -->
  <NotificationToast 
    :show="showNotification"
    :type="notificationData.type"
    :title="notificationData.title"
    :message="notificationData.message"
    @close="closeNotification"
  />
</template>

<script setup>
import { ref, computed, onMounted, markRaw } from 'vue'
// Charts
import {
  Chart as ChartJS,
  Title,
  Tooltip,
  Legend,
  LineElement,
  PointElement,
  LinearScale,
  CategoryScale,
  ArcElement,
  BarElement
} from 'chart.js'
import { Line, Doughnut, Bar } from 'vue-chartjs'
import NotificationToast from '../../NotificationToast.vue'
import { getHealthStatus, getCountAccounts, getActiveSessions } from '../../../services/healthService'
import { useAdminStore } from '../../../stores/adminStore'
import { useRouter } from 'vue-router'
import { getAllCourses } from '../../../services/courseService'

// Time granularity for line charts (users & courses)
const timeGranularity = ref('day') // 'day' | 'week'

const props = defineProps({
  recentActivities: {
    type: Array,
    default: () => []
  }
})

const adminStore = useAdminStore()
const router = useRouter()

const handleQuickCreateCourse = () => {
  adminStore.requestOpenCreateCourse()
}

const handleQuickUserManagement = () => {
  adminStore.setActiveTab('users')
  adminStore.navigateToTab('users')
}

// System stats data
const systemStats = ref({
  totalUsers: 0,
  totalCourses: 0,
  activeCourses: 0,
  systemHealth: 0,
  activeSessions: 0
})

// Historical data with creation timestamps
const usersHistory = ref([]) // Array of {timestamp, count}
const coursesHistory = ref([]) // Array of {timestamp, count}
const isLoadingStats = ref(false)
const statsError = ref(null)

// Health status data
const healthStatus = ref({
  identity: 'UNKNOWN',
  notification: 'UNKNOWN',
  course: 'UNKNOWN',
  gateway: 'UNKNOWN',
  'ai-assistant': 'UNKNOWN',
  'speech-voice': 'UNKNOWN'
})
const isLoadingHealth = ref(false)
const healthError = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

const showFeatureNotification = (feature) => {
  const notifications = {
    'create-course': {
      type: 'info',
      title: 'Tính năng đang phát triển',
      message: 'Chức năng tạo khóa học mới sẽ được cập nhật trong phiên bản tiếp theo.'
    },
    'user-management': {
      type: 'info',
      title: 'Chuyển hướng',
      message: 'Đang chuyển đến trang Quản lý người dùng...'
    },
    'reports': {
      type: 'warning',
      title: 'Tính năng sắp ra mắt',
      message: 'Hệ thống báo cáo chi tiết sẽ có sẵn trong tuần tới.'
    },
    'settings': {
      type: 'info',
      title: 'Cài đặt hệ thống',
      message: 'Trang cài đặt hệ thống đang được phát triển.'
    },
    'all-activities': {
      type: 'info',
      title: 'Xem tất cả hoạt động',
      message: 'Chuyển đến trang Theo dõi hoạt động & Nhật ký hệ thống.'
    }
  }

  const notification = notifications[feature] || {
    type: 'info',
    title: 'Thông báo',
    message: 'Tính năng này đang được phát triển.'
  }

  notificationData.value = notification
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Health status functions
const fetchHealthStatus = async () => {
  try {
    isLoadingHealth.value = true
    healthError.value = null
    
    const response = await getHealthStatus()
    healthStatus.value = response
    
    // Calculate system health percentage based on UP services
    const services = Object.values(healthStatus.value)
    const upServices = services.filter(status => status === 'UP').length
    const totalServices = services.length
    const healthPercentage = totalServices > 0 ? Math.round((upServices / totalServices) * 100) : 0
    
    // Update system health in stats
    systemStats.value.systemHealth = healthPercentage
    
    console.log('Health status updated:', healthStatus.value)
    console.log('System health percentage:', healthPercentage + '%')
  } catch (error) {
    console.error('Error fetching health status:', error)
    healthError.value = error.message || 'Không thể tải trạng thái hệ thống'
    
    // Set all services to DOWN on error
    healthStatus.value = {
      identity: 'DOWN',
      notification: 'DOWN',
      course: 'DOWN',
      gateway: 'DOWN',
      ai_assistant: 'DOWN',
      speech_voice: 'DOWN'
    }
    
    // Set system health to 0% on error
    systemStats.value.systemHealth = 0
  } finally {
    isLoadingHealth.value = false
  }
}

const getServiceStatus = (service) => {
  const status = healthStatus.value[service]
  if (status === 'UP') {
    return {
      text: 'Hoạt động',
      class: 'bg-green-100 text-green-800'
    }
  } else if (status === 'DOWN') {
    return {
      text: 'Không hoạt động',
      class: 'bg-red-100 text-red-800'
    }
  } else {
    return {
      text: 'Đang kiểm tra...',
      class: 'bg-yellow-100 text-yellow-800'
    }
  }
}

const getServiceName = (service) => {
  const names = {
    identity: 'Identity Service',
    notification: 'Notification Service',
    course: 'Course Service',
    gateway: 'API Gateway',
    'ai-assistant': 'AI Assistant Service',
    'speech-voice': 'Speech Voice Service'
  }
  return names[service] || service
}

const getSystemHealthStatus = () => {
  const health = systemStats.value.systemHealth
  if (health >= 100) {
    return {
      text: 'Hoạt động hoàn hảo',
      class: 'text-xs text-green-600'
    }
  } else if (health >= 75) {
    return {
      text: 'Hoạt động tốt',
      class: 'text-xs text-green-600'
    }
  } else if (health >= 50) {
    return {
      text: 'Cần theo dõi',
      class: 'text-xs text-yellow-600'
    }
  } else if (health > 0) {
    return {
      text: 'Có vấn đề',
      class: 'text-xs text-red-600'
    }
  } else {
    return {
      text: 'Hệ thống lỗi',
      class: 'text-xs text-red-600'
    }
  }
}

// System stats functions
const fetchSystemStats = async () => {
  try {
    isLoadingStats.value = true
    statsError.value = null
    
    // Fetch users count, courses data, and active sessions in parallel
    const [usersCountResponse, coursesResponse, activeSessionsResponse] = await Promise.all([
      getCountAccounts(),
      getAllCourses(),
      getActiveSessions()
    ])
    
    // Process users count data
    const totalUsers = usersCountResponse.result || usersCountResponse || 0
    
    // Process courses data
    const courses = coursesResponse.result?.content || coursesResponse.content || []
    const totalCourses = coursesResponse.result?.totalElements || coursesResponse.totalElements || courses.length
    const activeCourses = courses.filter(course => course.published === true).length
    
    // Process active sessions data
    const activeSessions = activeSessionsResponse.result || activeSessionsResponse || 0
    
    systemStats.value = {
      ...systemStats.value,
      totalUsers,
      totalCourses,
      activeCourses,
      activeSessions
    }
    
    // Build historical data from actual creation timestamps
    await buildUsersHistory()
    await buildCoursesHistory(coursesResponse)

  } catch (error) {
    console.error('Error fetching system stats:', error)
    statsError.value = error.message || 'Không thể tải thống kê hệ thống'
    
    // Set default values on error
    systemStats.value = {
      ...systemStats.value,
      totalUsers: 0,
      totalCourses: 0,
      activeCourses: 0,
      activeSessions: 0
    }
  } finally {
    isLoadingStats.value = false
    // Append a point for the line chart after each refresh
    pushActiveSessionsPoint()
  }
}

// Build users history from actual creation timestamps
const buildUsersHistory = async () => {
  try {
    // Fetch actual users data with creation timestamps
    const { getAllUsers } = await import('../../../services/userService.js')
    const { GetAllUsersRequest } = await import('../../../dto/requests/user/getAllUsersRequest.js')
    
    // Get all users (we need to fetch all pages to get complete data)
    const allUsers = []
    let page = 0
    const pageSize = 100 // Large page size to minimize API calls
    let hasMore = true
    
    console.log('Fetching all users for history...')
    
    while (hasMore) {
      const request = new GetAllUsersRequest('', page, pageSize)
      const response = await getAllUsers(request)
      
      if (response && response.result) {
        const users = response.result.content || []
        allUsers.push(...users)
        
        console.log(`Fetched page ${page + 1}: ${users.length} users`)
        
        // Check if there are more pages
        hasMore = !response.result.last && users.length === pageSize
        page++
      } else {
        hasMore = false
      }
    }
    
    console.log(`Total users fetched: ${allUsers.length}`)
    
    // Group users by creation date using 'createAt' field
    const userCreationData = []
    
    allUsers.forEach(user => {
      // Use 'createAt' field from API response
      if (user.createAt) {
        userCreationData.push({
          timestamp: new Date(user.createAt).getTime(),
          count: 1 // Each user is one creation event
        })
      }
    })
    
    // Sort by timestamp
    userCreationData.sort((a, b) => a.timestamp - b.timestamp)
    
    // Keep individual creation events for column chart (not cumulative)
    usersHistory.value = userCreationData
    
    console.log('Users history built from real data:', usersHistory.value.length, 'data points')
    console.log('Sample user creation dates:', userCreationData.slice(0, 5).map(item => 
      new Date(item.timestamp).toLocaleDateString('vi-VN')
    ))
  } catch (error) {
    console.error('Error building users history:', error)
    // Fallback to empty data
    usersHistory.value = []
  }
}

// Build courses history from actual creation timestamps
const buildCoursesHistory = async (coursesResponse) => {
  try {
    const courses = coursesResponse.result?.content || coursesResponse.content || []
    
    console.log('Processing courses for history:', courses.length, 'courses')
    
    // Group courses by creation date using 'createdAt' field
    const courseCreationData = []
    
    courses.forEach(course => {
      // Use 'createdAt' field from API response
      if (course.createdAt) {
        courseCreationData.push({
          timestamp: new Date(course.createdAt).getTime(),
          count: 1 // Each course creation event
        })
      } else {
        console.log('Course without createdAt:', course.id, course.title)
      }
    })
    
    // Sort by timestamp
    courseCreationData.sort((a, b) => a.timestamp - b.timestamp)
    
    // Keep individual creation events for column chart (not cumulative)
    coursesHistory.value = courseCreationData
    
    console.log('Courses history built from real data:', coursesHistory.value.length, 'data points')
    console.log('Sample course creation dates:', courseCreationData.slice(0, 5).map(item => 
      new Date(item.timestamp).toLocaleDateString('vi-VN')
    ))
  } catch (error) {
    console.error('Error building courses history:', error)
    // Fallback to empty data
    coursesHistory.value = []
  }
}

// Lifecycle
onMounted(() => {
  fetchHealthStatus()
  fetchSystemStats()
})

// Register ChartJS components
ChartJS.register(Title, Tooltip, Legend, LineElement, PointElement, LinearScale, CategoryScale, ArcElement, BarElement)

// Active sessions history for line chart (accumulates values on refresh)
const activeSessionsHistory = ref([])
const activeSessionsLabels = ref([])
// Helpers for aggregation by day/week
const getISOWeek = (date) => {
  const target = new Date(date.valueOf())
  const dayNr = (date.getDay() + 6) % 7
  target.setDate(target.getDate() - dayNr + 3)
  const firstThursday = new Date(target.getFullYear(), 0, 4)
  const diff = target - firstThursday
  return 1 + Math.round(diff / 604800000)
}

const aggregateByDay = (timestamps, values) => {
  const map = new Map()
  for (let i = 0; i < timestamps.length; i++) {
    const d = new Date(timestamps[i])
    const key = `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`
    map.set(key, values[i])
  }
  const sortedKeys = Array.from(map.keys()).sort()
  const labels = sortedKeys.map(k => {
    const [y,m,day] = k.split('-')
    return `${day}/${m}`
  })
  const totals = sortedKeys.map(k => map.get(k))
  // keep last 12
  return {
    labels: labels.slice(-12),
    totals: totals.slice(-12)
  }
}

const aggregateByWeek = (timestamps, values) => {
  const map = new Map()
  for (let i = 0; i < timestamps.length; i++) {
    const d = new Date(timestamps[i])
    const week = getISOWeek(d)
    const key = `${d.getFullYear()}-W${String(week).padStart(2,'0')}`
    map.set(key, values[i])
  }
  const sortedKeys = Array.from(map.keys()).sort()
  const labels = sortedKeys.map(k => {
    const [y,w] = k.split('-W')
    return `Tuần ${w}/${y}`
  })
  const totals = sortedKeys.map(k => map.get(k))
  return {
    labels: labels.slice(-12),
    totals: totals.slice(-12)
  }
}

const aggregateTimeSeries = (timestamps, values, granularity) => {
  if (granularity === 'week') return aggregateByWeek(timestamps, values)
  return aggregateByDay(timestamps, values)
}


// Update active sessions history whenever stats refreshes
const pushActiveSessionsPoint = () => {
  const value = systemStats.value.activeSessions || 0
  const label = new Date().toLocaleTimeString('vi-VN', { hour: '2-digit', minute: '2-digit' })
  activeSessionsHistory.value.push(value)
  activeSessionsLabels.value.push(label)
  // Keep last 12 points
  if (activeSessionsHistory.value.length > 12) {
    activeSessionsHistory.value.shift()
    activeSessionsLabels.value.shift()
  }
}

// pushActiveSessionsPoint is invoked at the end of fetchSystemStats()

// Health doughnut data (return non-reactive cloned structure)
const healthDonutData = computed(() => {
  const statuses = Object.values(healthStatus.value)
  const up = statuses.filter(s => s === 'UP').length
  const down = statuses.filter(s => s === 'DOWN').length
  const unknown = statuses.length - up - down
  return markRaw({
    labels: ['Hoạt động', 'Không hoạt động', 'Chưa xác định'],
    datasets: [
      {
        data: [up, down, unknown],
        backgroundColor: ['#22c55e', '#ef4444', '#eab308'],
        borderWidth: 0
      }
    ]
  })
})

const healthDonutOptions = {
  responsive: true,
  plugins: {
    legend: { position: 'bottom' }
  }
}

// Active sessions line chart (clone arrays and mark raw to avoid reactive mutation loops)
const sessionsLineData = computed(() => markRaw({
  labels: [...activeSessionsLabels.value],
  datasets: [
    {
      label: 'Phiên đang hoạt động',
      data: [...activeSessionsHistory.value],
      borderColor: '#6366f1',
      backgroundColor: 'rgba(99, 102, 241, 0.15)',
      tension: 0.35,
      fill: true,
      pointRadius: 2
    }
  ]
}))

const sessionsLineOptions = {
  responsive: true,
  maintainAspectRatio: false,
  scales: {
    y: { beginAtZero: true, ticks: { precision: 0 } }
  },
  plugins: {
    legend: { display: false }
  }
}

// Users area chart data/options
const usersAggregated = computed(() => {
  if (usersHistory.value.length === 0) return { labels: [], totals: [] }
  
  // Convert to cumulative data for area chart
  const timestamps = usersHistory.value.map(item => item.timestamp)
  const counts = usersHistory.value.map(item => item.count)
  
  // Create cumulative counts
  let cumulativeCount = 0
  const cumulativeCounts = counts.map(count => {
    cumulativeCount += count
    return cumulativeCount
  })
  
  return aggregateTimeSeries(timestamps, cumulativeCounts, timeGranularity.value)
})

const usersAreaData = computed(() => markRaw({
  labels: [...usersAggregated.value.labels],
  datasets: [
    {
      label: 'Tổng người dùng',
      data: [...usersAggregated.value.totals],
      borderColor: '#10b981',
      backgroundColor: 'rgba(16, 185, 129, 0.3)',
      tension: 0.4,
      fill: true,
      pointRadius: 3,
      pointHoverRadius: 5,
      pointBackgroundColor: '#10b981',
      pointBorderColor: '#ffffff',
      pointBorderWidth: 2
    }
  ]
}))

const usersAreaOptions = {
  responsive: true,
  maintainAspectRatio: false,
  scales: {
    y: { 
      beginAtZero: true, 
      ticks: { precision: 0 },
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    },
    x: {
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    }
  },
  plugins: {
    legend: { display: false },
    tooltip: {
      mode: 'index',
      intersect: false,
      backgroundColor: 'rgba(0, 0, 0, 0.8)',
      titleColor: '#ffffff',
      bodyColor: '#ffffff',
      borderColor: '#10b981',
      borderWidth: 1
    }
  },
  interaction: {
    mode: 'nearest',
    axis: 'x',
    intersect: false
  }
}

// Helper: compute daily creation counts from createAt timestamps (last 7 days only)
const computeDailyCreationCounts = (creationData) => {
  const today = new Date()
  // Build map dateKey -> count of creations on that day
  const dayMap = {}
  
  console.log('Computing daily creation counts for:', creationData.length, 'items')
  
  // Count creations by day
  creationData.forEach(item => {
    const d = new Date(item.timestamp)
    const key = `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`
    dayMap[key] = (dayMap[key] || 0) + item.count
  })
  
  console.log('Day map:', dayMap)
  
  const labels = []
  const displayLabels = []
  const counts = []
  
  // Get last 7 days only
  for (let offset = 6; offset >= 0; offset--) {
    const d = new Date(today)
    d.setDate(today.getDate() - offset)
    const key = `${d.getFullYear()}-${String(d.getMonth()+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`
    const displayLabel = `${String(d.getDate()).padStart(2,'0')}/${String(d.getMonth()+1).padStart(2,'0')}`
    const count = dayMap[key] || 0
    
    labels.push(key)
    displayLabels.push(displayLabel)
    counts.push(count)
    
    console.log(`Day ${displayLabel} (${key}): ${count} creations`)
  }
  
  console.log('Final result (last 7 days):', { labels: displayLabels, counts })
  
  return { 
    labels: displayLabels, 
    counts, 
    monthYear: `${today.toLocaleString('vi-VN', { month: '2-digit' })}/${today.getFullYear()}` 
  }
}

// Users delta column chart (last 7 days only)
const usersDeltaBarData = computed(() => {
  if (usersHistory.value.length === 0) return { labels: [], datasets: [] }
  
  const { labels, counts } = computeDailyCreationCounts(usersHistory.value)
  
  return markRaw({
    labels,
    datasets: [
      {
        label: 'Người dùng mới',
        data: counts,
        backgroundColor: '#22c55e',
        borderColor: '#16a34a',
        borderWidth: 1,
        borderRadius: 4,
        borderSkipped: false
      }
    ]
  })
})

// Courses delta column chart (last 7 days only)
const coursesDeltaBarData = computed(() => {
  if (coursesHistory.value.length === 0) return { labels: [], datasets: [] }
  
  const { labels, counts } = computeDailyCreationCounts(coursesHistory.value)
  
  return markRaw({
    labels,
    datasets: [
      {
        label: 'Khóa học mới',
        data: counts,
        backgroundColor: '#8b5cf6',
        borderColor: '#7c3aed',
        borderWidth: 1,
        borderRadius: 4,
        borderSkipped: false
      }
    ]
  })
})

// Month/Year display for headers
const usersDeltaMonthYear = computed(() => {
  if (usersHistory.value.length === 0) return ''
  return computeDailyCreationCounts(usersHistory.value).monthYear
})

const coursesDeltaMonthYear = computed(() => {
  if (coursesHistory.value.length === 0) return ''
  return computeDailyCreationCounts(coursesHistory.value).monthYear
})

const deltaBarOptions = {
  responsive: true,
  maintainAspectRatio: false,
  plugins: { 
    legend: { display: false },
    tooltip: {
      backgroundColor: 'rgba(0, 0, 0, 0.8)',
      titleColor: '#ffffff',
      bodyColor: '#ffffff',
      borderColor: '#e5e7eb',
      borderWidth: 1,
      cornerRadius: 6,
      displayColors: true,
      callbacks: {
        title: function(context) {
          return `Ngày ${context[0].label}`
        },
        label: function(context) {
          return `${context.dataset.label}: ${context.parsed.y}`
        }
      }
    }
  },
  scales: {
    y: { 
      beginAtZero: true, 
      ticks: { precision: 0 },
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    },
    x: {
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    }
  },
  interaction: {
    intersect: false,
    mode: 'index'
  }
}

// Delta for users (total new users in last 7 days)
const usersDelta = computed(() => {
  if (usersHistory.value.length === 0) return 0
  
  const { counts } = computeDailyCreationCounts(usersHistory.value)
  const total = counts.reduce((sum, count) => sum + count, 0)
  console.log('Total new users in last 7 days:', total)
  return total
})

// Courses area chart
const coursesAggregated = computed(() => {
  if (coursesHistory.value.length === 0) return { labels: [], totals: [] }
  
  // Convert to cumulative data for area chart
  const timestamps = coursesHistory.value.map(item => item.timestamp)
  const counts = coursesHistory.value.map(item => item.count)
  
  // Create cumulative counts
  let cumulativeCount = 0
  const cumulativeCounts = counts.map(count => {
    cumulativeCount += count
    return cumulativeCount
  })
  
  return aggregateTimeSeries(timestamps, cumulativeCounts, timeGranularity.value)
})

const coursesAreaData = computed(() => markRaw({
  labels: [...coursesAggregated.value.labels],
  datasets: [
    {
      label: 'Tổng khóa học',
      data: [...coursesAggregated.value.totals],
      borderColor: '#8b5cf6',
      backgroundColor: 'rgba(139, 92, 246, 0.3)',
      tension: 0.4,
      fill: true,
      pointRadius: 3,
      pointHoverRadius: 5,
      pointBackgroundColor: '#8b5cf6',
      pointBorderColor: '#ffffff',
      pointBorderWidth: 2
    }
  ]
}))

const coursesAreaOptions = {
  responsive: true,
  maintainAspectRatio: false,
  scales: {
    y: { 
      beginAtZero: true, 
      ticks: { precision: 0 },
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    },
    x: {
      grid: {
        color: 'rgba(0, 0, 0, 0.1)'
      }
    }
  },
  plugins: {
    legend: { display: false },
    tooltip: {
      mode: 'index',
      intersect: false,
      backgroundColor: 'rgba(0, 0, 0, 0.8)',
      titleColor: '#ffffff',
      bodyColor: '#ffffff',
      borderColor: '#8b5cf6',
      borderWidth: 1
    }
  },
  interaction: {
    mode: 'nearest',
    axis: 'x',
    intersect: false
  }
}

// Delta for courses (total new courses in last 7 days)
const coursesDelta = computed(() => {
  if (coursesHistory.value.length === 0) return 0
  
  const { counts } = computeDailyCreationCounts(coursesHistory.value)
  const total = counts.reduce((sum, count) => sum + count, 0)
  console.log('Total new courses in last 7 days:', total)
  return total
})
</script>
