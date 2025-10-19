<template>
  <div class="quick-stats">
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
      <div 
        v-for="stat in stats" 
        :key="stat.id" 
        class="bg-gradient-to-br rounded-2xl p-4 transform hover:scale-105 transition-all duration-300 cursor-pointer"
        :class="stat.gradient"
        @click="handleStatClick(stat)"
      >
        <div class="flex items-center gap-3">
          <div :class="stat.iconBg" class="w-12 h-12 rounded-xl flex items-center justify-center">
            <component :is="stat.icon" :class="stat.iconColor" class="w-6 h-6" />
          </div>
          <div>
            <div class="text-2xl font-bold text-white mb-1">
              <span v-if="stat.animate" class="animate-count">{{ stat.value }}</span>
              <span v-else>{{ stat.value }}</span>
            </div>
            <div class="text-sm text-white/80">{{ stat.label }}</div>
          </div>
        </div>
        <div v-if="stat.change" class="mt-2 text-xs text-white/70">
          {{ stat.change }}
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'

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
.quick-stats {
  @apply w-full;
}

.animate-count {
  @apply transition-all duration-1000;
}

/* Gradient classes */
.from-blue-50.to-blue-100 {
  background: linear-gradient(135deg, #eff6ff 0%, #dbeafe 100%);
}

.from-green-50.to-green-100 {
  background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
}

.from-purple-50.to-purple-100 {
  background: linear-gradient(135deg, #faf5ff 0%, #f3e8ff 100%);
}

.from-orange-50.to-orange-100 {
  background: linear-gradient(135deg, #fff7ed 0%, #fed7aa 100%);
}

.from-red-50.to-red-100 {
  background: linear-gradient(135deg, #fef2f2 0%, #fecaca 100%);
}

.from-yellow-50.to-yellow-100 {
  background: linear-gradient(135deg, #fefce8 0%, #fef3c7 100%);
}
</style>
