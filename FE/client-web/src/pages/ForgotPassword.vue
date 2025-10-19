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
          Học ngoại ngữ thông minh cùng AI
        </h1>
        <p class="text-xl text-blue-100 leading-relaxed">
          Nâng cao kỹ năng nghe, nói, đọc, viết với trợ lý AI tương tác thời gian thực.
        </p>
      </div>
      <div class="absolute top-8 right-8 w-20 h-20 bg-white bg-opacity-10 rounded-full"></div>
      <div class="absolute top-32 right-20 w-12 h-12 bg-white bg-opacity-5 rounded-full"></div>
    </div>

    <!-- Right Side - Forgot Password Form -->
    <div class="flex-1 flex items-center justify-center p-8 lg:p-16 bg-white">
      <div class="w-full max-w-md">
        <div class="text-center mb-10 animate-fade-in">
          <h2 class="text-2xl font-bold text-gray-800 mb-2">Quên mật khẩu</h2>
        </div>
        <p class="text-gray-600 text-center mb-8 leading-relaxed animate-slide-up" style="animation-delay: 0.2s">
          Nhập email của bạn để nhận liên kết đặt lại mật khẩu.
        </p>
        <form @submit.prevent="handleSubmit" class="space-y-6">
          <div class="animate-slide-up" style="animation-delay: 0.3s">
            <label for="email" class="block text-sm font-medium text-gray-700 mb-2">Email</label>
            <input
              id="email"
              v-model="email"
              type="email"
              required
              autocomplete="email"
              class="w-full px-4 py-4 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
              placeholder="Nhập email"
              :class="{ 'border-red-300 focus:ring-red-500': error }"
            >
            <p v-if="error" class="mt-2 text-sm text-red-600">{{ error }}</p>
          </div>
          <button
            type="submit"
            class="w-full bg-teal-500 hover:bg-teal-600 disabled:bg-teal-400 text-white font-medium py-4 px-8 rounded-full transition-all duration-200 transform hover:scale-105 active:scale-95 shadow-lg hover:shadow-xl animate-slide-up"
            style="animation-delay: 0.4s"
            :disabled="loading"
          >
            <span v-if="loading" class="inline-flex items-center">
              <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Đang gửi...
            </span>
            <span v-else>Gửi lại</span>
          </button>
        </form>
        <div v-if="success" class="mt-6 bg-green-50 border border-green-200 text-green-800 rounded-lg p-4 text-center animate-fade-in">
          Nếu tài khoản với email đó tồn tại, mã code xác thực sẽ được gửi.
        </div>
        <div class="mt-6 text-center">
          <router-link to="/login" class="text-teal-600 hover:underline text-sm">Quay lại đăng nhập</router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import AppNavigation from '../components/AppNavigation.vue'
import AppFooter from '../components/AppFooter.vue'
import { ForgotPasswordRequest } from '../dto/requests/auth/forgotPasswordRequest'
import { forgotPassword } from '../services/authenticationService'

export default {
  name: 'ForgotPassword',
  components: {
    AppNavigation,
    AppFooter
  },
  setup() {
    const router = useRouter()
    const email = ref('')
    const error = ref('')
    const loading = ref(false)
    const success = ref(false)

    const handleSubmit = async () => {
      error.value = ''
      success.value = false
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email.value)) {
        error.value = 'Vui lòng nhập đúng định dạng email'
        return
      }
      loading.value = true
      try {
        const forgotPasswordRequest = new ForgotPasswordRequest(email.value)
        await forgotPassword(forgotPasswordRequest)
        success.value = true
        
        // Redirect to verify code page after 2 seconds
        setTimeout(() => {
          router.push(`/verify-code?email=${encodeURIComponent(email.value)}`)
        }, 2000)
      } catch (e) {
        error.value = 'Đã xảy ra lỗi. Vui lòng thử lại.'
      } finally {
        loading.value = false
      }
    }

    return {
      email,
      error,
      loading,
      success,
      handleSubmit
    }
  }
}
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
