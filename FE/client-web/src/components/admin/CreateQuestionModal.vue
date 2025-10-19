<template>
  <div v-if="show" class="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50 flex items-center justify-center">
    <div class="relative mx-auto p-6 border w-full max-w-4xl shadow-lg rounded-md bg-white max-h-[90vh] overflow-y-auto">
      <div class="mt-3">
        <!-- Header -->
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-medium text-gray-900">Thêm câu hỏi mới</h3>
          <button @click="closeModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

                  <!-- Form -->
        <div class="space-y-6">
          <!-- Question Info -->
          <div class="bg-gray-50 rounded-lg p-4 space-y-4">
            <h4 class="text-md font-medium text-gray-900">Thông tin câu hỏi</h4>
            
            <!-- Question Text (Required) -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">
                Nội dung câu hỏi <span class="text-red-500">*</span>
              </label>
              <textarea
                v-model="questionForm.questionText"
                rows="3"
                placeholder="Nhập nội dung câu hỏi"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                :class="{ 'border-red-500': errors.questionText }"
              ></textarea>
              <p v-if="errors.questionText" class="mt-1 text-sm text-red-600">{{ errors.questionText }}</p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <!-- Question Type (Required) -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">
                  Loại câu hỏi <span class="text-red-500">*</span>
                </label>
                <div class="relative">
                    <select
                  v-model="questionForm.questionType"
                  @change="onQuestionTypeChange"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500 appearance-none pr-10"
                  :class="{ 'border-red-500': errors.questionType }"
                >
                    <option value="">-- Chọn loại câu hỏi --</option>
                    <option value="MULTIPLE_CHOICE">Trắc nghiệm</option>
                    <option value="TRUE_FALSE">Đúng/Sai</option>
                    <option value="FILL_BLANK">Điền vào chỗ trống</option>
                    <option value="ESSAY">Tự luận</option>
                    </select>
                <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700">
                  <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                    <path d="M5.516 7.548l4.484 4.484 4.484-4.484L15.484 9l-6 6-6-6z"/>
                  </svg>
                </div>
                </div>
                <p v-if="errors.questionType" class="mt-1 text-sm text-red-600">{{ errors.questionType }}</p>
              </div>

              <!-- Order Index (Required) -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">
                  Thứ tự <span class="text-red-500">*</span>
                </label>
                <input
                  v-model="questionForm.orderIndex"
                  type="text"
                  placeholder="Nhập thứ tự câu hỏi"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                  :class="{ 'border-red-500': errors.orderIndex }"
                />
                <p v-if="errors.orderIndex" class="mt-1 text-sm text-red-600">{{ errors.orderIndex }}</p>
              </div>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <!-- Difficulty Level (Required) -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">
                  Mức độ khó <span class="text-red-500">*</span>
                </label>
                <div class="relative">
                    <select
                  v-model="questionForm.difficultyLevel"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500 appearance-none pr-10"
                  :class="{ 'border-red-500': errors.difficultyLevel }"
                >
                  <option value="">-- Chọn mức độ --</option>
                  <option value="EASY">Dễ</option>
                  <option value="MEDIUM">Trung bình</option>
                  <option value="HARD">Khó</option>
                </select>
                <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700">
                  <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                    <path d="M5.516 7.548l4.484 4.484 4.484-4.484L15.484 9l-6 6-6-6z"/>
                  </svg>
                </div>
                </div>
                <p v-if="errors.difficultyLevel" class="mt-1 text-sm text-red-600">{{ errors.difficultyLevel }}</p>
              </div>

              <!-- Score Weight (Required) -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">
                  Trọng số điểm <span class="text-red-500">*</span>
                </label>
                <input
                  v-model.number="questionForm.scoreWeight"
                  type="number"
                  min="1"
                  placeholder="Nhập trọng số điểm"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                  :class="{ 'border-red-500': errors.scoreWeight }"
                />
                <p v-if="errors.scoreWeight" class="mt-1 text-sm text-red-600">{{ errors.scoreWeight }}</p>
              </div>
            </div>

            <!-- Media Upload Section -->
            <div class="border-t pt-4">
              <h5 class="text-sm font-medium text-gray-700 mb-3">Media đính kèm (tùy chọn)</h5>
              
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">
                    File media
                  </label>
                  <input
                    ref="mediaFileInput"
                    @change="handleMediaFile"
                    type="file"
                    accept="image/*,video/*,audio/*"
                    class="w-full px-3 py-1 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
                    :class="{ 'border-red-500': errors.mediaFile }"
                  />
                  <p class="mt-1 text-xs text-gray-500">Hỗ trợ: Hình ảnh, Video, Audio</p>
                  <p v-if="errors.mediaFile" class="mt-1 text-sm text-red-600">{{ errors.mediaFile }}</p>
                </div>

                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">
                    Loại media
                  </label>
                  <div class="relative">
                    <select
                    v-model="questionForm.mediaType"
                    @change="onMediaTypeChange"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-purple-500 focus:border-purple-500 appearance-none pr-10"
                    :class="{ 'border-red-500': errors.mediaType }"
                  >
                    <option value="">-- Chọn loại media --</option>
                    <option value="IMAGE">Hình ảnh</option>
                    <option value="VIDEO">Video</option>
                    <option value="AUDIO">Audio</option>
                  </select>
                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-2 text-gray-700">
                  <svg class="fill-current h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                    <path d="M5.516 7.548l4.484 4.484 4.484-4.484L15.484 9l-6 6-6-6z"/>
                  </svg>
                </div>
                  </div>
                  <p v-if="errors.mediaType" class="mt-1 text-sm text-red-600">{{ errors.mediaType }}</p>
                </div>
              </div>

              <!-- Media Preview -->
              <div v-if="mediaPreview || mediaFileName" class="mt-3 p-3 bg-white border border-gray-200 rounded-lg">
                <div class="flex items-center justify-between mb-2">
                  <span class="text-sm font-medium text-gray-700">File đã chọn:</span>
                  <button @click="removeMediaFile" class="text-red-600 hover:text-red-800 text-sm">
                    Xóa file
                  </button>
                </div>
                <p class="text-sm text-gray-600">{{ mediaFileName }}</p>
                <img v-if="mediaPreview && questionForm.mediaType === 'IMAGE'" 
                     :src="mediaPreview" 
                     class="mt-2 max-w-xs max-h-32 rounded border" 
                     alt="Preview" />
              </div>
            </div>
          </div>

          <!-- Note about answers -->
          <div v-if="shouldShowAnswers" class="bg-blue-50 border border-blue-200 rounded-md p-3">
            <div class="flex">
              <svg class="h-5 w-5 text-blue-400 mt-0.5" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"></path>
              </svg>
              <div class="ml-3">
                <p class="text-sm text-blue-800">
                  <strong>Lưu ý:</strong> Sau khi tạo câu hỏi, bạn có thể thêm đáp án cho câu hỏi này.
                </p>
              </div>
            </div>
          </div>

          <!-- Essay Note -->
          <div v-if="questionForm.questionType === 'ESSAY'" class="bg-green-50 border border-green-200 rounded-md p-3">
            <div class="flex">
              <svg class="h-5 w-5 text-green-400 mt-0.5" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd"></path>
              </svg>
              <div class="ml-3">
                <p class="text-sm text-green-800">
                  <strong>Tự luận:</strong> Không cần thêm đáp án. Học viên sẽ nhập câu trả lời tự do.
                </p>
              </div>
            </div>
          </div>

          <!-- Action Buttons -->
          <div class="flex justify-end space-x-3 pt-4 border-t border-gray-200">
            <button
              @click="closeModal"
              type="button"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50"
              :disabled="isSubmitting"
            >
              Hủy
            </button>
            <button
              @click="handleSubmit"
              :disabled="isSubmitting || !canSubmit"
              type="button"
              class="px-4 py-2 text-sm font-medium text-white bg-purple-600 border border-transparent rounded-md hover:bg-purple-700 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <svg v-if="isSubmitting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white inline" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isSubmitting ? 'Đang tạo...' : 'Tạo câu hỏi' }}
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, computed } from 'vue'
import { createExerciseQuestion } from '../../services/courseService'

const props = defineProps({
  show: Boolean,
  exerciseId: String
})

const emit = defineEmits(['close', 'created'])

// Form state
const questionForm = reactive({
  questionText: '',
  questionType: '',
  orderIndex: '',
  exerciseId: '',
  difficultyLevel: '',
  scoreWeight: 1,
  mediaType: ''
})

const mediaFile = ref(null)
const mediaPreview = ref(null)
const mediaFileName = ref('')
const mediaFileInput = ref(null)
const isSubmitting = ref(false)

// Validation errors
const errors = reactive({
  questionText: '',
  questionType: '',
  orderIndex: '',
  scoreWeight: '',
  difficultyLevel: '',
  mediaFile: '',
  mediaType: ''
})

// Computed properties
const shouldShowAnswers = computed(() => {
  return ['MULTIPLE_CHOICE', 'TRUE_FALSE', 'FILL_BLANK'].includes(questionForm.questionType)
})

const canSubmit = computed(() => {
  // Check all required fields
  const hasValidQuestion = questionForm.questionText.trim() && 
                           questionForm.questionType && 
                           questionForm.orderIndex.trim() && 
                           questionForm.difficultyLevel &&
                           questionForm.scoreWeight > 0
  
  // Check media validation: if mediaType is selected, mediaFile must be selected and vice versa
  const hasValidMedia = (!questionForm.mediaType && !mediaFile.value) || 
                        (questionForm.mediaType && mediaFile.value)
  
  return hasValidQuestion && hasValidMedia
})

// Methods
const onQuestionTypeChange = () => {
  // No need to handle answers since we're not creating them here
}

const onMediaTypeChange = () => {
  // If media type is cleared, also clear the file
  if (!questionForm.mediaType) {
    removeMediaFile()
  }
}

const handleMediaFile = (event) => {
  const file = event.target.files[0]
  if (file) {
    mediaFile.value = file
    mediaFileName.value = file.name
    
    // Auto-detect media type based on file type if not already set
    if (!questionForm.mediaType) {
      if (file.type.startsWith('image/')) {
        questionForm.mediaType = 'IMAGE'
      } else if (file.type.startsWith('video/')) {
        questionForm.mediaType = 'VIDEO'
      } else if (file.type.startsWith('audio/')) {
        questionForm.mediaType = 'AUDIO'
      } else {
        // Reset if unsupported file type
        removeMediaFile()
        alert('Chỉ hỗ trợ file hình ảnh, video hoặc audio')
        return
      }
    }
    
    // Create preview for images
    if (questionForm.mediaType === 'IMAGE') {
      const reader = new FileReader()
      reader.onload = (e) => {
        mediaPreview.value = e.target.result
      }
      reader.readAsDataURL(file)
    } else {
      mediaPreview.value = null
    }
  }
}

const removeMediaFile = () => {
  mediaFile.value = null
  mediaPreview.value = null
  mediaFileName.value = ''
  questionForm.mediaType = ''
  if (mediaFileInput.value) {
    mediaFileInput.value.value = ''
  }
}

// Removed answer-related methods since we're not creating answers here

const validateForm = () => {
  // Reset errors
  errors.questionText = ''
  errors.questionType = ''
  errors.orderIndex = ''
  errors.scoreWeight = ''
  errors.difficultyLevel = ''
  errors.mediaFile = ''
  errors.mediaType = ''
  
  let isValid = true
  
  // Validate question text
  if (!questionForm.questionText.trim()) {
    errors.questionText = 'Nội dung câu hỏi không được để trống'
    isValid = false
  }
  
  // Validate question type
  if (!questionForm.questionType) {
    errors.questionType = 'Vui lòng chọn loại câu hỏi'
    isValid = false
  }
  
  // Validate order index
  if (!questionForm.orderIndex.trim()) {
    errors.orderIndex = 'Thứ tự không được để trống'
    isValid = false
  }
  
  // Validate difficulty level
  if (!questionForm.difficultyLevel) {
    errors.difficultyLevel = 'Vui lòng chọn mức độ khó'
    isValid = false
  }
  
  // Validate score weight
  if (!questionForm.scoreWeight || questionForm.scoreWeight < 1) {
    errors.scoreWeight = 'Trọng số điểm phải lớn hơn 0'
    isValid = false
  }
  
  // Validate media: if mediaType is selected, mediaFile must be selected and vice versa
  if (questionForm.mediaType && !mediaFile.value) {
    errors.mediaFile = 'Vui lòng chọn file media khi đã chọn loại media'
    isValid = false
  }
  
  if (mediaFile.value && !questionForm.mediaType) {
    errors.mediaType = 'Vui lòng chọn loại media khi đã chọn file'
    isValid = false
  }
  
  return isValid
}

const handleSubmit = async () => {
  if (!validateForm()) return
  
  try {
    isSubmitting.value = true
    
    // Create FormData for multipart request
    const formData = new FormData()
    
    // Add required text fields
    formData.append('questionText', questionForm.questionText.trim())
    formData.append('questionType', questionForm.questionType)
    formData.append('orderIndex', questionForm.orderIndex.trim())
    formData.append('exerciseId', props.exerciseId)
    formData.append('scoreWeight', questionForm.scoreWeight.toString())
    
    // Add optional fields
    if (questionForm.difficultyLevel) {
      formData.append('difficultyLevel', questionForm.difficultyLevel)
    }
    
    if (questionForm.mediaType) {
      formData.append('mediaType', questionForm.mediaType)
    }
    
    // Add media file if selected
    if (mediaFile.value) {
      formData.append('mediaUrl', mediaFile.value)
    }
    
    // Call API to create question
    const response = await createExerciseQuestion(formData)
    
    if (response.code === 0 && response.result) {
      // Success - emit the created question data
      emit('created', response.result)
      
      // Close modal after successful creation
      closeModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi tạo câu hỏi')
    }
  } catch (error) {
    console.error('Error creating question:', error)
    // You can add error notification here if needed
    alert('Lỗi: ' + (error.message || 'Không thể tạo câu hỏi'))
  } finally {
    isSubmitting.value = false
  }
}

const closeModal = () => {
  // Reset form
  questionForm.questionText = ''
  questionForm.questionType = ''
  questionForm.orderIndex = ''
  questionForm.exerciseId = ''
  questionForm.difficultyLevel = ''
  questionForm.scoreWeight = 1
  questionForm.mediaType = ''
  
  // Reset media
  removeMediaFile()
  
  // Reset errors
  errors.questionText = ''
  errors.questionType = ''
  errors.orderIndex = ''
  errors.scoreWeight = ''
  errors.difficultyLevel = ''
  errors.mediaFile = ''
  errors.mediaType = ''
  
  isSubmitting.value = false
  emit('close')
}
</script>
