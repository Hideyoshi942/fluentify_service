<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-md transition-all duration-200 p-6 border border-gray-100">
    <!-- Test Header -->
    <div class="flex items-start justify-between mb-4">
      <div class="flex items-center gap-3">
        <div class="w-10 h-10 rounded-lg flex items-center justify-center" :class="test.bgColor">
          <Icon :name="test.icon" icon-class="w-5 h-5" :class="test.textColor" />
        </div>
        <div>
          <h3 class="font-semibold text-gray-800">{{ test.name }}</h3>
          <p class="text-sm text-gray-500">{{ test.difficulty }} Level</p>
        </div>
      </div>
    </div>

    <!-- Test Details -->
    <div class="mb-4">
      <div class="grid grid-cols-2 gap-4">
        <div class="text-center p-3 bg-gray-50 rounded-lg">
          <div class="text-lg font-bold text-gray-800">{{ test.duration }}</div>
          <div class="text-xs text-gray-500">Duration</div>
        </div>
        <div class="text-center p-3 bg-gray-50 rounded-lg">
          <div class="text-lg font-bold text-gray-800">{{ test.questions }}</div>
          <div class="text-xs text-gray-500">Questions</div>
        </div>
      </div>
    </div>

    <!-- Action Button -->
    <button 
      @click="$emit('start', test)"
      class="w-full bg-purple-600 text-white py-3 px-4 rounded-lg hover:bg-purple-700 transition-colors font-medium text-sm"
    >
      <div class="flex items-center justify-center gap-2">
        <Icon name="PlayIcon" icon-class="w-4 h-4" />
        Start Test
      </div>
    </button>
  </div>
</template>

<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
  test: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['start'])
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
