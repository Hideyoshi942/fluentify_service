<template>
  <div class="progress-chart">
    <div class="flex items-center justify-between mb-2">
      <span class="text-sm font-medium text-gray-700">{{ label }}</span>
      <span class="text-sm text-purple-600 font-semibold">{{ percentage }}%</span>
    </div>
    <div class="w-full h-3 bg-gray-200 rounded-full overflow-hidden">
      <div 
        class="h-3 bg-gradient-to-r from-purple-400 to-blue-500 rounded-full transition-all duration-1000 ease-out" 
        :style="'width:' + percentage + '%'"
        :class="animate ? 'animate-pulse' : ''"
      />
    </div>
    <div v-if="showDetails" class="text-xs text-gray-500 mt-1">
      {{ currentValue }} / {{ totalValue }} {{ unit }}
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  label: {
    type: String,
    required: true
  },
  currentValue: {
    type: Number,
    required: true
  },
  totalValue: {
    type: Number,
    required: true
  },
  unit: {
    type: String,
    default: 'XP'
  },
  showDetails: {
    type: Boolean,
    default: true
  },
  animate: {
    type: Boolean,
    default: false
  }
})

const percentage = computed(() => {
  const progress = (props.currentValue / props.totalValue) * 100
  return Math.min(Math.round(progress), 100)
})
</script>

<style scoped>
.progress-chart {
  @apply w-full;
}
</style>
