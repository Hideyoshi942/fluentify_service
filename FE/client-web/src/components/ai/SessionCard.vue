<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 p-6 border border-gray-100">
    <!-- Session Header -->
    <div class="flex items-start justify-between mb-4">
      <div class="flex items-center gap-3">
        <div class="w-10 h-10 rounded-lg flex items-center justify-center" :class="session.bgColor">
          <Icon :name="session.icon" icon-class="w-5 h-5" :class="session.textColor" />
        </div>
        <div>
          <h3 class="font-semibold text-gray-800">{{ session.title }}</h3>
          <p class="text-sm text-gray-500">{{ session.tool }}</p>
        </div>
      </div>
      <div class="text-right">
        <div class="text-sm text-gray-500">{{ session.date }}</div>
        <div class="text-sm text-gray-600">{{ session.duration }}</div>
      </div>
    </div>

    <!-- Progress Section -->
    <div class="mb-4">
      <div class="flex items-center justify-between mb-2">
        <span class="text-sm font-medium text-gray-700">Progress</span>
        <span class="text-sm text-gray-500">{{ session.progress }}%</span>
      </div>
      <div class="w-full bg-gray-200 rounded-full h-2">
        <div class="bg-purple-600 h-2 rounded-full transition-all duration-300" 
             :style="{ width: session.progress + '%' }"></div>
      </div>
    </div>

    <!-- Action Buttons -->
    <div class="flex gap-2">
      <button 
        @click="$emit('resume', session)"
        class="flex-1 bg-purple-600 text-white py-2 px-4 rounded-lg hover:bg-purple-700 transition-colors font-medium text-sm"
      >
        <div class="flex items-center justify-center gap-2">
          <Icon name="PlayIcon" icon-class="w-4 h-4" />
          Resume
        </div>
      </button>
      
      <button 
        @click="$emit('view', session)"
        class="px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
      >
        <Icon name="EyeIcon" icon-class="w-4 h-4" />
      </button>
    </div>
  </div>
</template>

<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
  session: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['resume', 'view'])
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
