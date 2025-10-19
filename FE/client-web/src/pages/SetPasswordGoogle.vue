<template>
  <div class="min-h-screen flex">
    <!-- Left Side - Hero Image -->
    <div class="hidden lg:flex lg:w-1/2 bg-gradient-to-br from-blue-600 to-blue-800 relative overflow-hidden rounded-r-3xl">
      <div class="absolute inset-0 bg-black bg-opacity-30"></div>
      <div class="absolute inset-0 bg-cover bg-center"
        style="background-image: url('https://images.unsplash.com/photo-1497486751825-1233686d5d80?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1469&q=80')">
      </div>
      <div class="relative z-10 flex flex-col justify-end p-12 text-white">
        <h1 class="text-5xl font-bold mb-4 leading-tight">
          Đặt mật khẩu cho tài khoản Google
        </h1>
        <p class="text-xl text-blue-100 leading-relaxed">
          Hoàn tất thiết lập để đăng nhập bằng email và mật khẩu khi cần.
        </p>
      </div>
      <div class="absolute top-8 right-8 w-20 h-20 bg-white bg-opacity-10 rounded-full"></div>
      <div class="absolute top-32 right-20 w-12 h-12 bg-white bg-opacity-5 rounded-full"></div>
    </div>

    <!-- Right Side - Set Password Form -->
    <div class="flex-1 flex items-center justify-center p-8 lg:p-16 bg-white">
      <div class="w-full max-w-md">
        <div class="text-center mb-10 animate-fade-in">
          <h2 class="text-2xl font-bold text-gray-800 mb-2">Thiết lập mật khẩu</h2>
        </div>
        <form @submit.prevent="handleSubmit" class="space-y-6">
          <div class="animate-slide-up" style="animation-delay: 0.2s">
            <label for="password" class="block text-sm font-medium text-gray-700 mb-2">Mật khẩu mới</label>
            <div class="relative">
              <input
                id="password"
                v-model="password"
                :type="showPassword ? 'text' : 'password'"
                required
                minlength="8"
                class="w-full px-4 py-4 pr-12 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
                placeholder="Nhập mật khẩu mới"
                :class="{ 'border-red-300 focus:ring-red-500': errorPassword }"
              >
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
            <p v-if="errorPassword" class="mt-2 text-sm text-red-600">{{ errorPassword }}</p>
          </div>
          <div class="animate-slide-up" style="animation-delay: 0.3s">
            <label for="confirmPassword" class="block text-sm font-medium text-gray-700 mb-2">Xác nhận mật khẩu</label>
            <div class="relative">
              <input
                id="confirmPassword"
                v-model="confirmPassword"
                :type="showPassword ? 'text' : 'password'"
                required
                minlength="8"
                class="w-full px-4 py-4 pr-12 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
                placeholder="Nhập lại mật khẩu"
                :class="{ 'border-red-300 focus:ring-red-500': errorConfirm }"
              >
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
            <p v-if="errorConfirm" class="mt-2 text-sm text-red-600">{{ errorConfirm }}</p>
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
              Đang thiết lập...
            </span>
            <span v-else>Thiết lập mật khẩu</span>
          </button>
        </form>
        <div class="mt-6 text-center">
          <router-link to="/home" class="text-teal-600 hover:underline text-sm">Bỏ qua, về trang chủ</router-link>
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

<script>
import { ref, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import NotificationToast from '../components/NotificationToast.vue'
import { createPasswordUserGoogle } from '../services/userService'
import { useUserStore } from '../stores/userStore'

export default {
  name: 'SetPasswordGoogle',
  components: { NotificationToast },
  setup() {
    const router = useRouter()
    const route = useRoute()
    const userStore = useUserStore()
    const password = ref('')
    const confirmPassword = ref('')
    const showPassword = ref(false)
    const errorPassword = ref('')
    const errorConfirm = ref('')
    const loading = ref(false)

    // Notification system
    const showNotification = ref(false)
    const notificationData = ref({ type: 'success', title: '', message: '' })

    const handleSubmit = async () => {
      errorPassword.value = ''
      errorConfirm.value = ''
      if (password.value.length < 8) {
        errorPassword.value = 'Mật khẩu phải có ít nhất 8 ký tự.'
        showErrorNotification('Lỗi xác thực', 'Mật khẩu phải có ít nhất 8 ký tự.')
        return
      }
      if (password.value !== confirmPassword.value) {
        errorConfirm.value = 'Mật khẩu xác nhận không khớp.'
        showErrorNotification('Lỗi xác thực', 'Mật khẩu xác nhận không khớp.')
        return
      }

      loading.value = true
      try {
        await createPasswordUserGoogle(password.value)
        // Load user profile after setting password
        await userStore.fetchUserProfile()
        const needsPlacement = userStore.user?.firstPlacementDone === false
        showSuccessNotification('Thiết lập thành công!', needsPlacement ? 'Mật khẩu đã được tạo. Đang chuyển hướng đến bài kiểm tra đầu vào...' : 'Mật khẩu đã được tạo. Đang chuyển hướng đến Trang chủ...')
        setTimeout(() => {
          if (needsPlacement) {
            router.push('/placement/language-selection')
          } else {
            router.push('/home')
          }
        }, 1200)
      } catch (e) {
        console.error('Set password error:', e)
        errorPassword.value = 'Có lỗi xảy ra. Vui lòng thử lại.'
        showErrorNotification('Thiết lập thất bại', 'Có lỗi xảy ra. Vui lòng thử lại.')
      } finally {
        loading.value = false
      }
    }

    const showSuccessNotification = (title, message) => {
      notificationData.value = { type: 'success', title, message }
      showNotification.value = true
    }

    const showErrorNotification = (title, message) => {
      notificationData.value = { type: 'error', title, message }
      showNotification.value = true
    }

    const closeNotification = () => { showNotification.value = false }

    return {
      password,
      confirmPassword,
      showPassword,
      errorPassword,
      errorConfirm,
      loading,
      showNotification,
      notificationData,
      handleSubmit,
      closeNotification
    }
  }
}
</script>

<style scoped>
@keyframes fade-in {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}
.animate-fade-in { animation: fade-in 0.6s ease-out; }

@keyframes slide-up {
  from { opacity: 0; transform: translateY(40px); }
  to { opacity: 1; transform: translateY(0); }
}
.animate-slide-up { animation: slide-up 0.6s cubic-bezier(0.4,0,0.2,1); }
</style>


