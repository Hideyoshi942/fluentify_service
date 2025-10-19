<template>
  <header class="bg-white/80 backdrop-blur-md shadow-sm border-b border-gray-100 sticky top-0 z-50">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex items-center justify-between h-16">
      <!-- Logo Section -->
      <div class="flex items-center gap-2">
        <img :src="logo" :alt="appName" class="h-9 w-9 rounded-lg shadow" />
        <span class="text-2xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">
          {{ appName }}
        </span>
      </div>

      <!-- Navigation -->
      <nav class="hidden md:flex items-center gap-8">
        <router-link 
          v-for="item in navigationItems" 
          :key="item.path"
          :to="item.path" 
          class="nav-link"
          :class="{ 'router-link-exact-active': $route.path === item.path }"
        >
          {{ item.label }}
        </router-link>
      </nav>

      <!-- Right Side Actions -->
      <div class="flex items-center gap-4">
        <!-- Learning Streak -->
        <LearningStreak 
          v-if="showStreak"
          :streak="streak" 
          :last-study-date="lastStudyDate"
          ref="streakComponent"
        />
        
        <!-- Notifications -->
        <NotificationDropdown
          v-if="showNotifications"
          :notifications="notifications"
          :notification-count="notificationCount"
          @notification-click="handleNotificationClick"
          @mark-all-read="handleMarkAllRead"
          @view-all="handleViewAllNotifications"
        />
        
        <!-- User Menu -->
        <UserMenu 
          :user="user"
          @logout="handleLogout"
        />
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
  </header>
</template>

<script setup>
import { ref } from 'vue'
import LearningStreak from '../LearningStreak.vue'
import UserMenu from './UserMenu.vue'
import NotificationDropdown from './NotificationDropdown.vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../../stores/userStore'
import { removeToken } from '../../stores/localStorage'
import NotificationToast from '../NotificationToast.vue'

const router = useRouter()
const userStore = useUserStore()

const props = defineProps({
  appName: {
    type: String,
    default: 'Fluently'
  },
  logo: {
    type: String,
    default: '/src/assets/fluently.png'
  },
  navigationItems: {
    type: Array,
    default: () => [
      { path: '/home', label: 'Trang chủ' },
      { path: '/courses', label: 'Khóa học' },
      { path: '/ai-learning', label: 'Học cùng AI' },
      { path: '/exercises', label: 'Kiểm tra trình độ' }
    ]
  },
  showStreak: {
    type: Boolean,
    default: true
  },
  showNotifications: {
    type: Boolean,
    default: true
  },
  streak: {
    type: Number,
    default: 0
  },
  lastStudyDate: {
    type: Date,
    default: () => new Date()
  },
  notificationCount: {
    type: Number,
    default: 0
  },
  notifications: {
    type: Array,
    default: () => []
  },
  user: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['logout', 'notifications-toggle', 'notification-click', 'mark-all-read', 'view-all'])

// Toast state
const showNotification = ref(false)
const notificationData = ref({ type: 'success', title: '', message: '' })

const showSuccessNotification = (title, message) => {
  notificationData.value = { type: 'success', title, message }
  showNotification.value = true
}
const showErrorNotification = (title, message) => {
  notificationData.value = { type: 'error', title, message }
  showNotification.value = true
}
const closeNotification = () => { showNotification.value = false }

const handleLogout = async () => {
  try {
    removeToken()
    userStore.clearUser()
    showSuccessNotification('Đăng xuất thành công!', 'Bạn đã đăng xuất khỏi hệ thống.')
    setTimeout(() => {
      router.push('/login')
    }, 800)
  } catch (error) {
    console.error('Logout error in header:', error)
    showErrorNotification('Đăng xuất thất bại', 'Vui lòng thử lại.')
  }
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked in header:', notification)
  emit('notification-click', notification)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read in header')
  emit('mark-all-read')
}

const handleViewAllNotifications = () => {
  console.log('View all notifications in header')
  emit('view-all')
}
</script>

<style scoped>
.nav-link {
  @apply text-gray-700 hover:text-purple-600 font-medium transition-colors relative px-2;
}
.nav-link.router-link-exact-active {
  @apply text-purple-600 font-bold;
}
</style>
