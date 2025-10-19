<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 p-6 border border-gray-100">
    <!-- Result Header -->
    <div class="flex items-start justify-between mb-4">
      <div class="flex items-center gap-3">
        <div class="w-10 h-10 rounded-lg flex items-center justify-center" :class="result.bgColor">
          <Icon :name="result.icon" icon-class="w-5 h-5" :class="result.textColor" />
        </div>
        <div>
          <h3 class="font-semibold text-gray-800">{{ result.examName }}</h3>
          <p class="text-sm text-gray-500">{{ result.date }}</p>
        </div>
      </div>
      <div class="text-right">
        <div class="text-2xl font-bold text-gray-800">{{ result.score }}</div>
        <div class="text-sm text-gray-500">{{ result.band }}</div>
      </div>
    </div>

    <!-- Section Scores -->
    <div class="mb-4">
      <h4 class="text-sm font-semibold text-gray-700 mb-3">Section Scores</h4>
      <div class="space-y-2">
        <div v-for="(score, section) in result.sections" :key="section" 
             class="flex items-center justify-between">
          <span class="text-sm text-gray-600 capitalize">{{ section }}</span>
          <span class="text-sm font-semibold text-gray-800">{{ score }}</span>
        </div>
      </div>
    </div>

    <!-- Action Buttons -->
    <div class="flex gap-2">
      <button 
        @click="$emit('view', result)"
        class="flex-1 bg-purple-600 text-white py-2 px-4 rounded-lg hover:bg-purple-700 transition-colors font-medium text-sm"
      >
        <div class="flex items-center justify-center gap-2">
          <Icon name="EyeIcon" icon-class="w-4 h-4" />
          View Details
        </div>
      </button>
      
      <button 
        @click="$emit('retake', result)"
        class="px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
      >
        <Icon name="ArrowPathIcon" icon-class="w-4 h-4" />
      </button>
    </div>
  </div>
</template>

<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
  result: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['view', 'retake'])
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
