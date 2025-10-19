<template>
  <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20">
    <!-- Header -->
    <div class="flex items-center gap-3 mb-6">
      <div class="w-10 h-10 bg-gradient-to-r from-purple-500 to-blue-500 rounded-xl flex items-center justify-center">
        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
        </svg>
      </div>
      <div>
        <h3 class="text-xl font-bold text-gray-800">{{ title }}</h3>
        <p class="text-sm text-gray-500">{{ subtitle }}</p>
      </div>
    </div>
    
    <!-- Recommendations List -->
    <div class="space-y-4">
      <div 
        v-for="rec in displayRecommendations" 
        :key="rec.id" 
        class="p-4 bg-gray-50 rounded-xl hover:bg-gray-100 transition-colors cursor-pointer"
        @click="handleRecommendationClick(rec)"
      >
        <div class="flex items-start gap-4">
          <img :src="rec.image" :alt="rec.title" class="w-16 h-16 object-cover rounded-lg flex-shrink-0" />
          <div class="flex-1">
            <div class="flex items-center gap-2 mb-1">
              <h4 class="font-semibold text-gray-800 line-clamp-1 fixed-title-1">{{ rec.title }}</h4>
              <span :class="getTypeBadgeClass(rec.type)" class="text-xs px-2 py-1 rounded-full">
                {{ rec.type }}
              </span>
            </div>
            <p class="text-sm text-gray-600 mb-2 line-clamp-2 fixed-desc-2">{{ rec.description }}</p>
            <div class="flex items-center gap-4 text-xs text-gray-500">
              <span>⏱️ {{ rec.duration }}</span>
              <span>⭐ {{ rec.difficulty }}</span>
              <span>🎯 {{ rec.accuracy }}% match</span>
            </div>
          </div>
          <button 
            @click.stop="handleStart(rec)"
            class="bg-purple-500 hover:bg-purple-600 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors"
          >
            {{ startButtonText }}
          </button>
        </div>
      </div>
    </div>
    
    <!-- Empty State -->
    <div v-if="displayRecommendations.length === 0" class="text-center py-8">
      <div class="w-16 h-16 bg-gray-100 rounded-full flex items-center justify-center mx-auto mb-4">
        <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
        </svg>
      </div>
      <p class="text-gray-500">{{ emptyStateText }}</p>
    </div>
  </div>
</template>

<script setup>
import { ref, watch, onMounted } from 'vue'
const props = defineProps({
  title: {
    type: String,
    default: 'Gợi ý học tập'
  },
  subtitle: {
    type: String,
    default: 'Cá nhân hóa cho phong cách học của bạn'
  },
  recommendations: {
    type: Array,
    default: () => []
  },
  startButtonText: {
    type: String,
    default: 'Bắt đầu'
  },
  emptyStateText: {
    type: String,
    default: 'Không có gợi ý nào có sẵn tại thời điểm này'
  }
})

const emit = defineEmits(['recommendation-click', 'start'])

const displayRecommendations = ref([])

const pickRandomUpToThree = (items) => {
  if (!Array.isArray(items) || items.length === 0) {
    displayRecommendations.value = []
    return
  }
  // Prefer only courses if provided; fallback to all
  const onlyCourses = items.filter(item => item && item.type === 'Course')
  const pool = onlyCourses.length > 0 ? onlyCourses : items
  const shuffled = [...pool]
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
  }
  displayRecommendations.value = shuffled.slice(0, Math.min(3, shuffled.length))
}

const updateDisplayRecommendations = () => {
  pickRandomUpToThree(props.recommendations)
}

watch(() => props.recommendations, updateDisplayRecommendations, { immediate: true })
onMounted(updateDisplayRecommendations)

const getTypeBadgeClass = (type) => {
  const classes = {
    'Video': 'bg-blue-100 text-blue-700',
    'Listening': 'bg-green-100 text-green-700',
    'Vocabulary': 'bg-purple-100 text-purple-700',
    'Grammar': 'bg-yellow-100 text-yellow-700',
    'Speaking': 'bg-red-100 text-red-700'
  }
  return classes[type] || 'bg-gray-100 text-gray-700'
}

const handleRecommendationClick = (recommendation) => {
  emit('recommendation-click', recommendation)
}

const handleStart = (recommendation) => {
  emit('start', recommendation)
}
</script>
<style scoped>
.line-clamp-1 {
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-clamp: 1;
}
.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  line-clamp: 2;
}
.fixed-title-1 { min-height: 1.5rem; }
.fixed-desc-2 { min-height: 2.5rem; }
</style>