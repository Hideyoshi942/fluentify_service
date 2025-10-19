<template>
  <div class="min-h-screen flex">
    <!-- Left Side - Hero Image -->
    <div
      class="hidden lg:flex lg:w-1/2 bg-gradient-to-br from-blue-600 to-blue-800 relative overflow-hidden rounded-r-3xl">
      <div class="absolute inset-0 bg-black bg-opacity-30"></div>
      <div class="absolute inset-0 bg-cover bg-center"
        style="background-image: url('https://images.unsplash.com/photo-1497486751825-1233686d5d80?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1469&q=80')">
      </div>
      <div class="relative z-10 flex flex-col justify-end p-12 text-white">
        <h1 class="text-5xl font-bold mb-4 leading-tight">
          Xác thực mã bảo mật
        </h1>
        <p class="text-xl text-blue-100 leading-relaxed">
          Nhập mã 6 chữ số đã được gửi đến email của bạn để tiếp tục đặt lại mật khẩu.
        </p>
      </div>
      <div class="absolute top-8 right-8 w-20 h-20 bg-white bg-opacity-10 rounded-full"></div>
      <div class="absolute top-32 right-20 w-12 h-12 bg-white bg-opacity-5 rounded-full"></div>
    </div>

    <!-- Right Side - Code Verification Form -->
    <div class="flex-1 flex items-center justify-center p-8 lg:p-16 bg-white">
      <div class="w-full max-w-md">
        <div class="text-center mb-10 animate-fade-in">
          <h2 class="text-2xl font-bold text-gray-800 mb-2">Nhập mã xác thực</h2>
        </div>
        
        <!-- Email Display -->
        <div class="bg-gray-50 rounded-lg p-4 mb-6 text-center">
          <p class="text-sm text-gray-500 mb-1">Mã đã được gửi đến:</p>
          <p class="text-gray-800 font-medium">{{ email }}</p>
        </div>

        <p class="text-gray-600 text-center mb-8 leading-relaxed animate-slide-up" style="animation-delay: 0.2s">
          Nhập mã 6 chữ số từ email của bạn
        </p>

        <!-- Code Input -->
        <form @submit.prevent="handleSubmit" class="space-y-6">
          <div class="animate-slide-up" style="animation-delay: 0.3s">
            <div class="flex justify-center gap-3 mb-4">
              <input
                v-for="(digit, index) in 6"
                :key="index"
                v-model="code[index]"
                type="text"
                maxlength="1"
                class="w-12 h-12 text-center text-xl font-bold border-2 border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all duration-200"
                :class="{ 'border-red-300 focus:ring-red-500': error }"
                @input="handleCodeInput($event, index)"
                @keydown="handleKeydown($event, index)"
                @paste="handlePaste"
                ref="codeInputs"
              >
            </div>
            <p v-if="error" class="mt-2 text-sm text-red-600 text-center">{{ error }}</p>
          </div>

          <!-- Timer and Resend -->
          <div class="text-center space-y-4">
            <div v-if="countdown > 0" class="text-sm text-gray-500">
              Gửi lại mã trong {{ countdown }} giây
            </div>
            <button
              v-else
              type="button"
              @click="resendCode"
              :disabled="resendLoading"
              class="text-blue-600 hover:text-blue-700 text-sm font-medium disabled:text-gray-400 disabled:cursor-not-allowed"
            >
              <span v-if="resendLoading">Đang gửi...</span>
              <span v-else>Gửi lại mã</span>
            </button>
          </div>

          <button
            type="submit"
            class="w-full bg-blue-600 hover:bg-blue-700 disabled:bg-blue-400 text-white font-medium py-4 px-8 rounded-full transition-all duration-200 transform hover:scale-105 active:scale-95 shadow-lg hover:shadow-xl animate-slide-up"
            style="animation-delay: 0.4s"
            :disabled="loading || !isCodeComplete"
          >
            <span v-if="loading" class="inline-flex items-center">
              <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Đang xác thực...
            </span>
            <span v-else>Xác thực mã</span>
          </button>
        </form>

        <!-- Success Message -->
        <div v-if="success" class="mt-6 bg-green-50 border border-green-200 text-green-800 rounded-lg p-4 text-center animate-fade-in">
          Mã xác thực thành công! Đang chuyển hướng...
        </div>

        <!-- Back to Login -->
        <div class="mt-6 text-center">
          <router-link to="/login" class="text-blue-600 hover:underline text-sm">Quay lại đăng nhập</router-link>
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
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import NotificationToast from '../components/NotificationToast.vue'
import { VerifyForgotPasswordCodeRequest } from '../dto/requests/auth/verifyForgotPasswordCodeRequest'
import { verifyForgotPasswordCode } from '../services/authenticationService'
import { ForgotPasswordRequest } from '../dto/requests/auth/forgotPasswordRequest'
import { forgotPassword } from '../services/authenticationService'

const router = useRouter()
const route = useRoute()

// Get email from URL parameter
const email = ref(route.query.email || '')

// Code input
const code = ref(['', '', '', '', '', ''])
const codeInputs = ref([])

// States
const loading = ref(false)
const resendLoading = ref(false)
const error = ref('')
const success = ref(false)

// Timer
const countdown = ref(60)
let countdownInterval = null

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Computed
const isCodeComplete = computed(() => {
  return code.value.every(digit => digit !== '')
})

// Methods
const handleCodeInput = (event, index) => {
  const value = event.target.value
  
  // Only allow digits
  if (!/^\d*$/.test(value)) {
    event.target.value = ''
    code.value[index] = ''
    return
  }

  code.value[index] = value

  // Auto-focus next input
  if (value && index < 5) {
    codeInputs.value[index + 1]?.focus()
  }
}

const handleKeydown = (event, index) => {
  // Handle backspace
  if (event.key === 'Backspace' && !code.value[index] && index > 0) {
    codeInputs.value[index - 1]?.focus()
  }
}

const handlePaste = (event) => {
  event.preventDefault()
  const pastedData = event.clipboardData.getData('text')
  const digits = pastedData.replace(/\D/g, '').slice(0, 6)
  
  // Fill the code array
  for (let i = 0; i < 6; i++) {
    code.value[i] = digits[i] || ''
  }
  
  // Focus the next empty input or the last one
  const nextEmptyIndex = code.value.findIndex(digit => digit === '')
  if (nextEmptyIndex !== -1) {
    codeInputs.value[nextEmptyIndex]?.focus()
  } else {
    codeInputs.value[5]?.focus()
  }
}

const startCountdown = () => {
  countdown.value = 60
  countdownInterval = setInterval(() => {
    countdown.value--
    if (countdown.value <= 0) {
      clearInterval(countdownInterval)
    }
  }, 1000)
}

const resendCode = async () => {
  resendLoading.value = true
  error.value = ''
  
  try {
    // Call the forgot password API to resend the code
    const forgotPasswordRequest = new ForgotPasswordRequest(email.value)
    await forgotPassword(forgotPasswordRequest)
    
    showSuccessNotification('Mã đã gửi lại', 'Vui lòng kiểm tra email của bạn.')
    startCountdown()
  } catch (err) {
    console.error('Resend code error:', err)
    showErrorNotification('Gửi lại mã thất bại', 'Vui lòng thử lại.')
  } finally {
    resendLoading.value = false
  }
}

const handleSubmit = async () => {
  if (!isCodeComplete.value) {
    error.value = 'Vui lòng nhập đầy đủ 6 chữ số'
    return
  }

  loading.value = true
  error.value = ''
  
  try {
    const codeString = code.value.join('')
    
    // Simulate API call to verify code
    const response = await verifyForgotPasswordCode(new VerifyForgotPasswordCodeRequest(email.value, codeString))
    // Mock verification - you would replace this with actual API call
    if (response.data.code === 0) {
      success.value = true
      showSuccessNotification('Xác thực thành công!', 'Đang chuyển hướng đến trang đặt lại mật khẩu...')
      
      // Redirect to set password page after 2 seconds
      setTimeout(() => {
        router.push(`/set-password?email=${encodeURIComponent(email.value)}`)
      }, 2000)
    } else {
      error.value = 'Mã xác thực không đúng. Vui lòng thử lại.'
      showErrorNotification('Xác thực thất bại', 'Mã xác thực không đúng.')
    }
  } catch (err) {
    error.value = 'Đã xảy ra lỗi. Vui lòng thử lại.'
    showErrorNotification('Xác thực thất bại', 'Đã xảy ra lỗi. Vui lòng thử lại.')
  } finally {
    loading.value = false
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

// Lifecycle
onMounted(() => {
  // Focus first input
  codeInputs.value[0]?.focus()
  
  // Start countdown
  startCountdown()
  
  // Show welcome notification
  showSuccessNotification(
    'Mã đã được gửi', 
    `Mã xác thực đã được gửi đến ${email.value}`
  )
})

onUnmounted(() => {
  if (countdownInterval) {
    clearInterval(countdownInterval)
  }
})
</script>

<style scoped>
@keyframes fade-in {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.animate-fade-in {
  animation: fade-in 0.6s ease-out;
}

@keyframes slide-up {
  from { opacity: 0; transform: translateY(40px); }
  to { opacity: 1; transform: translateY(0); }
}

.animate-slide-up {
  animation: slide-up 0.6s cubic-bezier(0.4,0,0.2,1);
}
</style>
