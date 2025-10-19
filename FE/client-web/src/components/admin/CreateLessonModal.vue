<template>
  <div v-if="show" class="fixed inset-0 z-50 overflow-y-auto">
    <div class="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
      <!-- Background overlay -->
      <div class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity" @click="onClose"></div>

      <!-- Modal panel -->
      <div class="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full">
        <div class="bg-white px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
          <div class="sm:flex sm:items-start">
            <div class="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-full bg-green-100 sm:mx-0 sm:h-10 sm:w-10">
              <svg class="h-6 w-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
              </svg>
            </div>
            <div class="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left w-full">
              <h3 class="text-lg leading-6 font-medium text-gray-900">
                Tạo bài học mới
              </h3>
              <div class="mt-2">
                <p class="text-sm text-gray-500">
                  Nhập thông tin cho bài học mới
                </p>
              </div>
            </div>
          </div>
          
          <!-- Form -->
          <div class="mt-6 space-y-4">
            <div>
              <label for="lesson-title" class="block text-sm font-medium text-gray-700 mb-1">
                Tiêu đề bài học <span class="text-red-500">*</span>
              </label>
              <input
                id="lesson-title"
                v-model="form.title"
                type="text"
                placeholder="Nhập tiêu đề bài học"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-green-500 focus:border-green-500"
                :class="{ 'border-red-500': errors.title }"
              />
              <p v-if="errors.title" class="mt-1 text-sm text-red-600">{{ errors.title }}</p>
            </div>

            <div>
              <label for="lesson-order" class="block text-sm font-medium text-gray-700 mb-1">
                Thứ tự <span class="text-red-500">*</span>
              </label>
              <input
                id="lesson-order"
                v-model.number="form.orderIndex"
                type="number"
                min="1"
                placeholder="Nhập thứ tự bài học"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-green-500 focus:border-green-500"
                :class="{ 'border-red-500': errors.orderIndex }"
              />
              <p v-if="errors.orderIndex" class="mt-1 text-sm text-red-600">{{ errors.orderIndex }}</p>
              <p class="mt-1 text-xs text-gray-500">Thứ tự sẽ quyết định vị trí hiển thị của bài học</p>
            </div>

            <div>
              <label for="lesson-content" class="block text-sm font-medium text-gray-700 mb-1">
                Nội dung bài học
              </label>
              <textarea
                id="lesson-content"
                v-model="form.content"
                rows="4"
                placeholder="Nhập nội dung bài học (tùy chọn)"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-green-500 focus:border-green-500"
              ></textarea>
              <p class="mt-1 text-xs text-gray-500">Nội dung bài học có thể để trống và cập nhật sau</p>
            </div>

            <!-- Media Files Section -->
            <div class="border-t border-gray-200 pt-4">
              <h4 class="text-sm font-medium text-gray-700 mb-3">Tài liệu đa phương tiện</h4>
              
              <!-- Image File -->
              <div class="mb-4">
                <label for="lesson-image" class="block text-sm font-medium text-gray-700 mb-2">
                  Hình ảnh bài học
                </label>
                <input
                  ref="imageInput"
                  id="lesson-image"
                  type="file"
                  accept="image/*"
                  @change="onImageSelected"
                  class="hidden"
                />
                <div class="flex items-center space-x-3">
                  <button
                    type="button"
                    @click="openImagePicker"
                    class="px-3 py-2 text-sm text-green-600 border border-green-300 rounded-md hover:bg-green-50 transition-colors"
                  >
                    Chọn hình ảnh
                  </button>
                  <span v-if="selectedImageFile" class="text-sm text-gray-600">
                    {{ selectedImageFile.name }}
                  </span>
                  <button
                    v-if="selectedImageFile"
                    type="button"
                    @click="removeImage"
                    class="text-red-600 hover:text-red-800 text-sm"
                  >
                    Xóa
                  </button>
                </div>
                <p class="mt-1 text-xs text-gray-500">Hỗ trợ: JPG, PNG, GIF (tối đa 5MB)</p>
              </div>

              <!-- Audio File -->
              <div class="mb-4">
                <label for="lesson-audio" class="block text-sm font-medium text-gray-700 mb-2">
                  Âm thanh bài học
                </label>
                <input
                  ref="audioInput"
                  id="lesson-audio"
                  type="file"
                  accept="audio/*"
                  @change="onAudioSelected"
                  class="hidden"
                />
                <div class="flex items-center space-x-3">
                  <button
                    type="button"
                    @click="openAudioPicker"
                    class="px-3 py-2 text-sm text-green-600 border border-green-300 rounded-md hover:bg-green-50 transition-colors"
                  >
                    Chọn âm thanh
                  </button>
                  <span v-if="selectedAudioFile" class="text-sm text-gray-600">
                    {{ selectedAudioFile.name }}
                  </span>
                  <button
                    v-if="selectedAudioFile"
                    type="button"
                    @click="removeAudio"
                    class="text-red-600 hover:text-red-800 text-sm"
                  >
                    Xóa
                  </button>
                </div>
                <p class="mt-1 text-xs text-gray-500">Hỗ trợ: MP3, WAV, AAC (tối đa 10MB)</p>
              </div>

              <!-- Video File -->
              <div class="mb-4">
                <label for="lesson-video" class="block text-sm font-medium text-gray-700 mb-2">
                  Video bài học
                </label>
                <input
                  ref="videoInput"
                  id="lesson-video"
                  type="file"
                  accept="video/*"
                  @change="onVideoSelected"
                  class="hidden"
                />
                <div class="flex items-center space-x-3">
                  <button
                    type="button"
                    @click="openVideoPicker"
                    class="px-3 py-2 text-sm text-green-600 border border-green-300 rounded-md hover:bg-green-50 transition-colors"
                  >
                    Chọn video
                  </button>
                  <span v-if="selectedVideoFile" class="text-sm text-gray-600">
                    {{ selectedVideoFile.name }}
                  </span>
                  <button
                    v-if="selectedVideoFile"
                    type="button"
                    @click="removeVideo"
                    class="text-red-600 hover:text-red-800 text-sm"
                  >
                    Xóa
                  </button>
                </div>
                <p class="mt-1 text-xs text-gray-500">Hỗ trợ: MP4, AVI, MOV (tối đa 50MB)</p>
              </div>
            </div>
          </div>
        </div>
        
        <div class="bg-gray-50 px-4 py-3 sm:px-6 sm:flex sm:flex-row-reverse">
          <button
            type="button"
            @click="onSubmit"
            :disabled="isSubmitting"
            class="w-full inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-green-600 text-base font-medium text-white hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 disabled:opacity-50 disabled:cursor-not-allowed sm:ml-3 sm:w-auto sm:text-sm"
          >
            <svg v-if="isSubmitting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isSubmitting ? 'Đang tạo...' : 'Tạo bài học' }}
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
  sectionId: {
    type: String,
    required: true
  }
})

const emit = defineEmits(['close', 'created'])

const form = reactive({
  title: '',
  orderIndex: 1,
  content: ''
})

const errors = reactive({
  title: '',
  orderIndex: ''
})

const isSubmitting = ref(false)

// File handling
const imageInput = ref(null)
const audioInput = ref(null)
const videoInput = ref(null)
const selectedImageFile = ref(null)
const selectedAudioFile = ref(null)
const selectedVideoFile = ref(null)

// Reset form when modal opens
watch(() => props.show, (newVal) => {
  if (newVal) {
    resetForm()
  }
})

const resetForm = () => {
  form.title = ''
  form.orderIndex = 1
  form.content = ''
  errors.title = ''
  errors.orderIndex = ''
  
  // Reset files
  selectedImageFile.value = null
  selectedAudioFile.value = null
  selectedVideoFile.value = null
  
  // Reset file inputs
  if (imageInput.value) imageInput.value.value = ''
  if (audioInput.value) audioInput.value.value = ''
  if (videoInput.value) videoInput.value.value = ''
}

const validateForm = () => {
  let isValid = true
  
  // Reset errors
  errors.title = ''
  errors.orderIndex = ''
  
  // Validate title
  if (!form.title.trim()) {
    errors.title = 'Tiêu đề không được để trống'
    isValid = false
  } else if (form.title.trim().length < 3) {
    errors.title = 'Tiêu đề phải có ít nhất 3 ký tự'
    isValid = false
  }
  
  // Validate orderIndex
  if (!form.orderIndex || form.orderIndex < 1) {
    errors.orderIndex = 'Thứ tự phải là số lớn hơn 0'
    isValid = false
  }
  
  return isValid
}

// File handling functions
const openImagePicker = () => {
  if (imageInput.value) {
    imageInput.value.click()
  }
}

const openAudioPicker = () => {
  if (audioInput.value) {
    audioInput.value.click()
  }
}

const openVideoPicker = () => {
  if (videoInput.value) {
    videoInput.value.click()
  }
}

const onImageSelected = (event) => {
  const file = event.target.files[0]
  if (!file) return
  
  // Validate file type
  if (!file.type.startsWith('image/')) {
    alert('Vui lòng chọn file hình ảnh hợp lệ')
    return
  }
  
  // Validate file size (5MB)
  if (file.size > 5 * 1024 * 1024) {
    alert('File hình ảnh quá lớn. Vui lòng chọn file nhỏ hơn 5MB')
    return
  }
  
  selectedImageFile.value = file
}

const onAudioSelected = (event) => {
  const file = event.target.files[0]
  if (!file) return
  
  // Validate file type
  if (!file.type.startsWith('audio/')) {
    alert('Vui lòng chọn file âm thanh hợp lệ')
    return
  }
  
  // Validate file size (10MB)
  if (file.size > 10 * 1024 * 1024) {
    alert('File âm thanh quá lớn. Vui lòng chọn file nhỏ hơn 10MB')
    return
  }
  
  selectedAudioFile.value = file
}

const onVideoSelected = (event) => {
  const file = event.target.files[0]
  if (!file) return
  
  // Validate file type
  if (!file.type.startsWith('video/')) {
    alert('Vui lòng chọn file video hợp lệ')
    return
  }
  
  // Validate file size (50MB)
  if (file.size > 50 * 1024 * 1024) {
    alert('File video quá lớn. Vui lòng chọn file nhỏ hơn 50MB')
    return
  }
  
  selectedVideoFile.value = file
}

const removeImage = () => {
  selectedImageFile.value = null
  if (imageInput.value) {
    imageInput.value.value = ''
  }
}

const removeAudio = () => {
  selectedAudioFile.value = null
  if (audioInput.value) {
    audioInput.value.value = ''
  }
}

const removeVideo = () => {
  selectedVideoFile.value = null
  if (videoInput.value) {
    videoInput.value.value = ''
  }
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
      orderIndex: parseInt(form.orderIndex),
      content: form.content.trim(),
      sectionId: props.sectionId,
      imageFile: selectedImageFile.value,
      audioFile: selectedAudioFile.value,
      videoFile: selectedVideoFile.value
    })
    
    // Close modal after successful creation
    onClose()
  } catch (error) {
    console.error('Error creating lesson:', error)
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
