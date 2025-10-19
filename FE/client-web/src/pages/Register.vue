<template>
  <div class="min-h-screen flex">
    <!-- Left Side - Hero Image -->
    <div class="hidden lg:flex lg:w-1/2 bg-gradient-to-br from-teal-600 to-blue-600 relative overflow-hidden rounded-r-3xl">
      <div class="absolute inset-0 bg-black bg-opacity-30"></div>
      
      <!-- Background Image - Library/Study scene -->
      <div class="absolute inset-0 bg-cover bg-center" 
           style="background-image: url('https://images.unsplash.com/photo-1522202176988-66273c2fd55f?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1471&q=80')">
      </div>
      
      <!-- Content Overlay -->
      <div class="relative z-10 flex flex-col justify-end p-12 text-white">
        <h1 class="text-5xl font-bold mb-4 leading-tight">
          Đăng ký & bắt đầu hành trình học ngoại ngữ thông minh
        </h1>
        <p class="text-xl text-teal-100 leading-relaxed">
          Tạo tài khoản miễn phí để trải nghiệm AI Tutor - trợ lý học tập cá nhân hóa, giúp bạn luyện nghe, nói, đọc, viết hiệu quả mọi lúc, mọi nơi.
        </p>
      </div>
      
      <!-- Decorative rounded corner -->
      <div class="absolute top-8 right-8 w-20 h-20 bg-white bg-opacity-10 rounded-full"></div>
      <div class="absolute top-32 right-20 w-12 h-12 bg-white bg-opacity-5 rounded-full"></div>
    </div>

    <!-- Right Side - Register Form -->
    <div class="flex-1 flex items-center justify-center p-8 lg:p-16 bg-white">
      <div class="w-full max-w-md">
        <!-- Header -->
        <div class="text-center mb-10 animate-fade-in">
          <h2 class="text-2xl font-bold text-gray-800 mb-2">Chào mừng đến với Fluently!</h2>
        </div>

        <!-- Tab Buttons -->
        <div class="flex bg-gray-100 rounded-full p-1 mb-8 animate-slide-up" style="animation-delay: 0.1s">
          <router-link 
            to="/login"
            @click="activeTab = 'login'"
            :class="[
              'tab-button flex-1 py-3 px-6 rounded-full font-medium transition-all duration-300 text-sm text-center',
              activeTab === 'login' 
                ? 'bg-teal-500 text-white shadow-md' 
                : 'text-gray-600 hover:text-gray-800'
            ]"
          >
            Đăng nhập
          </router-link>
          <button 
            @click="activeTab = 'register'"
            :class="[
              'tab-button flex-1 py-3 px-6 rounded-full font-medium transition-all duration-300 text-sm',
              activeTab === 'register' 
                ? 'bg-teal-500 text-white shadow-md' 
                : 'text-gray-600 hover:text-gray-800'
            ]"
          >
            Đăng ký
          </button>
        </div>

        <!-- Description -->
        <p class="text-gray-600 text-center mb-8 leading-relaxed animate-slide-up" style="animation-delay: 0.2s">
          Nâng cao kỹ năng ngoại ngữ với trợ lý AI tương tác thời gian thực - học mọi lúc, mọi nơi và hiệu quả hơn.
        </p>

        <!-- Registration Form -->
        <form @submit.prevent="handleRegister" class="space-y-5">
          <!-- Email Field -->
          <div class="animate-slide-up" style="animation-delay: 0.3s">
            <label for="email" class="block text-sm font-medium text-gray-700 mb-2">
              Email
            </label>
            <input
              id="email"
              v-model="form.email"
              type="email"
              required
              class="w-full px-4 py-4 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
              placeholder="Nhập email"
              :class="{ 'border-red-300 focus:ring-red-500': errors.email }"
            >
            <p v-if="errors.email" class="mt-2 text-sm text-red-600">{{ errors.email }}</p>
          </div>

          <!-- Username Field -->
          <div class="animate-slide-up" style="animation-delay: 0.4s">
            <label for="username" class="block text-sm font-medium text-gray-700 mb-2">
              Tên đăng nhập
            </label>
            <input
              id="username"
              v-model="form.username"
              type="text"
              required
              class="w-full px-4 py-4 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
              placeholder="Nhập tên đăng nhập"
              :class="{ 'border-red-300 focus:ring-red-500': errors.username }"
            >
            <p v-if="errors.username" class="mt-2 text-sm text-red-600">{{ errors.username }}</p>
          </div>

          <!-- Password Field -->
          <div class="animate-slide-up" style="animation-delay: 0.5s">
            <label for="password" class="block text-sm font-medium text-gray-700 mb-2">
              Mật khẩu
            </label>
            <div class="relative">
              <input
                id="password"
                v-model="form.password"
                :type="showPassword ? 'text' : 'password'"
                required
                class="w-full px-4 py-4 pr-12 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700"
                placeholder="Nhập mật khẩu"
                :class="{ 'border-red-300 focus:ring-red-500': errors.password }"
              >
              <button
                type="button"
                @click="showPassword = !showPassword"
                class="absolute right-4 top-1/2 transform -translate-y-1/2 text-gray-500 hover:text-gray-700 transition-colors"
              >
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

          <!-- Country Field -->
          <div class="animate-slide-up" style="animation-delay: 0.6s">
            <label for="country" class="block text-sm font-medium text-gray-700 mb-2">
              Quốc gia
            </label>
            <div class="relative">
              <select
                id="country"
                v-model="form.country"
                required
                :disabled="isLoadingCountries"
                class="w-full px-4 py-4 pr-12 border border-gray-200 rounded-3xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50 placeholder-gray-400 text-gray-700 disabled:bg-gray-100 disabled:cursor-not-allowed appearance-none"
                :class="{ 'border-red-300 focus:ring-red-500': errors.country }"
              >
                <option value="">
                  {{ isLoadingCountries ? 'Đang tải danh sách quốc gia...' : 'Chọn quốc gia' }}
                </option>
                <option v-for="country in countries" :key="country.code" :value="country.name">
                  {{ country.name }}
                </option>
              </select>
              
              <!-- Custom Dropdown Arrow -->
              <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                <svg v-if="isLoadingCountries" class="animate-spin h-5 w-5 text-gray-400" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                <svg v-else class="h-5 w-5 text-gray-400 transition-transform duration-200" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <p v-if="errors.country" class="mt-2 text-sm text-red-600">{{ errors.country }}</p>
          </div>

          <!-- Register Button -->
          <button
            type="submit"
            :disabled="isLoading"
            class="w-full bg-teal-500 hover:bg-teal-600 disabled:bg-teal-400 text-white font-medium py-4 px-8 rounded-full transition-all duration-200 transform hover:scale-105 active:scale-95 shadow-lg hover:shadow-xl animate-slide-up"
            style="animation-delay: 0.6s"
          >
            <span v-if="isLoading" class="inline-flex items-center">
              <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Đang đăng ký...
            </span>
            <span v-else>Đăng ký</span>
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
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { register } from '../services/authenticationService'
import { UserCreationRequest } from '../dto/requests/auth/userCreationRequest'
// Toast utilities are now handled by local notification methods
import NotificationToast from '../components/NotificationToast.vue'

const router = useRouter()

// Reactive data
const activeTab = ref('register')
const showPassword = ref(false)
const isLoading = ref(false)
const countries = ref([])
const isLoadingCountries = ref(false)

const form = reactive(new UserCreationRequest('', '', '', ''))

const errors = reactive(new UserCreationRequest('', '', '', ''))

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Fetch countries from REST Countries API
const fetchCountries = async () => {
  isLoadingCountries.value = true
  try {
    const response = await fetch('https://restcountries.com/v3.1/all?fields=name,cca2')
    if (!response.ok) {
      throw new Error('Failed to fetch countries')
    }
    const data = await response.json()
    
    // Sort countries by name and format them
    countries.value = data
      .sort((a, b) => a.name.common.localeCompare(b.name.common))
      .map(country => ({
        code: country.cca2,
        name: country.name.common,
      }))
  } catch (error) {
    console.error('Error fetching countries:', error)
  } finally {
    isLoadingCountries.value = false
  }
}

// Load countries when component mounts
onMounted(() => {
  fetchCountries()
})

// Methods
const validateForm = () => {
  let isValid = true
  
  // Reset errors
  errors.email = ''
  errors.username = ''
  errors.password = ''
  errors.country = ''
  
  // Email validation
  if (!form.email.trim()) {
    errors.email = 'Email là bắt buộc'
    isValid = false
  } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) {
    errors.email = 'Vui lòng nhập địa chỉ email hợp lệ'
    isValid = false
  }
  
  // Username validation
  if (!form.username.trim()) {
    errors.username = 'Tên đăng nhập là bắt buộc'
    isValid = false
  } else if (form.username.length < 8) {
    errors.username = 'Tên đăng nhập phải có ít nhất 8 ký tự'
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
  
  // Country validation
  if (!form.country) {
    errors.country = 'Vui lòng chọn quốc gia'
    isValid = false
  }
  
  return isValid
}

const handleRegister = async () => {
  if (!validateForm()) return
  
  isLoading.value = true
  
  try {
    const response = await register(form)
    if (response.status === 200) {
      showSuccessNotification('Đăng ký thành công!', 'Vui lòng kiểm tra email để xác thực tài khoản.')
      // Redirect to login page after 3 seconds
      setTimeout(() => {
        router.push('/login')
      }, 3000)
    } else {
      showErrorNotification('Đăng ký thất bại', 'Vui lòng thử lại.')
    }
  } catch (error) {
    console.error('Registration error:', error)
    showErrorNotification('Đăng ký thất bại', 'Vui lòng thử lại.')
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

/* Custom dropdown styles */
select {
  -webkit-appearance: none;
  -moz-appearance: none;
  appearance: none;
}

select::-ms-expand {
  display: none;
}

/* Custom dropdown arrow hover effect */
select:not(:disabled):hover + div svg {
  color: #14b8a6; /* teal-500 */
}

select:focus + div svg {
  color: #14b8a6; /* teal-500 */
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