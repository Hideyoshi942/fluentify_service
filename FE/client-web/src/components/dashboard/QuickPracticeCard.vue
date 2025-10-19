<template>
  <div class="bg-white/70 backdrop-blur-sm rounded-3xl shadow-xl p-6 border border-white/20">
    <!-- Header -->
    <div class="flex items-center justify-between mb-6">
      <div>
        <h3 class="text-xl font-bold text-gray-800 mb-1">Luyện kỹ năng nhanh</h3>
        <p class="text-sm text-gray-600">Quick Practice</p>
      </div>
      <div class="w-12 h-12 rounded-full bg-gradient-to-r from-purple-500 to-blue-500 flex items-center justify-center">
        <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
        </svg>
      </div>
    </div>

    <!-- Quick Practice Items -->
    <div class="space-y-3">
      <div
        v-for="practice in quickPractices"
        :key="practice.id"
        @click="handlePracticeClick(practice)"
        class="flex items-center p-4 bg-white/50 rounded-xl border border-gray-200/50 hover:bg-white/80 hover:border-purple-200 cursor-pointer transition-all duration-200 group"
      >
        <!-- Icon -->
        <div :class="['w-10 h-10 rounded-lg flex items-center justify-center mr-4', practice.iconBg]">
          <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" :d="practice.iconPath" />
          </svg>
        </div>
        
        <!-- Content -->
        <div class="flex-1">
          <h4 class="font-semibold text-gray-800 group-hover:text-purple-700 transition-colors">
            {{ practice.title }}
          </h4>
          <p class="text-sm text-gray-600">{{ practice.description }}</p>
        </div>
        
        <!-- Duration & Action -->
        <div class="text-right">
          <div class="text-xs text-gray-500 mb-1">{{ practice.duration }}</div>
          <div class="w-6 h-6 rounded-full bg-gray-100 group-hover:bg-purple-100 flex items-center justify-center transition-colors">
            <svg class="w-3 h-3 text-gray-600 group-hover:text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
            </svg>
          </div>
        </div>
      </div>
    </div>

    <!-- View All Button -->
    <div class="mt-6 pt-4 border-t border-gray-200/50">
      <button
        @click="handleViewAll"
        class="w-full text-center text-sm font-medium text-purple-600 hover:text-purple-700 transition-colors"
      >
        Xem tất cả bài luyện tập →
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'

const props = defineProps({
  practices: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits(['practice-click', 'view-all'])

// Default quick practices if none provided
const quickPractices = ref(props.practices.length > 0 ? props.practices : [
  {
    id: 1,
    title: 'Luyện phát âm',
    description: 'Cải thiện phát âm với AI',
    duration: '5 phút',
    iconBg: 'bg-red-500',
    iconPath: 'M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z',
    type: 'pronunciation'
  },
  {
    id: 2,
    title: 'Luyện viết',
    description: 'Viết và được AI đánh giá',
    duration: '15 phút',
    iconBg: 'bg-blue-500',
    iconPath: 'M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z',
    type: 'writing'
  },
  {
    id: 3,
    title: 'Luyện nói',
    description: 'Trò chuyện với AI',
    duration: '10 phút',
    iconBg: 'bg-orange-500',
    iconPath: 'M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z',
    type: 'speaking'
  },
  {
    id: 4,
    title: 'Học bài học',
    description: 'Khóa học và bài học',
    duration: '20 phút',
    iconBg: 'bg-green-500',
    iconPath: 'M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253',
    type: 'courses'
  }
])

const handlePracticeClick = (practice) => {
  emit('practice-click', practice)
}

const handleViewAll = () => {
  emit('view-all')
}
</script>
