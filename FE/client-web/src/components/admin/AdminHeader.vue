<template>
  <header class="bg-white shadow-sm border-b border-gray-200 flex-shrink-0">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
      <div class="flex justify-between items-center h-16">
        <!-- Logo and Title -->
        <div class="flex items-center">
          <div class="flex-shrink-0 flex items-center">
            <img src="../../assets/fluently.png" alt="Fluently Logo" class="h-8 w-8 rounded-lg">
            <span class="ml-3 text-xl font-bold text-gray-900">Fluently Admin</span>
          </div>
        </div>
        
        <!-- Header Actions -->
        <div class="flex items-center space-x-4">
          <!-- Mobile menu button -->
          <button @click="$emit('toggleMobileMenu')" class="md:hidden p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
            </svg>
          </button>
          
          <!-- Notifications -->
          <button class="p-2 text-gray-400 hover:text-gray-600 transition-colors">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-5 5v-5z"></path>
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 7h6m0 10v-3m-3 3h.01M9 17h.01M9 14h.01M12 14h.01M15 11h.01M12 11h.01M9 11h.01M7 21h10a2 2 0 002-2V5a2 2 0 00-2 2v14a2 2 0 002 2z"></path>
            </svg>
          </button>
          
          <!-- User Menu -->
          <div class="relative user-menu-container">
            <button @click="showUserMenu = !showUserMenu" class="flex items-center space-x-2 text-gray-700 hover:text-gray-900">
              <!-- Avatar with fallback -->
              <div v-if="userAvatar && !avatarError" class="w-8 h-8 rounded-full overflow-hidden border-2 border-gray-200">
                <img 
                  :src="userAvatar" 
                  :alt="userName || 'Admin'"
                  class="w-full h-full object-cover"
                  @error="handleAvatarError"
                />
              </div>
              <div v-else class="w-8 h-8 bg-gradient-to-br from-teal-400 to-teal-600 rounded-full flex items-center justify-center">
                <span class="text-white text-sm font-medium">{{ getUserInitial() }}</span>
              </div>
              <span class="text-sm font-medium">{{ userName || 'Admin' }}</span>
              <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M5.293 7.293a1 1 0 011.414 0L10 10.586l3.293-3.293a1 1 0 111.414 1.414l-4 4a1 1 0 01-1.414 0l-4-4a1 1 0 010-1.414z" clip-rule="evenodd"></path>
              </svg>
            </button>
            
            <!-- Dropdown Menu -->
            <div v-if="showUserMenu" class="absolute right-0 mt-2 w-48 bg-white rounded-md shadow-lg py-1 z-50">
              <button @click="navigateToProfile" class="block w-full text-left px-4 py-2 text-sm text-gray-700 hover:bg-gray-100">
                Hồ sơ cá nhân
              </button>
              <hr class="my-1">
              <button 
                @click="handleLogout" 
                :disabled="isLoggingOut"
                class="block w-full text-left px-4 py-2 text-sm text-red-600 hover:bg-red-50 disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2"
              >
                <svg v-if="isLoggingOut" class="w-4 h-4 animate-spin" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                {{ isLoggingOut ? 'Đang đăng xuất...' : 'Đăng xuất' }}
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  </header>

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
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../../stores/userStore'
import { useAdminStore } from '../../stores/adminStore'
import { logOut } from '../../services/authenticationService'
import { LogoutRequest } from '../../dto/requests/auth/logoutRequest'
import NotificationToast from '../NotificationToast.vue'

const router = useRouter()
const userStore = useUserStore()
const adminStore = useAdminStore()
const showUserMenu = ref(false)
const isLoggingOut = ref(false)
const avatarError = ref(false)

// Get user data from store
const userAvatar = computed(() => userStore.userAvatar)
const userName = computed(() => userStore.userName)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Helper function to get user initial
const getUserInitial = () => {
  const name = userName.value
  return name ? name.charAt(0).toUpperCase() : 'A'
}

// Handle avatar loading error
const handleAvatarError = () => {
  avatarError.value = true
}

const handleLogout = async () => {
  if (isLoggingOut.value) return // Prevent multiple clicks
  
  try {
    isLoggingOut.value = true
    showUserMenu.value = false
    
    // Create logout request
    const logoutRequest = new LogoutRequest()
    
    // Call logout API
    await logOut(logoutRequest)
    
    // Clear user store
    userStore.clearUser()
    
    // Show success notification
    showSuccessNotification('Đăng xuất thành công', 'Bạn đã đăng xuất khỏi hệ thống.')
    
    // Redirect to login page after a short delay
    setTimeout(() => {
      router.push('/login')
    }, 1500)
    
  } catch (error) {
    console.error('Logout error:', error)
    // Even if API call fails, clear local data and redirect
    userStore.clearUser()
    showErrorNotification('Đăng xuất thất bại', 'Vui lòng thử lại.')
    
    setTimeout(() => {
      router.push('/login')
    }, 2000)
  } finally {
    isLoggingOut.value = false
  }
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

const navigateToProfile = () => {
  showUserMenu.value = false
  adminStore.setActiveTab('profile')
}

// Close user menu when clicking outside
const handleClickOutside = (event) => {
  const userMenu = document.querySelector('.user-menu-container')
  if (userMenu && !userMenu.contains(event.target)) {
    showUserMenu.value = false
  }
}

onMounted(async () => {
  // Ensure user profile is loaded
  if (!userStore.user) {
    await userStore.fetchUserProfile()
  }
  
  document.addEventListener('click', handleClickOutside)
})

onUnmounted(() => {
  document.removeEventListener('click', handleClickOutside)
})

defineEmits(['toggleMobileMenu'])
</script>
