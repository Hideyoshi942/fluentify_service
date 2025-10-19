<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Loading Overlay -->
    <div v-if="isLoading" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 flex items-center space-x-3">
        <svg class="animate-spin h-6 w-6 text-teal-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span class="text-gray-700">Đang tải...</span>
      </div>
    </div>

    <!-- Navigation -->
    <DashboardHeader
      :user="{
        name: userStore.user?.username || 'User',
        level: userStore.user?.proficiencyLevel || 'Beginner',
        xp: Math.round((userStore.user?.aiProgressScore || 0) * 10),
        avatar: userStore.user?.avatarUrl || ''
      }"
      :streak="userStore.user?.learningStreak || 0"
      :last-study-date="new Date()"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />

    <!-- Main Content -->
    <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <!-- Header -->
      <div class="mb-8">
        <div class="flex items-center space-x-4 mb-4">
          <button 
            @click="router.back()"
            class="p-2 text-gray-500 hover:text-gray-700 hover:bg-gray-100 rounded-full transition-colors"
          >
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
            </svg>
          </button>
          <h1 class="text-3xl font-bold text-gray-900">Cài đặt tài khoản</h1>
        </div>
        <p class="text-gray-600">Quản lý thông tin tài khoản và bảo mật của bạn</p>
      </div>

      <!-- Settings Sections -->
      <div class="space-y-6">
        <!-- Change Password Section -->
        <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
          <div class="flex items-center justify-between mb-6">
            <div>
              <h2 class="text-xl font-bold text-gray-900 flex items-center">
                <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M5 9V7a5 5 0 0110 0v2a2 2 0 012 2v5a2 2 0 01-2 2H5a2 2 0 01-2-2v-5a2 2 0 012-2zm8-2v2H7V7a3 3 0 016 0z" clip-rule="evenodd" />
                </svg>
                Đổi mật khẩu
              </h2>
              <p class="text-sm text-gray-600 mt-1">Cập nhật mật khẩu để bảo vệ tài khoản của bạn</p>
            </div>
            <button 
              @click="togglePasswordForm"
              class="text-teal-600 hover:text-teal-700 font-medium text-sm"
            >
              {{ showPasswordForm ? 'Hủy' : 'Đổi mật khẩu' }}
            </button>
          </div>

          <!-- Password Change Form -->
          <div v-if="showPasswordForm" class="border-t border-gray-100 pt-6">
            <form @submit.prevent="handleChangePassword" class="space-y-6">
              <!-- Current Password -->
              <div>
                <label for="currentPassword" class="block text-sm font-medium text-gray-700 mb-2">
                  Mật khẩu hiện tại
                </label>
                <div class="relative">
                  <input
                    id="currentPassword"
                    v-model="passwordForm.currentPassword"
                    :type="showCurrentPassword ? 'text' : 'password'"
                    required
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                    :class="{ 'border-red-300 focus:ring-red-500': errors.currentPassword }"
                    placeholder="Nhập mật khẩu hiện tại"
                  />
                  <button
                    type="button"
                    @click="showCurrentPassword = !showCurrentPassword"
                    class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  >
                    <svg v-if="showCurrentPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                      <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                    </svg>
                    <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                      <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                    </svg>
                  </button>
                </div>
                <p v-if="errors.currentPassword" class="mt-1 text-sm text-red-600">
                  {{ errors.currentPassword }}
                </p>
              </div>

              <!-- New Password -->
              <div>
                <label for="newPassword" class="block text-sm font-medium text-gray-700 mb-2">
                  Mật khẩu mới
                </label>
                <div class="relative">
                  <input
                    id="newPassword"
                    v-model="passwordForm.newPassword"
                    :type="showNewPassword ? 'text' : 'password'"
                    required
                    minlength="8"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                    :class="{ 'border-red-300 focus:ring-red-500': errors.newPassword }"
                    placeholder="Nhập mật khẩu mới (tối thiểu 8 ký tự)"
                  />
                  <button
                    type="button"
                    @click="showNewPassword = !showNewPassword"
                    class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  >
                    <svg v-if="showNewPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                      <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                    </svg>
                    <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                      <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                    </svg>
                  </button>
                </div>
                <p v-if="errors.newPassword" class="mt-1 text-sm text-red-600">
                  {{ errors.newPassword }}
                </p>
                <p class="mt-1 text-xs text-gray-500">
                  Mật khẩu phải có ít nhất 8 ký tự
                </p>
              </div>

              <!-- Confirm New Password -->
              <div>
                <label for="confirmPassword" class="block text-sm font-medium text-gray-700 mb-2">
                  Xác nhận mật khẩu mới
                </label>
                <div class="relative">
                  <input
                    id="confirmPassword"
                    v-model="passwordForm.confirmPassword"
                    :type="showConfirmPassword ? 'text' : 'password'"
                    required
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                    :class="{ 'border-red-300 focus:ring-red-500': errors.confirmPassword }"
                    placeholder="Nhập lại mật khẩu mới"
                  />
                  <button
                    type="button"
                    @click="showConfirmPassword = !showConfirmPassword"
                    class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  >
                    <svg v-if="showConfirmPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                      <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                    </svg>
                    <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                      <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                      <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                    </svg>
                  </button>
                </div>
                <p v-if="errors.confirmPassword" class="mt-1 text-sm text-red-600">
                  {{ errors.confirmPassword }}
                </p>
              </div>

              <!-- Submit Button -->
              <div class="flex justify-end space-x-3">
                <button
                  type="button"
                  @click="togglePasswordForm"
                  class="px-6 py-3 border border-gray-300 text-gray-700 rounded-xl hover:bg-gray-50 transition-colors"
                >
                  Hủy
                </button>
                <button
                  type="submit"
                  :disabled="isChangingPassword"
                  class="px-6 py-3 bg-teal-500 text-white rounded-xl hover:bg-teal-600 disabled:bg-teal-400 disabled:cursor-not-allowed transition-colors flex items-center space-x-2"
                >
                  <svg v-if="isChangingPassword" class="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  <span>{{ isChangingPassword ? 'Đang cập nhật...' : 'Cập nhật mật khẩu' }}</span>
                </button>
              </div>
            </form>
          </div>
        </div>

        <!-- Account Security Section -->
        <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
          <h2 class="text-xl font-bold text-gray-900 mb-6 flex items-center">
            <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd" d="M18 8A6 6 0 006 8c0 7-3 9-3 9s3 2 3 9a6 6 0 0012 0c0-7 3-9 3-9s-3-2-3-9zM8 8a2 2 0 114 0 2 2 0 01-4 0z" clip-rule="evenodd" />
            </svg>
            Bảo mật tài khoản
          </h2>
          
          <div class="space-y-4">
            <div class="flex items-center justify-between p-4 bg-gray-50 rounded-xl">
              <div>
                <h3 class="font-medium text-gray-900">Xác thực hai yếu tố</h3>
                <p class="text-sm text-gray-600">Bảo vệ tài khoản bằng mã xác thực</p>
              </div>
              <button 
                @click="showInfoNotification('Xác thực hai yếu tố', 'Tính năng đang phát triển.')"
                class="text-teal-600 hover:text-teal-700 font-medium text-sm"
              >
                Thiết lập
              </button>
            </div>
            
            <div class="flex items-center justify-between p-4 bg-gray-50 rounded-xl">
              <div>
                <h3 class="font-medium text-gray-900">Phiên đăng nhập</h3>
                <p class="text-sm text-gray-600">Quản lý các thiết bị đã đăng nhập</p>
              </div>
              <button 
                @click="showInfoNotification('Phiên đăng nhập', 'Tính năng đang phát triển.')"
                class="text-teal-600 hover:text-teal-700 font-medium text-sm"
              >
                Xem tất cả
              </button>
            </div>
          </div>
        </div>

        <!-- Privacy Settings Section -->
        <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
          <h2 class="text-xl font-bold text-gray-900 mb-6 flex items-center">
            <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd" d="M3 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1z" clip-rule="evenodd" />
            </svg>
            Quyền riêng tư
          </h2>
          
          <div class="space-y-4">
            <div class="flex items-center justify-between p-4 bg-gray-50 rounded-xl">
              <div>
                <h3 class="font-medium text-gray-900">Hiển thị hồ sơ</h3>
                <p class="text-sm text-gray-600">Cho phép người khác xem hồ sơ của bạn</p>
              </div>
              <button 
                @click="showInfoNotification('Hiển thị hồ sơ', 'Tính năng đang phát triển.')"
                class="text-teal-600 hover:text-teal-700 font-medium text-sm"
              >
                Cài đặt
              </button>
            </div>
            
            <div class="flex items-center justify-between p-4 bg-gray-50 rounded-xl">
              <div>
                <h3 class="font-medium text-gray-900">Thông báo email</h3>
                <p class="text-sm text-gray-600">Quản lý email thông báo</p>
              </div>
              <button 
                @click="showInfoNotification('Thông báo email', 'Tính năng đang phát triển.')"
                class="text-teal-600 hover:text-teal-700 font-medium text-sm"
              >
                Cài đặt
              </button>
            </div>
          </div>
        </div>

        <!-- Danger Zone Section -->
        <div class="bg-white rounded-2xl shadow-sm border border-red-100 p-6">
          <h2 class="text-xl font-bold text-red-900 mb-6 flex items-center">
            <svg class="w-5 h-5 mr-2 text-red-500" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd" />
            </svg>
            Khu vực nguy hiểm
          </h2>
          
          <div class="space-y-4">
            <div class="flex items-center justify-between p-4 bg-red-50 rounded-xl">
              <div>
                <h3 class="font-medium text-red-900">Xóa tài khoản</h3>
                <p class="text-sm text-red-700">Xóa vĩnh viễn tài khoản và tất cả dữ liệu</p>
              </div>
              <button 
                @click="showInfoNotification('Xóa tài khoản', 'Tính năng đang phát triển.')"
                class="text-red-600 hover:text-red-700 font-medium text-sm"
              >
                Xóa tài khoản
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
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import NotificationToast from '../components/NotificationToast.vue'
import { removeToken } from '../stores/localStorage'
import { changePassword } from '../services/authenticationService'
import { ChangePasswordRequest } from '../dto/requests/auth/changePasswordRequest'

const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// State
const isLoading = ref(false)
const showPasswordForm = ref(false)
const isChangingPassword = ref(false)
const showCurrentPassword = ref(false)
const showNewPassword = ref(false)
const showConfirmPassword = ref(false)

// Form data
const passwordForm = reactive({
  currentPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// Form errors
const errors = reactive({
  currentPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Methods
const togglePasswordForm = () => {
  showPasswordForm.value = !showPasswordForm.value
  if (!showPasswordForm.value) {
    // Reset form when hiding
    resetPasswordForm()
  }
}

const resetPasswordForm = () => {
  passwordForm.currentPassword = ''
  passwordForm.newPassword = ''
  passwordForm.confirmPassword = ''
  errors.currentPassword = ''
  errors.newPassword = ''
  errors.confirmPassword = ''
  showCurrentPassword.value = false
  showNewPassword.value = false
  showConfirmPassword.value = false
}

const validatePasswordForm = () => {
  let isValid = true
  
  // Reset errors
  errors.currentPassword = ''
  errors.newPassword = ''
  errors.confirmPassword = ''
  
  // Validate current password
  if (!passwordForm.currentPassword) {
    errors.currentPassword = 'Vui lòng nhập mật khẩu hiện tại'
    isValid = false
  }
  
  // Validate new password
  if (!passwordForm.newPassword) {
    errors.newPassword = 'Vui lòng nhập mật khẩu mới'
    isValid = false
  } else if (passwordForm.newPassword.length < 8) {
    errors.newPassword = 'Mật khẩu phải có ít nhất 8 ký tự'
    isValid = false
  } else if (passwordForm.newPassword === passwordForm.currentPassword) {
    errors.newPassword = 'Mật khẩu mới không được trùng với mật khẩu hiện tại'
    isValid = false
  }
  
  // Validate confirm password
  if (!passwordForm.confirmPassword) {
    errors.confirmPassword = 'Vui lòng xác nhận mật khẩu mới'
    isValid = false
  } else if (passwordForm.newPassword !== passwordForm.confirmPassword) {
    errors.confirmPassword = 'Mật khẩu xác nhận không khớp'
    isValid = false
  }
  
  return isValid
}

const handleChangePassword = async () => {
  if (!validatePasswordForm()) {
    return
  }
  
  isChangingPassword.value = true
  
  try {
    const changePasswordRequest = new ChangePasswordRequest(
      passwordForm.currentPassword,
      passwordForm.newPassword
    )
    
    const response = await changePassword(changePasswordRequest)
    
    if (response && response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Mật khẩu của bạn đã được thay đổi.')
      resetPasswordForm()
      showPasswordForm.value = false
    } else {
      showErrorNotification('Cập nhật thất bại', response?.message || 'Có lỗi xảy ra. Vui lòng thử lại.')
    }
  } catch (error) {
    console.error('Change password error:', error)
    const errorMessage = error?.response?.data?.message || 'Có lỗi xảy ra. Vui lòng thử lại.'
    showErrorNotification('Cập nhật thất bại', errorMessage)
  } finally {
    isChangingPassword.value = false
  }
}

const handleLogout = async () => {
  try {
    removeToken()
    userStore.clearUser()
    showSuccessNotification('Đăng xuất thành công!', 'Bạn đã đăng xuất khỏi hệ thống.')
    
    setTimeout(() => {
      router.push('/login')
    }, 1000)
  } catch (error) {
    console.error('Logout error:', error)
    showErrorNotification('Đăng xuất thất bại', 'Vui lòng thử lại.')
  }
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

// Notification methods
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

const showInfoNotification = (title, message) => {
  notificationData.value = {
    type: 'info',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Initialize on mount
onMounted(() => {
  console.log('Account Settings page mounted')
})
</script>

<style scoped>
/* Custom animations */
@keyframes fade-in {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slide-up {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.animate-fade-in {
  animation: fade-in 0.6s ease-out;
}

.animate-slide-up {
  animation: slide-up 0.6s ease-out;
}
</style>
