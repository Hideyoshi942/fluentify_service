<template>
  <div class="achievements-grid">
    <div class="flex items-center justify-between mb-6">
      <h2 class="text-2xl font-bold text-gray-800">{{ title }}</h2>
      <span class="text-sm text-gray-500">
        {{ achievements.filter(a => a.unlocked).length }}/{{ achievements.length }} đã mở
      </span>
    </div>
    
    <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20">
      <div class="flex flex-wrap gap-4 justify-center">
        <AchievementBadge 
          v-for="achievement in achievements" 
          :key="achievement.id" 
          :achievement="achievement"
          @click="handleAchievementClick(achievement)"
        />
      </div>
      
      <!-- Empty State -->
      <div v-if="achievements.length === 0" class="text-center py-8">
        <div class="w-16 h-16 bg-gray-100 rounded-full flex items-center justify-center mx-auto mb-4">
          <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z" />
          </svg>
        </div>
        <p class="text-gray-500">{{ emptyStateText }}</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import AchievementBadge from '../AchievementBadge.vue'

const props = defineProps({
  title: {
    type: String,
    default: 'Thành tích của bạn'
  },
  achievements: {
    type: Array,
    default: () => []
  },
  emptyStateText: {
    type: String,
    default: 'Không có thành tích nào. Bắt đầu học để mở chúng!'
  }
})

const emit = defineEmits(['achievement-click'])

const handleAchievementClick = (achievement) => {
  emit('achievement-click', achievement)
}
</script>
