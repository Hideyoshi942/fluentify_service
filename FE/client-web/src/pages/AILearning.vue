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
      <section class="bg-gradient-to-r from-purple-600 to-blue-600 text-white py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="text-center">
            <h1 class="text-3xl font-bold mb-3">Trợ lý học tập AI</h1>
            <p class="text-lg text-purple-100 mb-6">Luyện tập kỹ năng ngôn ngữ với AI thông minh</p>
            
            <!-- Quick Stats -->
            <div class="grid grid-cols-2 md:grid-cols-4 gap-4 max-w-3xl mx-auto">
              <div class="bg-white bg-opacity-10 rounded-lg p-3 backdrop-blur-sm">
                <div class="text-xl font-bold">{{ writingTasks.length }}</div>
                <div class="text-xs text-purple-100">Nhiệm vụ viết</div>
              </div>
              <div class="bg-white bg-opacity-10 rounded-lg p-3 backdrop-blur-sm">
                <div class="text-xl font-bold">{{ speakingTasks.length }}</div>
                <div class="text-xs text-purple-100">Nhiệm vụ nói</div>
              </div>
              <div class="bg-white bg-opacity-10 rounded-lg p-3 backdrop-blur-sm">
                <div class="text-xl font-bold">{{ pronounceTasks.length }}</div>
                <div class="text-xs text-purple-100">Nhiệm vụ phát âm</div>
              </div>
              <div class="bg-white bg-opacity-10 rounded-lg p-3 backdrop-blur-sm">
                <div class="text-xl font-bold">{{ learningStreak }}</div>
                <div class="text-xs text-purple-100">Ngày học liên tiếp</div>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Writing Section -->
      <section class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="mb-6">
            <h2 class="text-xl font-bold text-gray-800 mb-2">Writing</h2>
            <p class="text-gray-600">Luyện tập kỹ năng viết với AI</p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            <!-- Add Custom Task tile -->
            <div 
              @click="showCreateTaskPopup = true"
              class="border-2 border-dashed border-gray-300 rounded-lg p-4 bg-white flex flex-col items-center justify-center text-center min-h-[140px] cursor-pointer hover:border-purple-400 hover:bg-purple-50 transition-colors"
            >
              <div class="w-8 h-8 rounded-full bg-purple-100 text-purple-600 flex items-center justify-center mb-2">
                <Icon name="PlusIcon" icon-class="w-4 h-4" />
              </div>
              <h4 class="font-semibold text-gray-800 text-sm">Thêm nhiệm vụ tùy chỉnh</h4>
              <p class="text-xs text-gray-500 mt-1">Thêm câu hỏi bạn tìm thấy ở nơi khác</p>
            </div>

            <!-- Loading state -->
            <div v-if="isLoadingWritingTasks" class="col-span-full flex justify-center py-6">
              <div class="animate-spin rounded-full h-6 w-6 border-b-2 border-purple-600"></div>
            </div>

            <!-- Writing Task cards -->
            <div
              v-for="task in writingTasks"
              :key="task.id"
              class="bg-white rounded-lg shadow-sm border border-gray-200 p-4 relative"
            >
              <span v-if="task.recommended" class="absolute -top-2 right-3 text-xs bg-purple-600 text-white px-2 py-1 rounded-full shadow">Đề xuất</span>
              <div class="flex items-start gap-3">
                <div :class="['w-8 h-8 rounded-full flex items-center justify-center', getTaskIconBg(task.type)]">
                  <Icon :name="getTaskIcon(task.type)" icon-class="w-4 h-4 text-white" />
                </div>
                <div class="flex-1">
                  <h4 class="font-semibold text-gray-800 text-sm">{{ task.title }}</h4>
                  <span class="inline-block mt-1 text-xs px-2 py-0.5 rounded-full border text-gray-700 bg-gray-50">{{ task.type }}</span>
                  <div class="text-xs text-gray-500 mt-2">{{ task.attempts > 0 ? task.attempts + ' lần thử' : 'Chưa có lần thử nào' }}</div>
                </div>
              </div>
              <div class="mt-3">
                <button @click="startTask(task)" class="px-3 py-1 text-xs rounded-lg border border-purple-600 text-purple-600 hover:bg-purple-50 flex items-center gap-1">
                  <Icon name="PlayIcon" icon-class="w-3 h-3" />
                  Bắt đầu
                </button>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Speaking Section -->
      <section class="py-8 bg-gray-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="mb-6">
            <h2 class="text-xl font-bold text-gray-800 mb-2">Speaking</h2>
            <p class="text-gray-600">Luyện tập kỹ năng nói với AI</p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            <!-- Speaking Task cards loaded from API -->
            <div
              v-for="task in speakingTasks"
              :key="task.id"
              class="bg-white rounded-lg shadow-sm border border-gray-200 p-4"
            >
              <div class="flex items-start gap-3">
                <div class="w-8 h-8 rounded-full bg-orange-100 text-orange-600 flex items-center justify-center">
                  <Icon name="MicrophoneIcon" icon-class="w-4 h-4" />
                </div>
                <div class="flex-1">
                  <h4 class="font-semibold text-gray-800 text-sm">{{ task.theme }}</h4>
                  <div class="mt-2 flex flex-wrap gap-1">
                    <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs bg-blue-100 text-blue-800">{{ task.targetLanguage }}</span>
                    <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs bg-purple-100 text-purple-800">{{ task.level }}</span>
                  </div>
                  <p class="text-xs text-gray-600 mt-2 line-clamp-2">{{ task.context }}</p>
                  <div class="text-xs text-gray-500 mt-2">{{ task.attempts > 0 ? task.attempts + ' lần thử' : 'Chưa có lần thử nào' }}</div>
                </div>
              </div>
              <div class="mt-3 flex justify-between items-center text-xs text-gray-500">
                <span>{{ formatDate(task.createdAt) }}</span>
                <button @click="goToSpeaking(task.id)" class="px-3 py-1 text-xs rounded-lg border border-purple-600 text-purple-600 hover:bg-purple-50 flex items-center gap-1">
                  <Icon name="PlayIcon" icon-class="w-3 h-3" />
                  Bắt đầu
                </button>
              </div>
            </div>
          </div>
        </div>
      </section>

      <!-- Pronounce Section -->
      <section class="py-8">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="mb-6">
            <h2 class="text-xl font-bold text-gray-800 mb-2">Pronounce</h2>
            <p class="text-gray-600">Luyện tập phát âm với AI</p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            <!-- Loading state -->
            <div v-if="isLoadingPronounceTasks" class="col-span-full flex justify-center py-6">
              <div class="animate-spin rounded-full h-6 w-6 border-b-2 border-purple-600"></div>
            </div>

            <!-- Pronounce Task cards loaded from API -->
            <div
              v-for="task in pronounceTasks"
              :key="task.id"
              class="bg-white rounded-lg shadow-sm border border-gray-200 p-4"
            >
              <div class="flex items-start gap-3">
                <div class="w-8 h-8 rounded-full bg-teal-100 text-teal-600 flex items-center justify-center">
                  <Icon name="MicrophoneIcon" icon-class="w-4 h-4" />
                </div>
                <div class="flex-1">
                  <h4 class="font-semibold text-gray-800 text-sm">{{ task.text}}</h4>
                  <div class="mt-2 flex flex-wrap gap-1">
                    <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs bg-teal-100 text-teal-800">{{ task.level }}</span>
                    <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs bg-blue-100 text-blue-800">{{ task.language }}</span>
                  </div>
                  <p class="text-xs text-gray-600 mt-2 line-clamp-2">{{ task.description }}</p>
                  <div class="text-xs text-gray-500 mt-2">{{ task.attempts > 0 ? task.attempts + ' lần thử' : 'Chưa có lần thử nào' }}</div>
                </div>
              </div>
              <div class="mt-3 flex justify-between items-center text-xs text-gray-500">
                <span>{{ formatDate(task.createdAt) }}</span>
                <button @click="goToPronounce(task.id)" class="px-3 py-1 text-xs rounded-lg border border-purple-600 text-purple-600 hover:bg-purple-50 flex items-center gap-1">
                  <Icon name="PlayIcon" icon-class="w-3 h-3" />
                  Bắt đầu
                </button>
              </div>
            </div>
          </div>
        </div>
      </section>


      <!-- AI Tips & Recommendations -->
      <section class="py-8 bg-gradient-to-r from-purple-50 to-blue-50">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <h2 class="text-xl font-bold text-gray-800 mb-6 text-center">Mẹo học tập hiệu quả</h2>
          
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
            <div
              v-for="tip in displayedTips"
              :key="tip.id"
              class="bg-white rounded-lg shadow-sm border border-gray-200 p-4"
            >
              <div class="flex items-start gap-3">
                <div :class="['w-8 h-8 rounded-full flex items-center justify-center', tip.bgColor]">
                  <Icon :name="tip.icon" :icon-class="['w-4 h-4', tip.textColor]" />
                </div>
                <div class="flex-1">
                  <h4 class="font-semibold text-gray-800 text-sm mb-2">{{ tip.title }}</h4>
                  <p class="text-xs text-gray-600 leading-relaxed">{{ tip.description }}</p>
                </div>
              </div>
            </div>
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

    <!-- Create Task Popup -->
    <div 
      v-if="showCreateTaskPopup" 
      class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50"
      @click.self="showCreateTaskPopup = false"
    >
      <div class="bg-white rounded-lg shadow-xl max-w-md w-full mx-4 max-h-[90vh] overflow-y-auto">
        <div class="p-6">
          <div class="flex items-center justify-between mb-6">
            <h3 class="text-lg font-semibold text-gray-800">Tạo nhiệm vụ</h3>
            <button 
              @click="showCreateTaskPopup = false"
              class="text-gray-400 hover:text-gray-600"
            >
              <Icon name="XMarkIcon" icon-class="w-6 h-6" />
            </button>
          </div>

          <form @submit.prevent="createCustomTask" class="space-y-4">
            <!-- Tiêu đề nhiệm vụ (moved to top) -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Tiêu đề nhiệm vụ</label>
              <input
                v-model="newTaskForm.title"
                type="text"
                placeholder="Nhập tiêu đề nhiệm vụ..."
                class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent"
                required
              />
            </div>

            <!-- Nhiệm vụ -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Nhiệm vụ</label>
              <textarea
                v-model="newTaskForm.task"
                placeholder="Mô tả nhiệm vụ..."
                rows="3"
                class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent resize-none"
                required
              ></textarea>
            </div>

            <!-- Chủ đề -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Chủ đề</label>
              <div class="relative">
                <select
                v-model="newTaskForm.topic"
                class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent appearance-none pr-10"
              >
                <option value="">Chọn chủ đề</option>
                <option value="Bar Chart">Biểu đồ thanh</option>
                <option value="Line Graph">Biểu đồ đường</option>
                <option value="Maps">Bản đồ</option>
                <option value="Multiple Graph">Biểu đồ đa dạng</option>
                <option value="Pie Chart">Biểu đồ tròn</option>
                <option value="Process Diagram">Biểu đồ quy trình</option>
                <option value="Table">Bảng</option>
                <option value="Other">Khác</option>
              </select>
              <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
              </div>
            </div>

            <!-- Ảnh (kept last) -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Ảnh</label>
              <div class="border-2 border-dashed border-gray-300 rounded-lg p-4 text-center">
                <input
                  ref="imageInput"
                  type="file"
                  accept="image/*"
                  @change="handleImageUpload"
                  class="hidden"
                />
                <div v-if="!newTaskForm.image" @click="$refs.imageInput.click()" class="cursor-pointer">
                  <Icon name="PhotoIcon" icon-class="w-8 h-8 text-gray-400 mx-auto mb-2" />
                  <p class="text-sm text-gray-500">Nhấp để tải ảnh lên</p>
                </div>
                <div v-else class="flex items-center justify-between">
                  <div class="flex items-center gap-2">
                    <Icon name="PhotoIcon" icon-class="w-5 h-5 text-green-500" />
                    <span class="text-sm text-gray-700">{{ newTaskForm.image.name }}</span>
                  </div>
                  <button 
                    type="button"
                    @click="newTaskForm.image = null"
                    class="text-red-500 hover:text-red-700"
                  >
                    <Icon name="XMarkIcon" icon-class="w-4 h-4" />
                  </button>
                </div>
              </div>
            </div>

            <!-- Buttons -->
            <div class="flex gap-3 pt-4">
              <button
                type="button"
                @click="showCreateTaskPopup = false"
                class="flex-1 px-4 py-2 text-gray-700 bg-gray-100 rounded-lg hover:bg-gray-200 transition-colors"
              >
                Hủy
              </button>
              <button
                type="submit"
                class="flex-1 px-4 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors"
              >
                Tạo nhiệm vụ
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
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
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getAllWritingTasks, createWritingTask, getWritingHistory } from '../services/aiService'
import { getAllSpeakingUser, getSpeakingHistory } from '../services/speakingService'
import httpClient from '../configurations/httpClient'
import { getPronounceHistory } from '../services/pronounceService'
import { API_CONFIG } from '../configurations/configuration'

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



// Writing Tasks - will be loaded from API
const writingTasks = ref([])
const isLoadingWritingTasks = ref(false)

// Speaking Tasks (from API)
const speakingTasks = ref([])

// Pronounce Tasks (from API)
const pronounceTasks = ref([])
const isLoadingPronounceTasks = ref(false)

const goToSpeaking = (id) => {
  router.push({ name: 'SpeakingDetail', params: { id } })
}

const goToPronounce = (id) => {
  router.push({ name: 'PronounceDetail', params: { id } })
}

const handleImageUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    newTaskForm.value.image = file
  }
}

const createCustomTask = async () => {
  try {
    console.log('Creating custom task:', newTaskForm.value)
    
    const currentTargetLanguage = userStore.user?.targetLanguage || ''
    const response = await createWritingTask(
      newTaskForm.value.topic,
      newTaskForm.value.task,
      newTaskForm.value.image,
      newTaskForm.value.title,
      currentTargetLanguage
    )
    
    if (response.code === 0) {
      showSuccessNotification('Thành công', 'Đã tạo nhiệm vụ tùy chỉnh!')
      showCreateTaskPopup.value = false
      
      // Reset form
      newTaskForm.value = {
        topic: '',
        task: '',
        image: null,
        title: ''
      }
      
      // Reload writing tasks
      await loadWritingTasks()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi tạo nhiệm vụ')
    }
  } catch (error) {
    console.error('Error creating custom task:', error)
    showErrorNotification('Lỗi', 'Không thể tạo nhiệm vụ. Vui lòng thử lại.')
  }
}

const loadWritingTasks = async () => {
  try {
    isLoadingWritingTasks.value = true
    const response = await getAllWritingTasks()
    
    if (response.code === 0 && response.result) {
      // Transform API response to match our UI format
      writingTasks.value = response.result.map(task => ({
        id: task.id,
        title: task.title,
        type: task.theme,
        icon: 'DocumentTextIcon',
        iconBg: 'bg-blue-500',
        recommended: false,
        attempts: 0,
        description: task.description,
        imageUrl: task.imageUrl,
        createdAt: task.createdAt
      }))

      // After loading tasks, fetch attempts count from writing history in parallel
      try {
        const attemptsList = await Promise.all(
          writingTasks.value.map(async (t) => {
            try {
              const hist = await getWritingHistory(t.id)
              const list = hist?.result || hist?.data || []
              return Array.isArray(list) ? list.length : 0
            } catch (e) {
              console.warn('Failed to load history for writing:', t.id, e)
              return 0
            }
          })
        )
        writingTasks.value = writingTasks.value.map((t, idx) => ({ ...t, attempts: attemptsList[idx] || 0 }))
      } catch (e) {
        console.warn('Failed to compute attempts for writings:', e)
      }
    }
  } catch (error) {
    console.error('Error loading writing tasks:', error)
    showErrorNotification('Lỗi', 'Không thể tải danh sách nhiệm vụ viết')
  } finally {
    isLoadingWritingTasks.value = false
  }
}

const loadSpeakingTasks = async () => {
  try {
    const response = await getAllSpeakingUser()
    const list = response?.result || response?.data || []
    speakingTasks.value = (Array.isArray(list) ? list : []).map(t => ({ ...t, attempts: 0 }))

    // Fetch attempts for each speaking task from history
    try {
      const counts = await Promise.all(
        speakingTasks.value.map(async (t) => {
          try {
            const hist = await getSpeakingHistory(t.id)
            const items = hist?.result || hist?.data || []
            return Array.isArray(items) ? items.length : 0
          } catch (e) {
            console.warn('Failed to load speaking history for', t.id, e)
            return 0
          }
        })
      )
      speakingTasks.value = speakingTasks.value.map((t, i) => ({ ...t, attempts: counts[i] || 0 }))
    } catch (e) {
      console.warn('Failed computing speaking attempts', e)
    }
  } catch (error) {
    console.error('Error loading speaking tasks:', error)
    showErrorNotification('Lỗi', 'Không thể tải danh sách speaking')
  }
}

// Temporary function to get pronounce tasks
const getAllPronounce = async () => {
  try {
    const response = await httpClient.speechVoiceServiceClient.get(API_CONFIG.PRONOUNCE_TASK_GET_ALL)
    return response.data
  } catch (error) {
    console.error('Error getting all pronounce:', error)
    throw error
  }
}

const loadPronounceTasks = async () => {
  try {
    isLoadingPronounceTasks.value = true
    const response = await getAllPronounce()
    const list = response?.result || response?.data || []
    pronounceTasks.value = (Array.isArray(list) ? list : []).map(t => ({ ...t, attempts: 0 }))

    // Fetch attempts for each pronounce task from history
    try {
      const counts = await Promise.all(
        pronounceTasks.value.map(async (t) => {
          try {
            const hist = await getPronounceHistory(t.id)
            const items = hist?.result || hist?.data || []
            return Array.isArray(items) ? items.length : 0
          } catch (e) {
            console.warn('Failed to load pronounce history for', t.id, e)
            return 0
          }
        })
      )
      pronounceTasks.value = pronounceTasks.value.map((t, i) => ({ ...t, attempts: counts[i] || 0 }))
    } catch (e) {
      console.warn('Failed computing pronounce attempts', e)
    }
  } catch (error) {
    console.error('Error loading pronounce tasks:', error)
    showErrorNotification('Lỗi', 'Không thể tải danh sách pronounce')
  } finally {
    isLoadingPronounceTasks.value = false
  }
}

const formatDate = (iso) => {
  if (!iso) return ''
  try { return new Date(iso).toLocaleString() } catch { return iso }
}

// Navigate to Writing detail page
const startTask = (task) => {
  if (!task || !task.id) return
  router.push({ name: 'WritingDetail', params: { id: task.id } })
}

const showErrorNotification = (title, message) => {
  notificationData.value = {
    type: 'error',
    title,
    message
  }
  showNotification.value = true
}

// Helper functions for task icons and colors
const getTaskIcon = (taskType) => {
  const iconMap = {
    'Bar Chart': 'ChartBarIcon',
    'Line Graph': 'ChartLineIcon',
    'Maps': 'MapIcon',
    'Multiple Graph': 'ChartPieIcon',
    'Pie Chart': 'ChartPieIcon',
    'Process Diagram': 'FlowChartIcon',
    'Table': 'TableCellsIcon',
    'Other': 'DocumentTextIcon'
  }
  return iconMap[taskType] || 'DocumentTextIcon'
}

const getTaskIconBg = (taskType) => {
  const bgMap = {
    'Bar Chart': 'bg-blue-500',
    'Line Graph': 'bg-green-500',
    'Maps': 'bg-red-500', 
    'Multiple Graph': 'bg-purple-500',
    'Pie Chart': 'bg-orange-500',
    'Process Diagram': 'bg-indigo-500',
    'Table': 'bg-gray-500',
    'Other': 'bg-teal-500'
  }
  return bgMap[taskType] || 'bg-blue-500'
}


// Removed progress-related data (skillsProgress, weeklyActivity)

// AI Tips
const aiTips = ref([
  {
    id: 1,
    title: 'Luyện tập đều đặn',
    description: 'Dành 15-30 phút mỗi ngày để luyện tập với AI sẽ giúp bạn cải thiện nhanh chóng.',
    icon: 'FireIcon',
    bgColor: 'bg-red-100',
    textColor: 'text-red-700'
  },
  {
    id: 2,
    title: 'Đa dạng kỹ năng',
    description: 'Kết hợp luyện viết, nói và phát âm để phát triển toàn diện khả năng ngôn ngữ.',
    icon: 'StarIcon',
    bgColor: 'bg-yellow-100',
    textColor: 'text-yellow-700'
  },
  {
    id: 3,
    title: 'Phản hồi AI',
    description: 'Chú ý đến gợi ý và đánh giá của AI để hiểu điểm yếu và cải thiện.',
    icon: 'CheckCircleIcon',
    bgColor: 'bg-green-100',
    textColor: 'text-green-700'
  },
  {
    id: 4,
    title: 'Đặt mục tiêu nhỏ',
    description: 'Chia nhỏ mục tiêu lớn thành các bước nhỏ dễ hoàn thành để duy trì động lực.',
    icon: 'FlagIcon',
    bgColor: 'bg-blue-100',
    textColor: 'text-blue-700'
  },
  {
    id: 5,
    title: 'Ôn tập thông minh',
    description: 'Sử dụng phương pháp lặp lại ngắt quãng (spaced repetition) để ghi nhớ lâu.',
    icon: 'ClockIcon',
    bgColor: 'bg-purple-100',
    textColor: 'text-purple-700'
  },
  {
    id: 6,
    title: 'Ứng dụng thực tế',
    description: 'Áp dụng kiến thức vào tình huống thực tế để tăng khả năng ghi nhớ.',
    icon: 'LightBulbIcon',
    bgColor: 'bg-orange-100',
    textColor: 'text-orange-700'
  }
])

const displayedTips = computed(() => {
  const list = [...aiTips.value]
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

// Create Task Popup
const showCreateTaskPopup = ref(false)
const newTaskForm = ref({
  topic: '',
  task: '',
  image: null,
  title: ''
})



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

// Lifecycle
onMounted(async () => {
  console.log('AI Learning page mounted')
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  
  // Load writing tasks from API
  await loadWritingTasks()
  // Load speaking tasks for user
  await loadSpeakingTasks()
  // Load pronounce tasks for user
  await loadPronounceTasks()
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
