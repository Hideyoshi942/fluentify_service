<template>
  <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
    <div class="max-w-md w-full mx-auto p-8">
      <!-- Success Card -->
      <div class="bg-white rounded-2xl shadow-xl p-8 text-center animate-fade-in">
        <!-- Success Icon -->
        <div class="w-20 h-20 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-6">
          <svg class="w-10 h-10 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
          </svg>
        </div>

        <!-- Title -->
        <h1 class="text-2xl font-bold text-gray-800 mb-4">
          Xác thực Email Thành công!
        </h1>

        <!-- Message -->
        <p class="text-gray-600 mb-8 leading-relaxed">
          Bạn đã xác thực email thành công, hãy đăng nhập để tiếp tục.
        </p>

        <!-- Redirect Info -->
        <div class="bg-blue-50 rounded-lg p-4 mb-6">
          <div class="flex items-center justify-center gap-2 text-blue-600">
            <svg class="w-5 h-5 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <span class="text-sm font-medium">Tự động chuyển hướng đến trang đăng nhập trong {{ countdown }} giây...</span>
          </div>
        </div>

        <!-- Login Button -->
        <button
          @click="goToLogin"
          class="w-full bg-blue-600 hover:bg-blue-700 text-white font-medium py-3 px-6 rounded-lg transition-colors duration-200 transform hover:scale-105"
        >
          Đăng nhập ngay
        </button>
      </div>


    </div>


  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()

// Countdown timer
const countdown = ref(5)
let countdownInterval = null

// Methods
const goToLogin = () => {
  // Clear the countdown interval to stop the timer
  if (countdownInterval) {
    clearInterval(countdownInterval)
  }
  // Redirect to login page
  router.push('/login')
}

const startCountdown = () => {
  countdownInterval = setInterval(() => {
    countdown.value--
    if (countdown.value <= 0) {
      clearInterval(countdownInterval)
      router.push('/login')
    }
  }, 1000)
}

// Lifecycle
onMounted(() => {
  // Start countdown immediately
  startCountdown()
})

onUnmounted(() => {
  if (countdownInterval) {
    clearInterval(countdownInterval)
  }
})
</script>

<style scoped>
.animate-fade-in {
  animation: fadeIn 0.8s ease-out;
}

@keyframes fadeIn {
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
