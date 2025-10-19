<template>
  <div class="stats-grid">
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <div 
        v-for="stat in stats" 
        :key="stat.id" 
        class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20 text-center hover:shadow-xl transition-all transform hover:scale-105 cursor-pointer"
        @click="handleStatClick(stat)"
      >
        <div :class="stat.iconBg" class="w-12 h-12 rounded-xl flex items-center justify-center mx-auto mb-4">
          <Icon :name="stat.icon" :icon-class="stat.iconColor + ' w-6 h-6'" />
        </div>
        <div class="text-2xl font-bold text-gray-800 mb-1">
          <span v-if="stat.animate" class="animate-count">{{ stat.value }}</span>
          <span v-else>{{ stat.value }}</span>
        </div>
        <div class="text-sm text-gray-600">{{ stat.label }}</div>
        <div class="text-xs text-gray-500 mt-1">{{ stat.change }}</div>
        
        <!-- Progress Indicator (if applicable) -->
        <div v-if="stat.progress !== undefined" class="mt-3">
          <div class="w-full h-1 bg-gray-200 rounded-full overflow-hidden">
            <div 
              class="h-1 bg-gradient-to-r from-purple-400 to-blue-500 rounded-full transition-all duration-500" 
              :style="'width:' + stat.progress + '%'"
            />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted } from 'vue'
import Icon from '../icons/Icon.vue'

const props = defineProps({
  stats: {
    type: Array,
    required: true
  }
})

const emit = defineEmits(['stat-click'])

const handleStatClick = (stat) => {
  emit('stat-click', stat)
}

// Animate counting effect
const animateCount = (element, target, duration = 2000) => {
  const start = 0
  const increment = target / (duration / 16)
  let current = start
  
  const timer = setInterval(() => {
    current += increment
    if (current >= target) {
      current = target
      clearInterval(timer)
    }
    element.textContent = Math.floor(current).toLocaleString()
  }, 16)
}

onMounted(() => {
  // Add animation to elements with animate-count class
  const animatedElements = document.querySelectorAll('.animate-count')
  animatedElements.forEach(element => {
    const target = parseInt(element.textContent.replace(/,/g, ''))
    animateCount(element, target)
  })
})
</script>

<style scoped>
.stats-grid {
  @apply w-full;
}

.animate-count {
  @apply transition-all duration-1000;
}
</style>
