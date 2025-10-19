<template>
  <div v-if="show" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
    <div class="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
      <div class="flex items-center justify-between p-6 border-b border-gray-200">
        <h3 class="text-lg font-medium text-gray-900">Tạo khóa học mới</h3>
        <button @click="closeModal" class="p-2 text-gray-400 hover:text-gray-600">
          <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
          </svg>
        </button>
      </div>
      
      <div class="p-6">
        <form @submit.prevent="handleSubmit" class="space-y-6">
          <!-- Course Image -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Hình ảnh khóa học</label>
            <div class="flex items-center space-x-4">
              <div class="relative w-32 h-24">
                <img 
                  v-if="courseData.imageUrl && courseData.imageUrl !== ''" 
                  :src="courseData.imageUrl" 
                  alt="Course Image"
                  class="w-full h-full object-cover rounded-lg border border-gray-200 cursor-pointer hover:opacity-80 transition-opacity"
                  @click="openFilePicker"
                />
                <div v-else class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center cursor-pointer hover:bg-gray-50 transition-colors" @click="openFilePicker">
                  <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
                  </svg>
                </div>
                <!-- Hidden file input -->
                <input 
                  ref="fileInput"
                  type="file" 
                  accept="image/*"
                  @change="handleImageFileSelect"
                  class="hidden"
                />
                <!-- Remove button for existing image -->
                <button
                  v-if="courseData.imageUrl && courseData.imageUrl !== ''"
                  @click.stop="removeImage"
                  class="absolute -top-2 -right-2 w-6 h-6 bg-red-500 text-white rounded-full flex items-center justify-center hover:bg-red-600"
                >
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                  </svg>
                </button>
              </div>
              <div class="flex-1">
                <p class="text-sm text-gray-500">Click vào ảnh để chọn hình ảnh khóa học</p>
                <p class="text-xs text-gray-400 mt-1">Hỗ trợ: JPG, PNG, GIF (Tối đa 5MB)</p>
              </div>
            </div>
          </div>

          <!-- Title -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề khóa học *</label>
            <input 
              v-model="courseData.title" 
              type="text" 
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập tiêu đề khóa học"
            />
          </div>

          <!-- Theme -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Chủ đề *</label>
            <div class="relative">
              <select v-model="courseData.theme" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn chủ đề</option>
                  <option value="Grammar">Grammar</option>
                <option value="Vocabulary">Vocabulary</option>
                <option value="Speaking">Speaking</option>
                <option value="Listening">Listening</option>
                <option value="Reading">Reading</option>
                <option value="Writing">Writing</option>
                <option value="Conversation">Conversation</option>
                <option value="Pronunciation">Pronunciation</option>
                <option value="Culture">Culture</option>
                <option value="Other">Other</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Language -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ *</label>
            <div class="relative">
              <select v-model="courseData.language" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn ngôn ngữ</option>
                <option value="English">English</option>
                <option value="Japanese">日本語</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Level -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ *</label>
            <div class="relative">
              <select v-model="courseData.level" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn cấp độ</option>
                <option value="Beginner">Người mới bắt đầu</option>
                <option value="A1">A1</option>
                <option value="A2">A2</option>
                <option value="B1">B1</option>
                <option value="B2">B2</option>
                <option value="C1">C1</option>
                <option value="C2">C2</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Description with Markdown Support -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <MarkdownEditor
              ref="markdownEditorRef"
              v-model="courseData.description"
              height="200px"
              placeholder="Nhập mô tả khóa học với Markdown..."
              help-text="Sử dụng Markdown để định dạng nội dung. Hỗ trợ: # Tiêu đề, **Bold**, *Italic*, - Danh sách, [Link](url), ![Image](url)"
            />
          </div>
        </form>
      </div>
      
      <div class="flex items-center justify-end space-x-3 p-6 border-t border-gray-200">
        <button type="button" @click="closeModal" class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
          Hủy
        </button>
        <button 
          type="button"
          @click="handleSubmit" 
          :disabled="isCreating"
          class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center"
        >
          <svg v-if="isCreating" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          {{ isCreating ? 'Đang tạo...' : 'Tạo khóa học' }}
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { createCourse } from '../../../services/courseService'
import MarkdownEditor from '../../MarkdownEditor.vue'
import MarkdownViewer from '../../MarkdownViewer.vue'
import NotificationToast from '../../NotificationToast.vue'

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  }
})

const emit = defineEmits(['close', 'created'])

// Form data
const courseData = reactive({
  title: '',
  theme: '',
  description: '',
  language: '',
  level: '',
  imageUrl: '',
})

// State
const isCreating = ref(false)
const fileInput = ref(null)
const selectedFile = ref(null)
const markdownEditorRef = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

const showError = (title, message) => {
  notificationData.value = { type: 'error', title, message }
  showNotification.value = true
}

const showInfo = (title, message) => {
  notificationData.value = { type: 'info', title, message }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Methods
const closeModal = () => {
  resetForm()
  emit('close')
}

const resetForm = () => {
  courseData.title = ''
  courseData.theme = ''
  courseData.description = ''
  courseData.language = ''
  courseData.level = ''
  courseData.imageUrl = ''
  selectedFile.value = null
  // Reset markdown editor content
  if (markdownEditorRef.value) {
    markdownEditorRef.value.setContent('')
  }
}

const handleSubmit = async () => {
  console.log('🚀 handleSubmit được gọi!')
  console.log('📋 Course data:', courseData)
  
  if (!courseData.title || !courseData.theme || !courseData.language || !courseData.level) {
    showInfo('Thiếu thông tin', 'Vui lòng điền đầy đủ thông tin bắt buộc.')
    return
  }

  try {
    isCreating.value = true
    
    // Chuẩn bị dữ liệu để gửi (loại bỏ imageUrl vì sẽ gửi file)
    const courseRequest = {
      title: courseData.title,
      theme: courseData.theme,
      description: courseData.description,
      language: courseData.language,
      level: courseData.level,
    }
    
    console.log('📤 Gửi request tạo khóa học:', courseRequest)
    console.log('📁 File được chọn:', selectedFile.value)
    
    const response = await createCourse(courseRequest, selectedFile.value)
    
    if (response.code === 0) {
      // Show success notification
      emit('created', response.result)
      closeModal()
    } else {
      // Show API error message if available, else default
      const apiMsg = response.message || 'Có lỗi xảy ra khi tạo khóa học'
      showError('Tạo khóa học thất bại', apiMsg)
    }
  } catch (error) {
    console.error('Error creating course:', error)
    const apiMessage = error?.response?.data?.message || error?.message || 'Có lỗi xảy ra khi tạo khóa học'
    showError('Tạo khóa học thất bại', apiMessage)
  } finally {
    isCreating.value = false
  }
}

// Image handling
const openFilePicker = () => {
  fileInput.value.click()
}

const handleImageFileSelect = (event) => {
  const file = event.target.files[0]
  if (file) {
    selectedFile.value = file
    const url = URL.createObjectURL(file)
    courseData.imageUrl = url
  }
  event.target.value = ''
}

const removeImage = () => {
  courseData.imageUrl = ''
  selectedFile.value = null
}
</script>

<style scoped>
/* Custom styles for the modal if needed */
</style>
