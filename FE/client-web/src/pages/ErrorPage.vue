<template>
  <div class="min-h-screen bg-gray-50 flex items-center justify-center px-4">
    <div class="max-w-md w-full text-center">
      <!-- Error Icon -->
      <div class="mb-8">
        <div class="mx-auto w-24 h-24 rounded-full flex items-center justify-center" 
             :class="errorType === 'user_only' ? 'bg-orange-100' : 'bg-red-100'">
          <svg v-if="errorType === 'user_only'" class="w-12 h-12 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z" />
          </svg>
          <svg v-else class="w-12 h-12 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
          </svg>
        </div>
      </div>

      <!-- Error Title -->
      <h1 class="text-3xl font-bold text-gray-900 mb-4">
        {{ errorTitle }}
      </h1>

      <!-- Error Message -->
      <p class="text-gray-600 mb-8 leading-relaxed">
        {{ errorMessage }}
      </p>

      <!-- Action Button -->
      <div class="space-y-4">
        <button 
          @click="goHome"
          class="w-full bg-teal-600 hover:bg-teal-700 text-white font-medium py-3 px-6 rounded-lg transition-colors duration-200"
        >
          Về trang chủ
        </button>
      </div>

      <!-- Additional Info -->
      <div class="mt-8 text-sm text-gray-500">
        <p>Mã lỗi: {{ errorCode }}</p>
        <p v-if="errorDetails" class="mt-2">{{ errorDetails }}</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { getRole, getToken } from '../stores/localStorage'
import { validateToken, redirectToRoleHome } from '../utils/authUtils'

const router = useRouter()
const route = useRoute()

// Get error details from route query or use defaults
const errorCode = computed(() => route.query.code || '403')
const errorType = computed(() => route.query.type || 'unauthorized')

// Error content based on type
const errorTitle = computed(() => {
  switch (errorType.value) {
    case 'unauthorized':
      return 'Truy cập bị từ chối'
    case 'forbidden':
      return 'Không có quyền truy cập'
    case 'notfound':
      return 'Trang không tồn tại'
    case 'admin_only':
      return 'Chỉ dành cho quản trị viên'
    case 'user_only':
      return 'Truy cập bị hạn chế'
    default:
      return 'Đã xảy ra lỗi'
  }
})

const errorMessage = computed(() => {
  switch (errorType.value) {
    case 'unauthorized':
      return 'Bạn cần đăng nhập để truy cập trang này.'
    case 'forbidden':
      return 'Bạn không có quyền truy cập trang này.'
    case 'notfound':
      return 'Trang bạn đang tìm kiếm không tồn tại hoặc đã bị di chuyển.'
    case 'admin_only':
      return 'Trang này chỉ dành cho quản trị viên. Vui lòng liên hệ admin nếu bạn cần quyền truy cập.'
    case 'user_only':
      return 'Bạn không có quyền truy cập vào khu vực này. Vui lòng liên hệ quản trị viên để được hỗ trợ.'
    default:
      return 'Đã xảy ra lỗi không mong muốn. Vui lòng thử lại sau.'
  }
})

const errorDetails = computed(() => {
  switch (errorType.value) {
    case 'admin_only':
      return 'Bạn cần có quyền ADMIN để truy cập trang này.'
    case 'user_only':
      return 'Mã lỗi 403 - Forbidden: Truy cập bị từ chối do không đủ quyền hạn.'
    default:
      return null
  }
})

// Navigation method: Always decide based on token + role
const goHome = async () => {
  const token = getToken()
  if (!token) {
    router.push({ path: '/login', query: { redirect: '/home' } })
    return
  }

  const validationResult = await validateToken()
  if (!validationResult.isValid) {
    router.push({ path: '/login', query: { redirect: '/home' } })
    return
  }

  const role = validationResult.role || getRole()
  redirectToRoleHome(role)
}
</script>
