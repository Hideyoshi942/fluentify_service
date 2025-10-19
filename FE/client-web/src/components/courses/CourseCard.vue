<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 overflow-hidden h-full flex flex-col"
       :class="{ 'border-2 border-purple-200': featured }">
    
    <!-- Course Image -->
    <div class="relative">
      <img v-if="course.image && showImage" :src="course.image" :alt="course.title" class="w-full h-48 object-cover" @error="onImgError" />
      <div v-else class="w-full h-48 bg-gray-100 flex items-center justify-center">
        <svg class="w-10 h-10 text-gray-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
        </svg>
      </div>
      
      <!-- Featured Badge -->
      <div v-if="featured" class="absolute top-3 left-3">
        <span class="bg-gradient-to-r from-purple-600 to-blue-600 text-white text-xs font-semibold px-3 py-1 rounded-full">
          Đề xuất
        </span>
      </div>
      
      <!-- Price Badge -->
      <div class="absolute top-3 right-3">
        <span class="bg-green-500 text-white text-xs font-semibold px-3 py-1 rounded-full">
          Miễn phí
        </span>
      </div>
    </div>

    <!-- Course Content -->
    <div class="p-6 flex-1 flex flex-col">
      <!-- Course Header -->
      <div class="flex items-start justify-between mb-3">
        <div class="flex-1">
          <h3 class="text-lg font-semibold text-gray-800 mb-2 line-clamp-2 fixed-title">{{ course.title }}</h3>
          <p class="text-sm text-gray-600 mb-3 line-clamp-2 fixed-desc">{{ course.description }}</p>
        </div>
      </div>

      <!-- Course Meta -->
      <div class="flex items-center gap-4 mb-4 text-sm text-gray-500">
        <div class="flex items-center gap-1">
          <Icon name="ClockIcon" icon-class="w-4 h-4" />
          <span>Thời gian tạo: {{ formatDuration(course.createdAt) }}</span>
        </div>
      </div>

      <!-- Course Tags -->
      <div class="flex flex-wrap gap-2 mb-4 min-h-[1.5rem]">
        <span v-for="tag in limitedTags" :key="tag" 
              class="px-2 py-1 bg-gray-100 text-gray-600 text-xs rounded-full">
          {{ tag }}
        </span>
      </div>

      <!-- Course Level -->
      <div class="flex items-center gap-2 mb-4">
        <span class="text-xs font-medium text-gray-500">Trình độ:</span>
        <span class="px-2 py-1 text-xs font-medium rounded-full"
              :class="getLevelColor(course.level)">
          {{ capitalizeFirst(course.level) }}
        </span>
      </div>

      <!-- Action Buttons -->
      <div class="mt-auto flex gap-2">
          <button 
            @click="$emit('resume', course)"
            class="flex-1 bg-purple-600 text-white py-2 px-4 rounded-lg hover:bg-purple-700 transition-colors font-medium text-sm"
          >
            <div class="flex items-center justify-center gap-2">
              <Icon name="PlayIcon" icon-class="w-4 h-4" />
              {{ course.enrolled ? 'Tiếp tục học' : 'Bắt đầu học' }}
            </div>
          </button>

        <button 
          @click="$emit('preview', course)"
          class="px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
        >
          <Icon name="EyeIcon" icon-class="w-4 h-4" />
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref } from 'vue'
import Icon from '../icons/Icon.vue'

const props = defineProps({
  course: {
    type: Object,
    required: true
  },
  viewMode: {
    type: String,
    default: 'grid'
  },
  featured: {
    type: Boolean,
    default: false
  }
})

const emit = defineEmits(['enroll', 'resume', 'preview'])

// Image error fallback
const showImage = ref(true)
const onImgError = () => { showImage.value = false }

const limitedTags = computed(() => {
  const tags = Array.isArray(props.course?.tags) ? props.course.tags : []
  return tags.slice(0, 2)
})

const getLevelColor = (level) => {
  switch (level?.toLowerCase()) {
    case 'beginner':
    case 'a1':
    case 'a2':
      return 'bg-green-100 text-green-700'
    case 'intermediate':
    case 'b1':
    case 'b2':
      return 'bg-yellow-100 text-yellow-700'
    case 'advanced':
    case 'c1':
    case 'c2':
      return 'bg-red-100 text-red-700'
    default:
      return 'bg-gray-100 text-gray-700'
  }
}

const capitalizeFirst = (str) => {
  if (!str) return ''
  return str.charAt(0).toUpperCase() + str.slice(1)
}

const formatDuration = (createdAt) => {
  const created = new Date(createdAt)        // parse string hoặc timestamp
  const now = new Date()
  const diffMs = now - created               // chênh lệch mili giây
  const diffMins = Math.floor(diffMs / (1000 * 60))
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60))
  const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24))

  if (diffMins < 60) {
    return `${diffMins} phút trước`
  } else if (diffHours < 24) {
    return `${diffHours} giờ trước`
  } else {
    return `${diffDays} ngày trước`
  }
}
</script>

<style scoped>
.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-clamp: 2;
}

.fixed-title {
  min-height: 3rem; /* ~2 lines for text-lg */
}

.fixed-desc {
  min-height: 2.5rem; /* ~2 lines for text-sm */
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>

