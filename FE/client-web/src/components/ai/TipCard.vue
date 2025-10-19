<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 p-6 border border-gray-100">
    <!-- Tip Header -->
    <div class="flex items-start gap-4 mb-4">
      <div class="w-12 h-12 rounded-lg flex items-center justify-center" :class="tip.bgColor">
        <Icon :name="tip.icon" icon-class="w-6 h-6" :class="tip.textColor" />
      </div>
      <div class="flex-1">
        <h3 class="text-lg font-semibold text-gray-800 mb-2">{{ tip.title }}</h3>
        <p class="text-sm text-gray-600 leading-relaxed">{{ tip.description }}</p>
      </div>
    </div>

    <!-- Tip Actions -->
    <div class="flex items-center justify-between pt-4 border-t border-gray-100">
      <div class="flex items-center gap-2 text-sm text-gray-500">
        <Icon name="LightBulbIcon" icon-class="w-4 h-4" />
        <span>AI Tip</span>
      </div>
      <button class="text-purple-600 hover:text-purple-700 text-sm font-medium transition-colors">
        Learn More
      </button>
    </div>
  </div>
</template>

<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
  tip: {
    type: Object,
    required: true
  }
})
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
