<template>
  <div class="achievement-badge" @click="showDetails = !showDetails">
    <div class="relative group cursor-pointer">
      <div 
        class="w-16 h-16 rounded-full flex items-center justify-center shadow-lg transition-all duration-300 transform hover:scale-110"
        :class="badgeClass"
      >
        <component :is="achievement.icon" class="w-8 h-8 text-white" />
        <div v-if="achievement.unlocked" class="absolute -top-1 -right-1 w-4 h-4 bg-yellow-400 rounded-full flex items-center justify-center">
          <svg class="w-2 h-2 text-white" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
          </svg>
        </div>
      </div>
      
      <!-- Tooltip -->
      <div class="absolute bottom-full left-1/2 transform -translate-x-1/2 mb-2 hidden group-hover:block bg-gray-800 text-white text-xs rounded py-1 px-2 whitespace-nowrap z-50">
        <div class="font-semibold">{{ achievement.title }}</div>
        <div class="text-gray-300">{{ achievement.description }}</div>
        <div class="absolute top-full left-1/2 transform -translate-x-1/2 w-0 h-0 border-l-4 border-r-4 border-t-4 border-transparent border-t-gray-800"></div>
      </div>
    </div>
    
    <!-- Achievement Details Modal -->
    <div v-if="showDetails" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50" @click="showDetails = false">
      <div class="bg-white rounded-2xl p-6 max-w-md w-full mx-4" @click.stop>
        <div class="text-center">
          <div 
            class="w-20 h-20 rounded-full flex items-center justify-center mx-auto mb-4"
            :class="badgeClass"
          >
            <component :is="achievement.icon" class="w-10 h-10 text-white" />
          </div>
          <h3 class="text-xl font-bold text-gray-800 mb-2">{{ achievement.title }}</h3>
          <p class="text-gray-600 mb-4">{{ achievement.description }}</p>
          
          <div v-if="achievement.unlocked" class="bg-green-50 border border-green-200 rounded-lg p-4 mb-4">
            <div class="flex items-center gap-2 text-green-700">
              <svg class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
              </svg>
              <span class="font-semibold">Thành tích đã mở!</span>
            </div>
            <div class="text-sm text-green-600 mt-1">
              Đã mở vào {{ formatDate(achievement.unlockedDate) }}
            </div>
          </div>
          
          <div v-else class="bg-gray-50 border border-gray-200 rounded-lg p-4 mb-4">
            <div class="text-gray-600">
              <div class="font-semibold mb-1">Tiến trình: {{ achievement.progress }}%</div>
              <div class="w-full h-2 bg-gray-200 rounded-full">
                <div 
                  class="h-2 bg-gradient-to-r from-purple-400 to-blue-500 rounded-full transition-all duration-500" 
                  :style="'width:' + achievement.progress + '%'"
                ></div>
              </div>
              <div class="text-xs text-gray-500 mt-1">
                {{ achievement.currentValue }} / {{ achievement.targetValue }} {{ achievement.unit }}
              </div>
            </div>
          </div>
          
          <div v-if="achievement.reward" class="bg-yellow-50 border border-yellow-200 rounded-lg p-3">
            <div class="text-sm text-yellow-800">
              <span class="font-semibold">Phần thưởng:</span> {{ achievement.reward }}
            </div>
          </div>
        </div>
        
        <button 
          @click="showDetails = false"
          class="mt-4 w-full bg-gray-100 hover:bg-gray-200 text-gray-700 font-medium py-2 rounded-lg transition-colors"
        >
          Đóng
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'

const props = defineProps({
  achievement: {
    type: Object,
    required: true
  }
})

const showDetails = ref(false)

const badgeClass = computed(() => {
  if (props.achievement.unlocked) {
    return 'bg-gradient-to-br from-yellow-400 to-orange-500'
  } else {
    return 'bg-gradient-to-br from-gray-300 to-gray-400'
  }
})

const formatDate = (date) => {
  if (!date) return ''
  return new Date(date).toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  })
}
</script>

<style scoped>
.achievement-badge {
  @apply inline-block;
}
</style>
