<template>
  <div v-if="show" class="fixed inset-0 z-50 overflow-y-auto">
    <div class="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
      <!-- Background overlay -->
      <div class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity" @click="onClose"></div>

      <!-- Modal panel -->
      <div class="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-2xl sm:w-full">
        <div class="bg-white px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
          <div class="sm:flex sm:items-start">
            <div class="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-purple-100 sm:mx-0 sm:h-10 sm:w-10">
              <svg class="h-6 w-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
              </svg>
            </div>
            <div class="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left w-full">
              <h3 class="text-lg leading-6 font-medium text-gray-900">
                Tạo bài tập mới
              </h3>
              <div class="mt-2">
                <p class="text-sm text-gray-500">
                  Nhập thông tin cho bài tập mới
                </p>
              </div>
            </div>
          </div>
          
          <!-- Form -->
          <div class="mt-6 space-y-4">
            <div>
              <label for="exercise-title" class="block text-sm font-medium text-gray-700 mb-1">
                Tiêu đề bài tập <span class="text-red-500">*</span>
              </label>
              <input
                id="exercise-title"
                v-model="form.title"
                type="text"
                placeholder="Nhập tiêu đề bài tập"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                :class="{ 'border-red-500': errors.title }"
              />
              <p v-if="errors.title" class="mt-1 text-sm text-red-600">{{ errors.title }}</p>
            </div>

            <div>
              <label for="exercise-description" class="block text-sm font-medium text-gray-700 mb-1">
                Mô tả bài tập
              </label>
              <textarea
                id="exercise-description"
                v-model="form.description"
                rows="3"
                placeholder="Nhập mô tả bài tập (tùy chọn)"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
              ></textarea>
              <p class="mt-1 text-xs text-gray-500">Mô tả bài tập có thể để trống và cập nhật sau</p>
            </div>

            <div>
              <label for="exercise-type" class="block text-sm font-medium text-gray-700 mb-1">
                Loại bài tập <span class="text-red-500">*</span>
              </label>
              <div class="relative">
                <select
                id="exercise-type"
                v-model="form.type"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500 appearance-none pr-10"
                :class="{ 'border-red-500': errors.type }"
              >
                <option value="">-- Chọn loại bài tập --</option>
                <option value="MULTIPLE_CHOICE">Trắc nghiệm</option>
                <option value="TRUE_FALSE">Đúng/Sai</option>
                <option value="FILL_BLANK">Điền vào chỗ trống</option>
                <option value="ESSAY">Tự luận</option>
                <option value="MATCHING">Nối câu</option>
              </select>
                <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700">
                  <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                    <path d="M5.516 7.548l4.484 4.484 4.484-4.484L15.484 9l-6 6-6-6z"/>
                  </svg>
                </div>
              </div>
              <p v-if="errors.type" class="mt-1 text-sm text-red-600">{{ errors.type }}</p>
              <p class="mt-1 text-xs text-gray-500">Chọn loại bài tập phù hợp với nội dung</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label for="exercise-order" class="block text-sm font-medium text-gray-700 mb-1">
                  Thứ tự <span class="text-red-500">*</span>
                </label>
                <input
                  id="exercise-order"
                  v-model="form.orderIndex"
                  type="number"
                  min="1"
                  placeholder="Nhập thứ tự"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                  :class="{ 'border-red-500': errors.orderIndex }"
                />
                <p v-if="errors.orderIndex" class="mt-1 text-sm text-red-600">{{ errors.orderIndex }}</p>
              </div>

              <div>
                <label for="exercise-max-score" class="block text-sm font-medium text-gray-700 mb-1">
                  Điểm tối đa <span class="text-red-500">*</span>
                </label>
                <input
                  id="exercise-max-score"
                  v-model.number="form.maxScore"
                  type="number"
                  min="1"
                  placeholder="Nhập điểm tối đa"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                  :class="{ 'border-red-500': errors.maxScore }"
                />
                <p v-if="errors.maxScore" class="mt-1 text-sm text-red-600">{{ errors.maxScore }}</p>
              </div>
            </div>

            <div>
              <label for="exercise-time-limit" class="block text-sm font-medium text-gray-700 mb-1">
                Thời gian giới hạn (giây)
              </label>
              <input
                id="exercise-time-limit"
                v-model.number="form.timeLimitSec"
                type="number"
                min="0"
                placeholder="Nhập thời gian giới hạn (để trống nếu không giới hạn)"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
              />
              <p class="mt-1 text-xs text-gray-500">Thời gian tính bằng giây. Để trống nếu không giới hạn thời gian.</p>
            </div>
          </div>
        </div>
        
        <div class="bg-gray-50 px-4 py-3 sm:px-6 sm:flex sm:flex-row-reverse">
          <button
            type="button"
            @click="onSubmit"
            :disabled="isSubmitting"
            class="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-purple-600 text-base font-medium text-white hover:bg-purple-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-purple-500 disabled:opacity-50 disabled:cursor-not-allowed sm:ml-3 sm:w-auto sm:text-sm"
          >
            <svg v-if="isSubmitting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isSubmitting ? 'Đang tạo...' : 'Tạo bài tập' }}
          </button>
          <button
            type="button"
            @click="onClose"
            :disabled="isSubmitting"
            class="mt-3 w-full inline-flex justify-center rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-base font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 disabled:opacity-50 disabled:cursor-not-allowed sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm"
          >
            Hủy
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, watch } from 'vue'

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  },
  lessonId: {
    type: String,
    required: true
  }
})

const emit = defineEmits(['close', 'created'])

const form = reactive({
  title: '',
  description: '',
  type: '',
  orderIndex: 1,
  maxScore: 10,
  timeLimitSec: null
})

const errors = reactive({
  title: '',
  type: '',
  orderIndex: '',
  maxScore: ''
})

const isSubmitting = ref(false)

// Reset form when modal opens
watch(() => props.show, (newVal) => {
  if (newVal) {
    resetForm()
  }
})

const resetForm = () => {
  form.title = ''
  form.description = ''
  form.type = ''
  form.orderIndex = 1
  form.maxScore = 10
  form.timeLimitSec = null
  errors.title = ''
  errors.type = ''
  errors.orderIndex = ''
  errors.maxScore = ''
}

const validateForm = () => {
  let isValid = true
  
  // Reset errors
  errors.title = ''
  errors.type = ''
  errors.orderIndex = ''
  errors.maxScore = ''
  
  // Validate title
  if (!form.title.trim()) {
    errors.title = 'Tiêu đề không được để trống'
    isValid = false
  } else if (form.title.trim().length < 3) {
    errors.title = 'Tiêu đề phải có ít nhất 3 ký tự'
    isValid = false
  }
  
  // Validate type
  if (!form.type) {
    errors.type = 'Vui lòng chọn loại bài tập'
    isValid = false
  }
  
  // Validate orderIndex
  if (!form.orderIndex || form.orderIndex < 1) {
    errors.orderIndex = 'Thứ tự phải là số nguyên dương'
    isValid = false
  }
  
  // Validate maxScore
  if (!form.maxScore || form.maxScore < 1) {
    errors.maxScore = 'Điểm tối đa phải là số nguyên dương'
    isValid = false
  }
  
  return isValid
}

const onSubmit = async () => {
  if (!validateForm()) {
    return
  }
  
  try {
    isSubmitting.value = true
    
    // Emit the form data to parent component
    emit('created', {
      title: form.title.trim(),
      description: form.description.trim(),
      type: form.type,
      orderIndex: String(form.orderIndex),
      maxScore: form.maxScore,
      timeLimitSec: form.timeLimitSec,
      lessonId: props.lessonId
    })
    
    // Close modal after successful creation
    onClose()
  } catch (error) {
    console.error('Error creating exercise:', error)
  } finally {
    isSubmitting.value = false
  }
}

const onClose = () => {
  if (!isSubmitting.value) {
    emit('close')
  }
}
</script>
