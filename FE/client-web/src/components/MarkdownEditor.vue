<template>
  <div class="markdown-editor">
    <!-- Toolbar -->
    <div class="border border-gray-300 border-b-0 rounded-t-md bg-gray-50 px-3 py-2">
      <div class="flex items-center justify-between">
        <div class="flex items-center space-x-2">
          <button
            v-for="button in toolbarButtons"
            :key="button.name"
            @click="button.action === 'uploadImage' ? triggerImageUpload() : insertMarkdown(button.pattern)"
            :title="button.action === 'uploadImage' ? `${button.title} (Ctrl+Shift+I)` : button.title"
            :disabled="button.action === 'uploadImage' && isUploading"
            class="p-1 text-gray-600 hover:text-gray-800 hover:bg-gray-200 rounded disabled:opacity-50 disabled:cursor-not-allowed"
            type="button"
          >
            <svg v-if="button.icon && !(button.action === 'uploadImage' && isUploading)" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" :d="button.icon"></path>
            </svg>
            <svg v-else-if="button.action === 'uploadImage' && isUploading" class="w-4 h-4 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
            </svg>
            <span v-else class="text-sm font-semibold">{{ button.name }}</span>
          </button>
        </div>
        
        <!-- Hidden file input for image upload -->
        <input
          ref="fileInputRef"
          type="file"
          accept="image/*"
          @change="handleImageUpload"
          class="hidden"
        />
        <div class="flex items-center space-x-2">
          <button
            @click="togglePreview"
            :class="[
              'px-2 py-1 text-xs rounded',
              showPreview ? 'bg-teal-100 text-teal-700' : 'bg-gray-200 text-gray-600'
            ]"
            type="button"
          >
            {{ showPreview ? 'Edit' : 'Preview' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Editor/Preview Area -->
    <div class="border border-gray-300 rounded-b-md overflow-hidden" :style="{ height: height }">
      <div v-if="!showPreview" class="h-full relative">
         <textarea
           ref="textareaRef"
           v-model="localValue"
           :placeholder="placeholder"
           class="w-full h-full p-3 border-0 resize-none focus:outline-none focus:ring-0 font-mono text-sm"
           @input="onInput"
           @keydown="handleKeydown"
           style="line-height: 1.4;"
         ></textarea>
        <!-- Image preview overlay for base64 images -->
        <div v-if="hasBase64Images" class="absolute top-2 right-2 bg-blue-100 text-blue-800 text-xs px-2 py-1 rounded-full">
          📷 {{ base64ImageCount }} ảnh
        </div>
      </div>
      <div v-else class="h-full overflow-y-auto p-3 bg-gray-50">
        <div class="prose prose-sm max-w-none" v-html="renderedContent"></div>
      </div>
    </div>
    
    <p v-if="helpText" class="text-xs text-gray-500 mt-1">{{ helpText }}</p>
    
    <!-- Image URL Modal -->
    <div v-if="showImageModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-md w-full">
        <div class="flex items-center justify-between p-4 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chèn ảnh</h3>
          <button @click="closeImageModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        
        <div class="p-4 space-y-4">
          <!-- Upload from file -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Upload từ máy tính</label>
            <div
              @click="triggerFileInput"
              @dragover.prevent
              @drop.prevent="handleDrop"
              class="w-full border-2 border-dashed border-gray-300 rounded-lg p-6 text-center hover:border-teal-400 hover:bg-teal-50 cursor-pointer transition-colors"
            >
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
              </svg>
              <div class="mt-2">
                <p class="text-sm text-gray-600">
                  <span class="font-medium text-teal-600 hover:text-teal-500">Click để chọn ảnh</span>
                  hoặc kéo thả vào đây
                </p>
                <p class="text-xs text-gray-500 mt-1">PNG, JPG, GIF tối đa 5MB</p>
                <p class="text-xs text-blue-600 mt-1">💡 Ảnh sẽ được tự động resize để tối ưu kích thước</p>
              </div>
            </div>
          </div>
          
          <!-- Divider -->
          <div class="relative">
            <div class="absolute inset-0 flex items-center">
              <div class="w-full border-t border-gray-300"></div>
            </div>
            <div class="relative flex justify-center text-sm">
              <span class="px-2 bg-white text-gray-500">hoặc</span>
            </div>
          </div>
          
          <!-- Insert from URL -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Chèn từ URL</label>
            <div class="space-y-2">
              <input
                v-model="imageUrl"
                type="url"
                placeholder="https://example.com/image.jpg"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
              <input
                v-model="imageAlt"
                type="text"
                placeholder="Mô tả ảnh (tùy chọn)"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
            </div>
          </div>
        </div>
        
        <div class="flex justify-end space-x-3 p-4 border-t border-gray-200">
          <button
            @click="closeImageModal"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50"
          >
            Hủy
          </button>
          <button
            @click="insertImageFromUrl"
            :disabled="!imageUrl"
            class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed"
          >
            Chèn ảnh
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, watch, nextTick, onMounted, onBeforeUnmount } from 'vue'
import MarkdownIt from 'markdown-it'

const props = defineProps({
  modelValue: {
    type: String,
    default: ''
  },
  height: {
    type: String,
    default: '300px'
  },
  helpText: {
    type: String,
    default: 'Hỗ trợ Markdown. Sử dụng các nút trên để chèn Markdown syntax.'
  },
  placeholder: {
    type: String,
    default: ''
  }
})

const emit = defineEmits(['update:modelValue', 'change'])

const textareaRef = ref(null)
const fileInputRef = ref(null)
const localValue = ref(props.modelValue)
const showPreview = ref(false)
const isUploading = ref(false)
const showImageModal = ref(false)
const imageUrl = ref('')
const imageAlt = ref('')
const uploadedImages = ref(new Map()) // Store base64 images with unique IDs

const md = new MarkdownIt({
  html: true,
  linkify: true,
  typographer: true
})

const renderedContent = computed(() => {
  if (!localValue.value) return ''
  
  // Replace image placeholders with actual base64 data for preview
  let content = localValue.value
  const imagePlaceholderRegex = /!\[([^\]]*)\]\(\[Ảnh đã upload - ([^\]]+)\]\)/g
  
  content = content.replace(imagePlaceholderRegex, (match, alt, imageId) => {
    // Find the base64 data for this image using the imageId
    const base64 = uploadedImages.value.get(imageId)
    if (base64) {
      return `![${alt}](${base64})`
    }
    return match // Return original if not found
  })
  
  return md.render(content)
})

const hasBase64Images = computed(() => {
  return localValue.value && localValue.value.includes('[Ảnh đã upload -')
})

const base64ImageCount = computed(() => {
  if (!localValue.value) return 0
  const matches = localValue.value.match(/\[Ảnh đã upload - [^\]]+\]/g)
  return matches ? matches.length : 0
})

const toolbarButtons = [
  { name: 'H1', pattern: '# ', title: 'Heading 1', icon: null },
  { name: 'H2', pattern: '## ', title: 'Heading 2', icon: null },
  { name: 'H3', pattern: '### ', title: 'Heading 3', icon: null },
  { name: 'B', pattern: '**text**', title: 'Bold', icon: 'M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z' },
  { name: 'I', pattern: '*text*', title: 'Italic', icon: 'M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14' },
  { name: 'Link', pattern: '[text](url)', title: 'Link', icon: 'M13.828 10.172a4 4 0 00-5.656 0l-4 4a4 4 0 105.656 5.656l1.102-1.101m-.758-4.899a4 4 0 005.656 0l4-4a4 4 0 00-5.656-5.656l-1.1 1.1' },
  { name: 'List', pattern: '- item', title: 'List', icon: 'M4 6h16M4 10h16M4 14h16M4 18h16' },
  { name: 'Code', pattern: '`code`', title: 'Code', icon: 'M10 20l4-16m4 4l4 4-4 4M6 16l-4-4 4-4' },
  { name: 'Image', pattern: '![alt](url)', title: 'Insert Image', icon: 'M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z', action: 'uploadImage' }
]

const onInput = () => {
  emit('update:modelValue', localValue.value)
  emit('change', localValue.value)
}

const insertMarkdown = (pattern) => {
  const textarea = textareaRef.value
  if (!textarea) return

  const start = textarea.selectionStart
  const end = textarea.selectionEnd
  const selectedText = localValue.value.substring(start, end)
  
  let replacement = pattern
  if (pattern.includes('text') && selectedText) {
    replacement = pattern.replace('text', selectedText)
  } else if (pattern.includes('text') && !selectedText) {
    replacement = pattern.replace('text', '')
  } else if (selectedText) {
    replacement = selectedText
  }

  // Check if this is a block-level element that needs line breaks
  const isBlockElement = pattern.startsWith('#') || pattern.startsWith('-') || pattern.startsWith('`')
  
  if (isBlockElement) {
    const beforeText = localValue.value.substring(0, start)
    const afterText = localValue.value.substring(end)
    
    // Add line break before if not at start of line
    const needsLineBreakBefore = beforeText.length > 0 && !beforeText.endsWith('\n')
    // Add line break after if not at end of line
    const needsLineBreakAfter = afterText.length > 0 && !afterText.startsWith('\n')
    
    if (needsLineBreakBefore) {
      replacement = '\n' + replacement
    }
    if (needsLineBreakAfter) {
      replacement = replacement + '\n'
    }
  }

  const newValue = localValue.value.substring(0, start) + replacement + localValue.value.substring(end)
  localValue.value = newValue
  
  // Set cursor position
  nextTick(() => {
    const newCursorPos = start + replacement.length
    textarea.setSelectionRange(newCursorPos, newCursorPos)
    textarea.focus()
  })

  emit('update:modelValue', localValue.value)
  emit('change', localValue.value)
}

const togglePreview = () => {
  showPreview.value = !showPreview.value
}

const triggerImageUpload = () => {
  showImageModal.value = true
}

const triggerFileInput = () => {
  fileInputRef.value?.click()
}

const closeImageModal = () => {
  showImageModal.value = false
  imageUrl.value = ''
  imageAlt.value = ''
}

const insertImageFromUrl = () => {
  if (!imageUrl.value) return
  
  const textarea = textareaRef.value
  if (textarea) {
    const start = textarea.selectionStart
    const end = textarea.selectionEnd
    
    // Check if we need to add line breaks before and after
    const beforeText = localValue.value.substring(0, start)
    const afterText = localValue.value.substring(end)
    
    // Add line break before if not at start of line
    const needsLineBreakBefore = beforeText.length > 0 && !beforeText.endsWith('\n')
    // Add line break after if not at end of line
    const needsLineBreakAfter = afterText.length > 0 && !afterText.startsWith('\n')
    
    const altText = imageAlt.value || 'Image'
    const imageMarkdown = `![${altText}](${imageUrl.value})`
    let finalMarkdown = imageMarkdown
    
    if (needsLineBreakBefore) {
      finalMarkdown = '\n' + finalMarkdown
    }
    if (needsLineBreakAfter) {
      finalMarkdown = finalMarkdown + '\n'
    }
    
    const newValue = localValue.value.substring(0, start) + finalMarkdown + localValue.value.substring(end)
    localValue.value = newValue
    
    // Set cursor position after the image (including line breaks)
    nextTick(() => {
      const newCursorPos = start + finalMarkdown.length
      textarea.setSelectionRange(newCursorPos, newCursorPos)
      textarea.focus()
    })
    
    emit('update:modelValue', localValue.value)
    emit('change', localValue.value)
  }
  
  closeImageModal()
}

const handleImageUpload = async (event) => {
  const file = event.target.files[0]
  if (!file) return

  // Validate file type
  if (!file.type.startsWith('image/')) {
    alert('Vui lòng chọn file ảnh hợp lệ')
    return
  }

  // Validate file size (max 5MB)
  if (file.size > 5 * 1024 * 1024) {
    alert('Kích thước file không được vượt quá 5MB')
    return
  }

  try {
    isUploading.value = true
    
    // Resize image to reduce base64 size
    const resizedBase64 = await resizeAndConvertToBase64(file)
    
    // Generate unique ID for the image
    const imageId = `img_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
    
    // Store the base64 image with unique ID
    uploadedImages.value.set(imageId, resizedBase64)
    
     // Insert image markdown at cursor position with short placeholder
     const textarea = textareaRef.value
     if (textarea) {
       const start = textarea.selectionStart
       const end = textarea.selectionEnd
       
       // Check if we need to add line breaks before and after
       const beforeText = localValue.value.substring(0, start)
       const afterText = localValue.value.substring(end)
       
       // Add line break before if not at start of line
       const needsLineBreakBefore = beforeText.length > 0 && !beforeText.endsWith('\n')
       // Add line break after if not at end of line
       const needsLineBreakAfter = afterText.length > 0 && !afterText.startsWith('\n')
       
       const imageMarkdown = `![${file.name}]([Ảnh đã upload - ${imageId}])`
       let finalMarkdown = imageMarkdown
       
       if (needsLineBreakBefore) {
         finalMarkdown = '\n' + finalMarkdown
       }
       if (needsLineBreakAfter) {
         finalMarkdown = finalMarkdown + '\n'
       }
       
       const newValue = localValue.value.substring(0, start) + finalMarkdown + localValue.value.substring(end)
       localValue.value = newValue
       
       // Set cursor position after the image (including line breaks)
       nextTick(() => {
         const newCursorPos = start + finalMarkdown.length
         textarea.setSelectionRange(newCursorPos, newCursorPos)
         textarea.focus()
       })
      
      emit('update:modelValue', localValue.value)
      emit('change', localValue.value)
      
      // Close modal after successful upload
      closeImageModal()
    }
  } catch (error) {
    console.error('Error uploading image:', error)
    alert('Có lỗi xảy ra khi upload ảnh')
  } finally {
    isUploading.value = false
    // Reset file input
    if (fileInputRef.value) {
      fileInputRef.value.value = ''
    }
  }
}

const resizeAndConvertToBase64 = (file, maxWidth = 800, quality = 0.8) => {
  return new Promise((resolve, reject) => {
    const canvas = document.createElement('canvas')
    const ctx = canvas.getContext('2d')
    const img = new Image()
    
    img.onload = () => {
      // Calculate new dimensions
      let { width, height } = img
      
      if (width > maxWidth) {
        height = (height * maxWidth) / width
        width = maxWidth
      }
      
      // Set canvas dimensions
      canvas.width = width
      canvas.height = height
      
      // Draw and compress image
      ctx.drawImage(img, 0, 0, width, height)
      
      // Convert to base64 with compression
      const base64 = canvas.toDataURL('image/jpeg', quality)
      resolve(base64)
    }
    
    img.onerror = reject
    img.src = URL.createObjectURL(file)
  })
}

const convertToBase64 = (file) => {
  return new Promise((resolve, reject) => {
    const reader = new FileReader()
    reader.onload = () => resolve(reader.result)
    reader.onerror = reject
    reader.readAsDataURL(file)
  })
}

const handleDrop = (event) => {
  const files = event.dataTransfer.files
  if (files.length > 0) {
    const file = files[0]
    if (file.type.startsWith('image/')) {
      // Simulate file input change event
      const mockEvent = {
        target: {
          files: [file]
        }
      }
      handleImageUpload(mockEvent)
    } else {
      alert('Vui lòng chọn file ảnh hợp lệ')
    }
  }
}

const setContent = (content) => {
  // Convert base64 images to placeholders when setting content
  const contentWithPlaceholders = convertBase64ToPlaceholders(content)
  localValue.value = contentWithPlaceholders
  emit('update:modelValue', contentWithPlaceholders)
}

const getContent = () => {
  return localValue.value
}

const getContentWithBase64 = () => {
  // Return content with actual base64 data instead of placeholders
  let content = localValue.value
  const imagePlaceholderRegex = /!\[([^\]]*)\]\(\[Ảnh đã upload - ([^\]]+)\]\)/g
  
  content = content.replace(imagePlaceholderRegex, (match, alt, imageId) => {
    const base64 = uploadedImages.value.get(imageId)
    if (base64) {
      return `![${alt}](${base64})`
    }
    return match
  })
  
  return content
}

const convertBase64ToPlaceholders = (content) => {
  // Convert existing base64 images to placeholders for display
  let processedContent = content
  const base64Regex = /!\[([^\]]*)\]\(data:image\/[^)]+\)/g
  
  processedContent = processedContent.replace(base64Regex, (match, alt) => {
    // Generate unique ID for this image
    const imageId = `img_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
    
    // Extract base64 data
    const base64Match = match.match(/data:image\/[^)]+/)
    if (base64Match) {
      const base64 = base64Match[0]
      // Store the base64 image in our Map
      uploadedImages.value.set(imageId, base64)
      // Return placeholder
      return `![${alt}]([Ảnh đã upload - ${imageId}])`
    }
    return match
  })
  
  return processedContent
}

// Watch for external changes to modelValue
watch(() => props.modelValue, (newValue) => {
  if (newValue !== localValue.value) {
    // Convert base64 images to placeholders when loading content
    const contentWithPlaceholders = convertBase64ToPlaceholders(newValue)
    localValue.value = contentWithPlaceholders
  }
})

// Keyboard shortcuts
const handleKeydown = (event) => {
  // Ctrl/Cmd + Shift + I to open image modal
  if ((event.ctrlKey || event.metaKey) && event.shiftKey && event.key === 'I') {
    event.preventDefault()
    triggerImageUpload()
  }
  
  // Handle Enter key for line breaks
  if (event.key === 'Enter') {
    // Allow normal Enter behavior (line break)
    // No preventDefault() needed
  }
}

// Add keyboard event listener
onMounted(() => {
  document.addEventListener('keydown', handleKeydown)
})

onBeforeUnmount(() => {
  document.removeEventListener('keydown', handleKeydown)
})

// Expose methods for parent component
defineExpose({
  setContent,
  getContent,
  getContentWithBase64,
  textarea: textareaRef
})
</script>

<style scoped>
/* Markdown Editor Styles */
.markdown-editor textarea {
  font-family: 'Monaco', 'Menlo', 'Ubuntu Mono', monospace;
  font-size: 14px;
  line-height: 1.5;
}

.markdown-editor .prose {
  color: #374151;
  max-width: none;
}

.markdown-editor .prose h1, 
.markdown-editor .prose h2, 
.markdown-editor .prose h3, 
.markdown-editor .prose h4, 
.markdown-editor .prose h5, 
.markdown-editor .prose h6 {
  color: #111827;
  font-weight: 600;
  margin-top: 1.5em;
  margin-bottom: 0.5em;
}

.markdown-editor .prose h1 {
  font-size: 1.5em;
}

.markdown-editor .prose h2 {
  font-size: 1.25em;
}

.markdown-editor .prose h3 {
  font-size: 1.125em;
}

.markdown-editor .prose p {
  margin-top: 0.75em;
  margin-bottom: 0.75em;
}

.markdown-editor .prose ul, 
.markdown-editor .prose ol {
  margin-top: 0.75em;
  margin-bottom: 0.75em;
  padding-left: 1.5em;
}

.markdown-editor .prose li {
  margin-top: 0.25em;
  margin-bottom: 0.25em;
}

.markdown-editor .prose blockquote {
  border-left: 4px solid #e5e7eb;
  padding-left: 1em;
  margin: 1em 0;
  font-style: italic;
  color: #6b7280;
}

.markdown-editor .prose code {
  background-color: #f3f4f6;
  padding: 0.125em 0.25em;
  border-radius: 0.25em;
  font-size: 0.875em;
}

.markdown-editor .prose pre {
  background-color: #f3f4f6;
  padding: 1em;
  border-radius: 0.5em;
  overflow-x: auto;
  margin: 1em 0;
}

.markdown-editor .prose pre code {
  background-color: transparent;
  padding: 0;
}

.markdown-editor .prose a {
  color: #0d9488;
  text-decoration: underline;
}

.markdown-editor .prose a:hover {
  color: #0f766e;
}

.markdown-editor .prose table {
  width: 100%;
  border-collapse: collapse;
  margin: 1em 0;
}

.markdown-editor .prose th, 
.markdown-editor .prose td {
  border: 1px solid #e5e7eb;
  padding: 0.5em;
  text-align: left;
}

.markdown-editor .prose th {
  background-color: #f9fafb;
  font-weight: 600;
}

.markdown-editor .prose img {
  max-width: 100%;
  max-height: 200px;
  height: auto;
  border-radius: 0.5em;
  margin: 0.5em 0;
  object-fit: cover;
  border: 1px solid #e5e7eb;
  box-shadow: 0 1px 3px 0 rgba(0, 0, 0, 0.1);
}
</style>
