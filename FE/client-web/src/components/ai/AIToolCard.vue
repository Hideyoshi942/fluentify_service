<template>
  <div class="bg-white rounded-lg shadow-sm hover:shadow-lg transition-all duration-300 overflow-hidden border border-gray-100">
    <!-- Tool Header -->
    <div class="relative">
      <div class="bg-gradient-to-r p-6" :class="tool.gradient">
        <div class="flex items-center justify-between">
          <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-lg bg-white bg-opacity-20 flex items-center justify-center">
              <Icon :name="tool.icon" icon-class="w-6 h-6 text-white" />
            </div>
            <div>
              <h3 class="text-xl font-bold text-white">{{ tool.name }}</h3>
              <p class="text-white text-opacity-90 text-sm">{{ tool.description }}</p>
            </div>
          </div>
          <div class="text-right">
            <div class="text-white text-opacity-90 text-sm">Progress</div>
            <div class="text-2xl font-bold text-white">{{ tool.progress }}%</div>
          </div>
        </div>
      </div>
      
      <!-- Progress Bar -->
      <div class="absolute bottom-0 left-0 right-0 h-1 bg-white bg-opacity-20">
        <div class="h-full bg-white transition-all duration-300" :style="{ width: tool.progress + '%' }"></div>
      </div>
    </div>

    <!-- Tool Content -->
    <div class="p-6">
      <!-- Features List -->
      <div class="mb-6">
        <h4 class="text-sm font-semibold text-gray-700 mb-3">Key Features</h4>
        <div class="space-y-2">
          <div v-for="feature in tool.features" :key="feature" class="flex items-center gap-2">
            <div class="w-1.5 h-1.5 rounded-full bg-purple-500"></div>
            <span class="text-sm text-gray-600">{{ feature }}</span>
          </div>
        </div>
      </div>

      <!-- Stats -->
      <div class="flex items-center justify-between mb-6 p-4 bg-gray-50 rounded-lg">
        <div class="text-center">
          <div class="text-lg font-bold text-gray-800">{{ tool.sessions }}</div>
          <div class="text-xs text-gray-500">Sessions</div>
        </div>
        <div class="text-center">
          <div class="text-lg font-bold text-gray-800">{{ tool.progress }}%</div>
          <div class="text-xs text-gray-500">Complete</div>
        </div>
        <div class="text-center">
          <div class="text-sm text-gray-600">{{ tool.lastUsed }}</div>
          <div class="text-xs text-gray-500">Last Used</div>
        </div>
      </div>

      <!-- Action Buttons -->
      <div class="flex gap-3">
        <button 
          @click="$emit('start', tool)"
          class="flex-1 bg-purple-600 text-white py-3 px-4 rounded-lg hover:bg-purple-700 transition-colors font-medium text-sm"
        >
          <div class="flex items-center justify-center gap-2">
            <Icon name="PlayIcon" icon-class="w-4 h-4" />
            Start New
          </div>
        </button>
        
        <button 
          v-if="tool.progress > 0"
          @click="$emit('continue', tool)"
          class="flex-1 border border-purple-600 text-purple-600 py-3 px-4 rounded-lg hover:bg-purple-50 transition-colors font-medium text-sm"
        >
          <div class="flex items-center justify-center gap-2">
            <Icon name="ArrowRightIcon" icon-class="w-4 h-4" />
            Continue
          </div>
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
  tool: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['start', 'continue'])
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
