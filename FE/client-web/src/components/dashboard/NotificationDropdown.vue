<template>
  <div class="relative notification-dropdown-container">
    <!-- Notification Button -->
    <button 
      class="relative focus:outline-none group"
      @click="toggleNotifications"
    >
      <svg class="w-6 h-6 text-gray-500 hover:text-purple-600 transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
      </svg>
      <span v-if="notificationCount > 0" class="absolute -top-1 -right-1 bg-red-500 text-white text-xs rounded-full px-1.5 animate-pulse">
        {{ notificationCount }}
      </span>
    </button>

    <!-- Notification Dropdown -->
    <div 
      v-if="isOpen"
      class="absolute top-full right-0 mt-2 w-80 bg-white shadow-lg rounded-lg border border-gray-100 z-50 max-h-96 overflow-y-auto"
    >
      <!-- Header -->
      <div class="flex items-center justify-between p-4 border-b border-gray-100">
        <h3 class="text-sm font-semibold text-gray-800">Thông báo</h3>
        <button 
          @click="markAllAsRead"
          class="text-xs text-purple-600 hover:text-purple-700 font-medium"
        >
          Đánh dấu tất cả đã đọc
        </button>
      </div>

      <!-- Notifications List -->
      <div class="p-2">
        <div v-if="notifications.length === 0" class="text-center py-8">
          <svg class="w-12 h-12 text-gray-300 mx-auto mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
          </svg>
          <p class="text-sm text-gray-500">Không có thông báo</p>
          <p class="text-xs text-gray-400 mt-1">Chúng tôi sẽ thông báo khi có điều quan trọng xảy ra</p>
        </div>
        
        <div v-else>
          <div 
            v-for="notification in notifications" 
            :key="notification.id"
            @click="handleNotificationClick(notification)"
            class="flex items-start gap-3 p-3 hover:bg-gray-50 rounded-lg cursor-pointer transition-colors"
            :class="{ 'bg-purple-50': !notification.read }"
          >
            <!-- Notification Icon -->
            <div class="flex-shrink-0">
              <div class="w-8 h-8 rounded-full flex items-center justify-center"
                   :class="getNotificationIconClass(notification.type)">
                <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path v-if="notification.type === 'HIGH'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                  <path v-else-if="notification.type === 'NORMAL'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                  <path v-else-if="notification.type === 'LOW'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                  <path v-else stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6.002 6.002 0 00-4-5.659V5a2 2 0 10-4 0v.341C7.67 6.165 6 8.388 6 11v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
                </svg>
              </div>
            </div>

            <!-- Notification Content -->
            <div class="flex-1 min-w-0">
              <p class="text-sm font-medium text-gray-800 mb-1">{{ notification.title }}</p>
              <p class="text-xs text-gray-600 mb-2">{{ notification.message }}</p>
              <div class="flex items-center justify-between">
                <span class="text-xs text-gray-400">{{ notification.time }}</span>
                <div v-if="!notification.read" class="w-2 h-2 bg-purple-500 rounded-full"></div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Footer -->
      <div v-if="notifications.length > 0" class="p-3 border-t border-gray-100">
        <button 
          @click="viewAllNotifications"
          class="w-full text-center text-sm text-purple-600 hover:text-purple-700 font-medium py-2"
        >
          Xem tất cả thông báo
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'

const props = defineProps({
  notifications: {
    type: Array,
    default: () => []
  },
  notificationCount: {
    type: Number,
    default: 0
  }
})

const emit = defineEmits(['notification-click', 'mark-all-read', 'view-all'])

const isOpen = ref(false)

// Debounce toggle to prevent multiple rapid clicks
let toggleTimeout = null
const toggleNotifications = () => {
  if (toggleTimeout) {
    clearTimeout(toggleTimeout)
  }
  
  toggleTimeout = setTimeout(() => {
    console.log('Toggle notifications clicked, current state:', isOpen.value)
    isOpen.value = !isOpen.value
  }, 50) // 50ms debounce
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  emit('notification-click', notification)
}

const markAllAsRead = () => {
  console.log('Mark all as read clicked')
  emit('mark-all-read')
}

const viewAllNotifications = () => {
  console.log('View all notifications clicked')
  emit('view-all')
  isOpen.value = false
}

const getNotificationIconClass = (type) => {
  switch (type) {
    case 'success':
      return 'bg-green-500'
    case 'warning':
      return 'bg-yellow-500'
    case 'error':
      return 'bg-red-500'
    default:
      return 'bg-blue-500'
  }
}

// Close dropdown when clicking outside
const handleClickOutside = (event) => {
  // Only close if clicking outside the entire NotificationDropdown component
  const notificationElement = event.target.closest('.notification-dropdown-container')
  if (!notificationElement) {
    isOpen.value = false
  }
}

onMounted(() => {
  // Use a small delay to avoid conflicts with other click handlers
  setTimeout(() => {
    document.addEventListener('click', handleClickOutside, { capture: true })
  }, 100)
})

onUnmounted(() => {
  document.removeEventListener('click', handleClickOutside, { capture: true })
  if (toggleTimeout) {
    clearTimeout(toggleTimeout)
  }
})
</script>
