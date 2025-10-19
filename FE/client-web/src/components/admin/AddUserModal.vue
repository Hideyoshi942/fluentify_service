<template>
  <div v-if="show" class="fixed inset-0 z-50 flex items-center justify-center p-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" @click="onBackdropClick"></div>
    <div class="relative bg-white rounded-xl shadow-2xl w-full max-w-md mx-auto">
      <!-- Header -->
      <div class="px-6 py-4 border-b border-gray-100 bg-gradient-to-r from-teal-50 to-blue-50">
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-3">
            <div class="w-10 h-10 bg-gradient-to-br from-teal-500 to-blue-500 rounded-lg flex items-center justify-center">
              <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
              </svg>
            </div>
            <div>
              <h3 class="text-xl font-bold text-gray-900">Thêm người dùng mới</h3>
              <p class="text-sm text-gray-600">Tạo tài khoản mới cho người dùng</p>
            </div>
          </div>
          <button 
            @click="$emit('close')"
            class="text-gray-400 hover:text-gray-600 transition-colors duration-200 p-2 rounded-full hover:bg-gray-100"
          >
            <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd"/>
            </svg>
          </button>
        </div>
      </div>

      <!-- Content -->
      <div class="px-6 py-6">
        <form @submit.prevent="handleSubmit" class="space-y-4">
          <!-- Email Field -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Email</label>
            <input
              v-model="form.email"
              type="email"
              required
              @blur="validateEmail"
              @input="clearError('email')"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
              :class="{ 'border-red-300 focus:ring-red-500': errors.email }"
              placeholder="Nhập email"
            />
            <p v-if="errors.email" class="text-red-500 text-xs mt-1">{{ errors.email }}</p>
          </div>

          <!-- Username Field -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tên đăng nhập</label>
            <input
              v-model="form.username"
              type="text"
              required
              @blur="validateUsername"
              @input="clearError('username')"
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
              :class="{ 'border-red-300 focus:ring-red-500': errors.username }"
              placeholder="Nhập tên đăng nhập"
            />
            <p v-if="errors.username" class="text-red-500 text-xs mt-1">{{ errors.username }}</p>
          </div>

          <!-- Password Field -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Mật khẩu</label>
            <div class="relative">
              <input
                v-model="form.password"
                :type="showPassword ? 'text' : 'password'"
                required
                @blur="validatePassword"
                @input="clearError('password')"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                :class="{ 'border-red-300 focus:ring-red-500': errors.password }"
                placeholder="Nhập mật khẩu"
              />
              <button
                type="button"
                @click="showPassword = !showPassword"
                class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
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
            <p v-if="errors.password" class="text-red-500 text-xs mt-1">{{ errors.password }}</p>
          </div>

          <!-- Country Field -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Quốc gia</label>
            <div class="relative">
              <select
                v-model="form.country"
                required
                @change="clearError('country')"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10"
                :class="{ 'border-red-300 focus:ring-red-500': errors.country }"
                :disabled="isLoadingCountries"
              >
                <option value="">Chọn quốc gia</option>
                <option v-if="isLoadingCountries" value="" disabled>Đang tải danh sách quốc gia...</option>
                <option v-for="country in countries" :key="country.code" :value="country.name">
                  {{ country.name }}
                </option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg v-if="isLoadingCountries" class="h-5 w-5 text-gray-400 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                </svg>
                <svg v-else class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <p v-if="errors.country" class="text-red-500 text-xs mt-1">{{ errors.country }}</p>
          </div>
        </form>
      </div>

      <!-- Footer -->
      <div class="px-6 py-4 border-t border-gray-100 bg-gray-50 flex justify-end space-x-3">
        <button 
          @click="$emit('close')"
          class="px-4 py-2 rounded-lg bg-white text-gray-700 hover:bg-gray-50 border border-gray-300 transition-all duration-200 font-medium"
        >
          Hủy
        </button>
        <button 
          @click="handleSubmit"
          :disabled="isLoading || !isFormValid"
          class="px-4 py-2 rounded-lg bg-gradient-to-r from-teal-600 to-blue-600 text-white hover:from-teal-700 hover:to-blue-700 transition-all duration-200 font-medium shadow-lg hover:shadow-xl flex items-center space-x-2 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <svg v-if="isLoading" class="h-4 w-4 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
          </svg>
          <svg v-else class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
          </svg>
          <span>{{ isLoading ? 'Đang tạo...' : 'Tạo người dùng' }}</span>
        </button>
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
</template>

<script setup>
import { ref, reactive, computed, onMounted, watch } from 'vue'
import { register } from '../../services/authenticationService'
import { UserCreationRequest } from '../../dto/requests/auth/userCreationRequest'
import NotificationToast from '../NotificationToast.vue'

const props = defineProps({
  show: { type: Boolean, default: false }
})

const emit = defineEmits(['close', 'user-created'])

// State
const isLoading = ref(false)
const showPassword = ref(false)
const countries = ref([])
const isLoadingCountries = ref(false)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Form data
const form = reactive({
  email: '',
  username: '',
  password: '',
  country: ''
})

// Form errors
const errors = reactive({
  email: '',
  username: '',
  password: '',
  country: ''
})

// Computed
const isFormValid = computed(() => {
  return form.email && form.username && form.password && form.country
})

// Methods
const onBackdropClick = () => {
  emit('close')
}

const resetForm = () => {
  form.email = ''
  form.username = ''
  form.password = ''
  form.country = ''
  errors.email = ''
  errors.username = ''
  errors.password = ''
  errors.country = ''
  showPassword.value = false
}

// Notification functions
const showErrorNotification = (title, message) => {
  notificationData.value = {
    type: 'error',
    title,
    message
  }
  showNotification.value = true
}

const showSuccessNotification = (title, message) => {
  notificationData.value = {
    type: 'success',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Individual validation functions
const validateEmail = () => {
  if (!form.email.trim()) {
    errors.email = 'Email là bắt buộc'
    return false
  } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) {
    errors.email = 'Vui lòng nhập địa chỉ email hợp lệ'
    return false
  }
  errors.email = ''
  return true
}

const validateUsername = () => {
  if (!form.username.trim()) {
    errors.username = 'Tên đăng nhập là bắt buộc'
    return false
  } else if (form.username.length < 3) {
    errors.username = 'Tên đăng nhập phải có ít nhất 3 ký tự'
    return false
  }
  errors.username = ''
  return true
}

const validatePassword = () => {
  if (!form.password) {
    errors.password = 'Mật khẩu là bắt buộc'
    return false
  } else if (form.password.length < 8) {
    errors.password = 'Mật khẩu phải có ít nhất 8 ký tự'
    return false
  }
  errors.password = ''
  return true
}

const validateCountry = () => {
  if (!form.country) {
    errors.country = 'Vui lòng chọn quốc gia'
    return false
  }
  errors.country = ''
  return true
}

// Clear specific error
const clearError = (field) => {
  if (errors[field]) {
    errors[field] = ''
  }
}

const validateForm = () => {
  const emailValid = validateEmail()
  const usernameValid = validateUsername()
  const passwordValid = validatePassword()
  const countryValid = validateCountry()
  
  return emailValid && usernameValid && passwordValid && countryValid
}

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

const handleSubmit = async () => {
  if (!validateForm()) {
    return
  }
  
  isLoading.value = true
  
  try {
    const userCreationRequest = new UserCreationRequest(
      form.username,
      form.email,
      form.password,
      form.country
    )
    
    const response = await register(userCreationRequest)
    
    if (response.status === 200) {
      // Success
      showSuccessNotification('Tạo thành công', 'Người dùng đã được tạo thành công!')
      emit('user-created', {
        email: form.email,
        username: form.username,
        country: form.country
      })
      resetForm()
      emit('close')
    } else {
      showErrorNotification('Tạo thất bại', response.data?.message || 'Có lỗi xảy ra')
    }
  } catch (error) {
    console.error('Create user error:', error)
    const errorMessage = error?.response?.data?.message || 'Có lỗi xảy ra. Vui lòng thử lại.'
    showErrorNotification('Tạo thất bại', errorMessage)
  } finally {
    isLoading.value = false
  }
}

// Lifecycle
onMounted(() => {
  fetchCountries()
})

// Reset form when modal opens/closes
watch(() => props.show, (newVal) => {
  if (newVal) {
    resetForm()
  }
})
</script>
