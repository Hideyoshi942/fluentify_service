<template>
  <div v-if="show" class="fixed inset-0 z-50 flex items-center justify-center p-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" @click="onBackdropClick"></div>
    <div class="relative bg-white rounded-xl shadow-2xl w-full max-w-4xl mx-auto max-h-[90vh] overflow-hidden">
      <!-- Header -->
      <div class="px-8 py-6 border-b border-gray-100 bg-gradient-to-r from-teal-50 to-blue-50">
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4">
            <!-- User Avatar -->
            <div class="relative">
              <div v-if="isLoadingProfile" class="h-16 w-16 rounded-full bg-gray-200 flex items-center justify-center">
                <svg class="animate-spin h-6 w-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                </svg>
              </div>
              <img 
                v-else-if="userProfile?.avatarUrl" 
                :src="userProfile.avatarUrl" 
                :alt="user?.displayName"
                class="h-16 w-16 rounded-full object-cover border-4 border-white shadow-lg"
                @error="handleAvatarError"
              />
              <div v-else class="h-16 w-16 rounded-full bg-gradient-to-br from-teal-400 to-blue-500 flex items-center justify-center border-4 border-white shadow-lg">
                <span class="text-white text-xl font-bold">{{ getUserInitial(user) }}</span>
              </div>
            </div>
            <div>
              <h3 class="text-2xl font-bold text-gray-900">{{ user?.displayName || 'Người dùng' }}</h3>
              <p class="text-sm text-gray-600 mt-1">{{ user?.email }}</p>
              <div class="flex items-center space-x-2 mt-2">
                <span :class="[
                  'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium',
                  user?.statusClass || 'bg-gray-100 text-gray-800'
                ]">
                  {{ user?.statusText || 'Chưa xác thực' }}
                </span>
                <span class="text-xs text-gray-500">ID: {{ user?.id }}</span>
              </div>
            </div>
          </div>
          <button class="text-gray-400 hover:text-gray-600 transition-colors duration-200 p-2 rounded-full hover:bg-gray-100" @click="$emit('close')">
            <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd"/>
            </svg>
          </button>
        </div>
      </div>

      <!-- Content -->
      <div class="px-8 py-6 space-y-6 overflow-y-auto max-h-[calc(90vh-140px)]">
        <!-- Loading State -->
        <div v-if="isLoadingProfile" class="flex items-center justify-center py-12">
          <div class="flex items-center space-x-3">
            <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
            </svg>
            <span class="text-gray-600">Đang tải thông tin chi tiết...</span>
          </div>
        </div>

        <!-- User Information -->
        <div v-else class="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <!-- Account Information -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-teal-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M10 9a3 3 0 100-6 3 3 0 000 6zm-7 9a7 7 0 1114 0H3z" clip-rule="evenodd"/>
              </svg>
              Thông tin tài khoản
            </h4>
            <div class="space-y-4">
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Email:</span>
                <span class="text-sm text-gray-900">{{ user?.email || 'Chưa có' }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Tên người dùng:</span>
                <span class="text-sm text-gray-900">{{ user?.displayName || 'Chưa có' }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Trạng thái:</span>
                <span :class="[
                  'inline-flex items-center px-2 py-1 rounded-full text-xs font-medium',
                  user?.statusClass || 'bg-gray-100 text-gray-800'
                ]">
                  {{ user?.statusText || 'Chưa xác thực' }}
                </span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Ngày tham gia:</span>
                <span class="text-sm text-gray-900">{{ user?.formattedCreatedAt || 'Chưa có' }}</span>
              </div>
            </div>
          </div>

          <!-- Personal Information -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-blue-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M7 2a1 1 0 011 1v1h3a1 1 0 110 2H9.578a18.87 18.87 0 01-1.724 4.674c-.29.61-.373 1.25-.275 1.88a1.768 1.768 0 01-.174 1.196H9a1 1 0 110 2H8a1 1 0 01-1-1v-1H5a1 1 0 110-2h1.072c.295-.456.491-.948.607-1.442a.706.706 0 00-.149-.361C5.995 7.228 5.999 7.114 6 7v1a1 1 0 11-2 0V6a1 1 0 011-1z" clip-rule="evenodd"/>
              </svg>
              Thông tin cá nhân
            </h4>
            <div class="space-y-4">
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Giới tính:</span>
                <span class="text-sm text-gray-900">{{ formatGender(userProfile?.gender) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Ngày sinh:</span>
                <span class="text-sm text-gray-900">{{ formatDate(userProfile?.birthday) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Quốc gia:</span>
                <span class="text-sm text-gray-900">{{ userProfile?.country || 'Chưa có' }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Ngôn ngữ mẹ đẻ:</span>
                <span class="text-sm text-gray-900">{{ formatLanguage(userProfile?.nativeLanguage) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Ngôn ngữ đang học:</span>
                <span class="text-sm text-gray-900">{{ formatLanguage(userProfile?.targetLanguage) }}</span>
              </div>
            </div>
          </div>

          <!-- Learning Information -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-purple-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path d="M2 10a8 8 0 018-8v8h8a8 8 0 11-16 0z"/>
                <path d="M12 2.252A8.014 8.014 0 0117.748 8H12V2.252z"/>
              </svg>
              Thông tin học tập
            </h4>
            <div class="space-y-4">
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Trình độ:</span>
                <span class="text-sm text-gray-900">{{ formatProficiency(userProfile?.proficiencyLevel) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Mục tiêu học tập:</span>
                <span class="text-sm text-gray-900">{{ userProfile?.learningGoal || 'Chưa có' }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Giờ học tích lũy:</span>
                <span class="text-sm text-gray-900">{{ formatHours(userProfile?.totalLearningHours) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Điểm AI:</span>
                <span class="text-sm text-gray-900">{{ formatScore(userProfile?.aiProgressScore) }}</span>
              </div>
              <div class="flex justify-between items-center py-2 border-b border-gray-100">
                <span class="text-sm font-medium text-gray-600">Chuỗi ngày học:</span>
                <span class="text-sm text-gray-900">{{ formatStreak(userProfile?.learningStreak) }}</span>
              </div>
            </div>
          </div>

          <!-- Statistics Card -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-green-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M3 3a1 1 0 000 2v8a2 2 0 002 2h2.586l-1.293 1.293a1 1 0 101.414 1.414L10 15.414l2.293 2.293a1 1 0 001.414-1.414L12.414 15H15a2 2 0 002-2V5a1 1 0 100-2H3zm11.707 4.707a1 1 0 00-1.414-1.414L10 9.586 8.707 8.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"/>
              </svg>
              Thống kê
            </h4>
            <div class="grid grid-cols-2 gap-4">
              <div class="text-center p-4 bg-gradient-to-br from-teal-50 to-teal-100 rounded-lg">
                <div class="text-2xl font-bold text-teal-600">{{ userProfile?.totalLearningHours || 0 }}</div>
                <div class="text-sm text-teal-700">Giờ học</div>
              </div>
              <div class="text-center p-4 bg-gradient-to-br from-blue-50 to-blue-100 rounded-lg">
                <div class="text-2xl font-bold text-blue-600">{{ userProfile?.learningStreak || 0 }}</div>
                <div class="text-sm text-blue-700">Ngày liên tiếp</div>
              </div>
              <div class="text-center p-4 bg-gradient-to-br from-purple-50 to-purple-100 rounded-lg">
                <div class="text-2xl font-bold text-purple-600">{{ formatScore(userProfile?.aiProgressScore) }}</div>
                <div class="text-sm text-purple-700">Điểm AI</div>
              </div>
              <div class="text-center p-4 bg-gradient-to-br from-green-50 to-green-100 rounded-lg">
                <div class="text-2xl font-bold text-green-600">{{ userProfile?.proficiencyLevel || 'N/A' }}</div>
                <div class="text-sm text-green-700">Trình độ</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Footer -->
      <div class="px-8 py-6 border-t border-gray-100 bg-gray-50 flex justify-end space-x-3">
        <button @click="$emit('close')" class="px-6 py-3 rounded-lg bg-white text-gray-700 hover:bg-gray-50 border border-gray-300 transition-all duration-200 font-medium">
          Đóng
        </button>
        <button @click="handleEdit" class="px-6 py-3 rounded-lg bg-gradient-to-r from-teal-600 to-blue-600 text-white hover:from-teal-700 hover:to-blue-700 transition-all duration-200 font-medium shadow-lg hover:shadow-xl">
          Chỉnh sửa
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, computed } from 'vue'
import { getProfileByAccountId } from '../../services/userService'

const props = defineProps({
  show: { type: Boolean, default: false },
  user: { type: Object, default: null },
})

const emit = defineEmits(['close', 'edit'])

const userProfile = ref(null)
const isLoadingProfile = ref(false)

// Watch for user changes and load profile
watch(() => props.user, async (user) => {
  if (user && props.show) {
    await loadUserProfile(user.id)
  }
}, { immediate: true })

// Watch for modal show/hide
watch(() => props.show, async (show) => {
  if (show && props.user) {
    await loadUserProfile(props.user.id)
  }
})

const loadUserProfile = async (userId) => {
  if (!userId) return
  
  try {
    isLoadingProfile.value = true
    const response = await getProfileByAccountId(userId)
    
    if (response.code === 0 && response.result) {
      userProfile.value = response.result
    }
  } catch (error) {
    console.error('Error loading user profile:', error)
  } finally {
    isLoadingProfile.value = false
  }
}

const onBackdropClick = () => emit('close')

const handleEdit = () => {
  emit('edit', props.user)
}

const getUserInitial = (user) => {
  if (!user) return '?'
  const name = user.displayName || user.email || ''
  return name.charAt(0).toUpperCase()
}

const handleAvatarError = (event) => {
  event.target.style.display = 'none'
}

// Formatting functions
const formatGender = (gender) => {
  if (!gender) return 'Chưa có'
  const genderMap = {
    'Male': 'Nam',
    'Female': 'Nữ',
    'Other': 'Khác'
  }
  return genderMap[gender] || gender
}

const formatDate = (date) => {
  if (!date) return 'Chưa có'
  try {
    return new Date(date).toLocaleDateString('vi-VN')
  } catch {
    return date
  }
}

const formatLanguage = (lang) => {
  if (!lang) return 'Chưa có'
  const langMap = {
    'vi': 'Tiếng Việt',
    'en': 'English',
    'ja': '日本語',
    'ko': '한국어',
    'zh': '中文',
    'th': 'ไทย',
    'id': 'Bahasa Indonesia',
    'ms': 'Bahasa Melayu'
  }
  return langMap[lang] || lang
}

const formatProficiency = (level) => {
  if (!level) return 'Chưa có'
  const levelMap = {
    'A1': 'A1 - Sơ cấp',
    'A2': 'A2 - Sơ cấp',
    'B1': 'B1 - Trung cấp',
    'B2': 'B2 - Trung cấp',
    'C1': 'C1 - Cao cấp',
    'C2': 'C2 - Cao cấp'
  }
  return levelMap[level] || level
}

const formatHours = (hours) => {
  if (!hours || hours === 0) return '0 giờ'
  return `${hours} giờ`
}

const formatScore = (score) => {
  if (score === null || score === undefined) return 'Chưa có'
  return score.toFixed(2)
}

const formatStreak = (streak) => {
  if (!streak || streak === 0) return '0 ngày'
  return `${streak} ngày`
}
</script>
