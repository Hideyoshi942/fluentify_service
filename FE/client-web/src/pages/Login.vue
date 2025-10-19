<template>
  <div class="min-h-screen flex">
    <!-- Left Side - Hero Image -->
    <div
      class="hidden lg:flex lg:w-1/2 bg-gradient-to-br from-blue-600 to-blue-800 relative overflow-hidden rounded-r-3xl">
      <div class="absolute inset-0 bg-black bg-opacity-30"></div>

      <!-- Background Image - Classroom scene -->
      <div class="absolute inset-0 bg-cover bg-center"
        style="background-image: url('https://images.unsplash.com/photo-1497486751825-1233686d5d80?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1469&q=80')">
      </div>

      <!-- Content Overlay -->
      <div class="relative z-10 flex flex-col justify-end p-12 text-white">
        <h1 class="text-5xl font-bold mb-4 leading-tight">
          Học ngoại ngữ thông minh cùng AI
        </h1>
        <p class="text-xl text-blue-100 leading-relaxed">
          Nâng cao kỹ năng nghe, nói, đọc, viết với trợ lý AI tương tác thời gian thực.
        </p>
      </div>

      <!-- Decorative rounded corner -->
      <div class="absolute top-8 right-8 w-20 h-20 bg-white bg-opacity-10 rounded-full"></div>
      <div class="absolute top-32 right-20 w-12 h-12 bg-white bg-opacity-5 rounded-full"></div>
    </div>

    <!-- Right Side - Login Form -->
    <div class="flex-1 flex items-center justify-center p-8 lg:p-16 bg-white">
      <div class="w-full max-w-md">
        <!-- Header -->
        <div class="text-center mb-10 animate-fade-in">
          <h2 class="text-2xl font-bold text-gray-800 mb-2">Chào mừng đến với Fluently!</h2>
        </div>

        <!-- Tab Buttons -->
        <div class="flex bg-gray-100 rounded-full p-1 mb-8 animate-slide-up" style="animation-delay: 0.1s">
          <button @click="activeTab = 'login'" :class="[
            'tab-button flex-1 py-3 px-6 rounded-full font-medium transition-all duration-300 text-sm',
            activeTab === 'login'
              ? 'bg-teal-500 text-white shadow-md'
              : 'text-gray-600 hover:text-gray-800'
          ]">
            Đăng nhập
          </button>
          <router-link to="/register" @click="activeTab = 'register'" :class="[
            'tab-button flex-1 py-3 px-6 rounded-full font-medium transition-all duration-300 text-sm text-center',
            activeTab === 'register'
              ? 'bg-teal-500 text-white shadow-md'
              : 'text-gray-600 hover:text-gray-800'
          ]">
            Đăng ký
          </router-link>
        </div>

        <!-- Description -->
        <p class="text-gray-600 text-center mb-8 leading-relaxed animate-slide-up" style="animation-delay: 0.2s">
          Nâng cao kỹ năng ngoại ngữ với trợ lý AI tương tác thời gian thực - học mọi lúc, mọi nơi và hiệu quả hơn.
        </p>

        <!-- Login Form -->
        <form @submit.prevent="handleLogin" class="space-y-6">
          <!-- Email Field -->
          <div class="animate-slide-up" style="animation-delay: 0.3s">
            <label for="email" class="block text-sm font-medium text-gray-700 mb-2">
              Email
            </label>
            <input id="email" v-model="form.email" type="email" required
              class="w-full px-4 py-4 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
              placeholder="Nhập email" :class="{ 'border-red-300 focus:ring-red-500': errors.email }">
            <p v-if="errors.email" class="mt-2 text-sm text-red-600">{{ errors.email }}</p>
          </div>

          <!-- Password Field -->
          <div class="animate-slide-up" style="animation-delay: 0.4s">
            <label for="password" class="block text-sm font-medium text-gray-700 mb-2">
              Mật khẩu
            </label>
            <div class="relative">
              <input id="password" v-model="form.password" :type="showPassword ? 'text' : 'password'" required
                class="w-full px-4 py-4 pr-12 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
                placeholder="Nhập mật khẩu" :class="{ 'border-red-300 focus:ring-red-500': errors.password }">
              <button type="button" @click="showPassword = !showPassword"
                class="absolute right-4 top-1/2 transform -translate-y-1/2 text-gray-500 hover:text-gray-700 transition-colors">
                <svg v-if="showPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                  <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                  <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                </svg>
                <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                  <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                </svg>
              </button>
            </div>
            <p v-if="errors.password" class="mt-2 text-sm text-red-600">{{ errors.password }}</p>
          </div>

          <!-- Remember Me & Forgot Password -->
          <div class="flex items-center justify-between animate-slide-up" style="animation-delay: 0.5s">
            <div class="flex items-center">
              <input id="remember" v-model="form.remember" type="checkbox"
                class="w-4 h-4 text-teal-500 bg-gray-50 border-gray-300 rounded focus:ring-teal-500 focus:ring-2">
              <label for="remember" class="ml-2 text-sm text-gray-600">
                Nhớ tôi
              </label>
            </div>
            <a href="/forgot-password" class="text-sm text-gray-600 hover:text-teal-600 transition-colors">
              Quên mật khẩu?
            </a>
          </div>

          <!-- Login Button -->
          <button type="submit" :disabled="isLoading"
            class="w-full bg-teal-500 hover:bg-teal-600 disabled:bg-teal-400 text-white font-medium py-4 px-8 rounded-full transition-all duration-200 transform hover:scale-105 active:scale-95 shadow-lg hover:shadow-xl animate-slide-up"
            style="animation-delay: 0.6s">
            <span v-if="isLoading" class="inline-flex items-center">
              <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none"
                viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor"
                  d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
                </path>
              </svg>
              Đang đăng nhập...
            </span>
            <span v-else>Đăng nhập</span>
          </button>

          <!-- Divider -->
          <div class="relative animate-slide-up" style="animation-delay: 0.65s">
            <div class="absolute inset-0 flex items-center">
              <div class="w-full border-t border-gray-300"></div>
            </div>
            <div class="relative flex justify-center text-sm">
              <span class="px-2 bg-white text-gray-500">hoặc</span>
            </div>
          </div>

          <!-- Login With Google -->
          <button type="button" @click="handleLoginWithGoogle" :disabled="isLoading || isGoogleLoading"
            class="w-full bg-white hover:bg-gray-50 disabled:bg-gray-100 text-gray-700 font-medium py-4 px-8 rounded-full transition-all duration-200 transform hover:scale-105 active:scale-95 shadow-lg hover:shadow-xl border border-gray-200 animate-slide-up"
            style="animation-delay: 0.7s">
            <div class="flex items-center justify-center">
              <svg v-if="isGoogleLoading" class="animate-spin -ml-1 mr-3 h-5 w-5 text-gray-400"
                xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor"
                  d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
                </path>
              </svg>
              <svg v-else class="w-5 h-5 mr-3" viewBox="0 0 24 24">
                <path fill="#4285F4"
                  d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" />
                <path fill="#34A853"
                  d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" />
                <path fill="#FBBC05"
                  d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l2.85-2.22.81-.62z" />
                <path fill="#EA4335"
                  d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z" />
              </svg>
              <span>{{ isGoogleLoading ? 'Đang chuyển hướng...' : 'Đăng nhập với Google' }}</span>
            </div>
          </button>
        </form>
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
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { OAUTH_CONFIG } from "../configurations/configuration";
import NotificationToast from '../components/NotificationToast.vue'
import { AuthenticationRequest } from '../dto/requests/auth/authenticationRequest'
import { logIn } from '../services/authenticationService'
import { setRole } from '../stores/localStorage'
import { useUserStore } from '../stores/userStore'

const router = useRouter()
const route = useRoute()
const userStore = useUserStore()

// Reactive data
const activeTab = ref('login')

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})
const showPassword = ref(false)
const isLoading = ref(false)
const isGoogleLoading = ref(false)

const form = reactive(new AuthenticationRequest('', '', false))

const errors = reactive(new AuthenticationRequest('', '', false))

// Methods
const validateForm = () => {
  let isValid = true

  // Reset errors
  errors.email = ''
  errors.password = ''

  // Email validation
  if (!form.email.trim()) {
    errors.email = 'Email là bắt buộc'
    isValid = false
  } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) {
    errors.email = 'Vui lòng nhập địa chỉ email hợp lệ'
    isValid = false
  }

  // Password validation
  if (!form.password) {
    errors.password = 'Mật khẩu là bắt buộc'
    isValid = false
  } else if (form.password.length < 8) {
    errors.password = 'Mật khẩu phải có ít nhất 8 ký tự'
    isValid = false
  }

  return isValid
}

// Login with Google
const handleLoginWithGoogle = async () => {
  isGoogleLoading.value = true

  try {
    const callbackUrl = OAUTH_CONFIG.redirectUri;
    const authUrl = OAUTH_CONFIG.authUri;
    const googleClientId = OAUTH_CONFIG.clientId;

    const targetUrl = `${authUrl}?redirect_uri=${encodeURIComponent(
      callbackUrl
    )}&response_type=code&client_id=${googleClientId}&scope=openid%20email%20profile`;

    window.location.href = targetUrl;
  } catch (error) {
    console.error('Google login error:', error)
    showErrorNotification('Đăng nhập Google thất bại', 'Vui lòng thử lại.')
  } finally {
    isGoogleLoading.value = false
  }
}

const handleLogin = async () => {
  if (!validateForm()) return

  isLoading.value = true

  try {
    const authenticationRequest = new AuthenticationRequest(form.email, form.password, form.remember)
    const response = await logIn(authenticationRequest)
    console.log(response)
    if (response.data.code === 0) {
      // Save user role to localStorage
      const userRole = response.data?.result?.role || 'USER'
      setRole(userRole)
      
      // Load user profile after successful login
      await userStore.fetchUserProfile()
      showSuccessNotification('Đăng nhập thành công!', 'Chào mừng bạn trở lại.')
      
      // Check for redirect parameter
      const redirectPath = route.query.redirect
      
      // Role-based navigation with redirect support
      if (userRole === 'ADMIN') {
        router.push(redirectPath && redirectPath.startsWith('/admin') ? redirectPath : '/admin')
      } else {
        // For USER role, check if placement test is needed
        // If firstPlacementDone is false, userStore will handle redirect to placement test
        // Otherwise, redirect to home
        if (userStore.user?.firstPlacementDone !== false) {
          router.push(redirectPath && !redirectPath.startsWith('/admin') ? redirectPath : '/home')
        }
        // If firstPlacementDone is false, userStore already handled the redirect
      }
    } else {
      showErrorNotification('Đăng nhập thất bại', 'Vui lòng thử lại.')
    }

  } catch (error) {
    console.error('Login error:', error)
    showErrorNotification('Đăng nhập thất bại', 'Vui lòng thử lại.')
  } finally {
    isLoading.value = false
  }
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

const closeNotification = () => {
  showNotification.value = false
}
</script>

<style scoped>
.animate-fade-in {
  animation: fadeIn 0.6s ease-out;
}

.animate-slide-up {
  animation: slideUp 0.6s ease-out;
  animation-fill-mode: both;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }

  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }

  to {
    opacity: 1;
    transform: translateY(0);
  }
}
</style>