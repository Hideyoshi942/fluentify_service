<template>
  <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20 hover:shadow-xl transition-all transform hover:scale-105">
    <!-- Course Image -->
    <div class="relative mb-4">
      <img :src="course.image" :alt="course.title" class="h-40 w-full object-cover rounded-xl" />
      <div class="absolute top-3 right-3 bg-black/50 text-white text-xs px-2 py-1 rounded-full">
        {{ course.lessonsCompleted }}/{{ course.totalLessons }} bài học
      </div>
      <div v-if="course.isNew" class="absolute top-3 left-3 bg-red-500 text-white text-xs px-2 py-1 rounded-full animate-pulse">
        NEW
      </div>
    </div>
    
    <!-- Course Info -->
    <div class="space-y-3">
      <div>
        <h3 class="font-bold text-lg text-gray-800 mb-1">{{ course.title }}</h3>
        <p class="text-sm text-gray-600">{{ course.description }}</p>
      </div>
      
      <!-- Progress Section -->
      <div class="space-y-2">
        <div class="flex items-center justify-between text-sm">
          <span class="text-gray-600">Tiến trình</span>
          <span class="font-semibold text-purple-600">{{ course.progress }}%</span>
        </div>
        <div class="w-full h-2 bg-gray-200 rounded-full overflow-hidden">
          <div 
            class="h-2 bg-gradient-to-r from-purple-400 to-blue-500 rounded-full transition-all duration-500" 
            :style="'width:' + course.progress + '%'" 
          />
        </div>
      </div>
      
      <!-- Last Studied -->
      <div class="flex items-center gap-2 text-xs text-gray-500">
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
        </svg>
        Đã học {{ course.lastStudied }}
      </div>
      
      <!-- Course Tags -->
      <div v-if="course.tags && course.tags.length > 0" class="flex flex-wrap gap-1">
        <span 
          v-for="tag in course.tags" 
          :key="tag"
          class="text-xs px-2 py-1 bg-gray-100 text-gray-600 rounded-full"
        >
          {{ tag }}
        </span>
      </div>
      
      <!-- Action Button -->
      <button 
        @click="handleResume"
        class="w-full bg-gradient-to-r from-purple-500 to-blue-600 hover:from-purple-600 hover:to-blue-700 text-white font-medium py-3 rounded-xl transition-all"
      >
        {{ buttonText }}
      </button>
    </div>
  </div>
</template>

<script setup>
const props = defineProps({
  course: {
    type: Object,
    required: true
  },
  buttonText: {
    type: String,
    default: 'Tiếp tục khóa học'
  }
})

const emit = defineEmits(['resume'])

const handleResume = () => {
  emit('resume', props.course)
}
</script>
