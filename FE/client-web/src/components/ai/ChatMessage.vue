<template>
  <div class="space-y-4">
    <!-- AI Message -->
    <div v-if="message.type === 'ai'" class="flex items-start gap-3">
      <div class="w-8 h-8 rounded-full flex-shrink-0 overflow-hidden border border-gray-200 bg-white">
        <img 
          :src="aiAvatar || defaultAiAvatar"
          alt="AI"
          class="w-full h-full object-cover"
          @error="$event.target.src = defaultAiAvatar"
        />
      </div>
      <div class="bg-blue-50 rounded-lg p-3 max-w-xs" :class="message.error ? 'border border-red-200' : ''">
        <div class="text-sm text-gray-800 whitespace-pre-wrap" v-html="formattedContent"></div>
        <!-- Streaming indicator -->
        <div v-if="message.streaming" class="flex items-center mt-2">
          <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse mr-1"></div>
          <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse mr-1" style="animation-delay: 0.2s"></div>
          <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse" style="animation-delay: 0.4s"></div>
        </div>
        <!-- Timestamp -->
        <div class="text-xs text-gray-500 mt-2">
          {{ formatTime(message.timestamp) }}
        </div>
      </div>
    </div>
    
    <!-- User Message -->
    <div v-else class="flex items-start gap-3 justify-end">
      <div class="bg-purple-600 rounded-lg p-3 max-w-xs">
        <p class="text-sm text-white whitespace-pre-wrap">{{ message.content }}</p>
        <!-- Timestamp -->
        <div class="text-xs text-purple-200 mt-2 text-right">
          {{ formatTime(message.timestamp) }}
        </div>
      </div>
      <div class="w-8 h-8 bg-purple-100 rounded-full flex items-center justify-center flex-shrink-0 overflow-hidden">
        <img 
          v-if="userAvatar"
          :src="userAvatar" 
          :alt="userName"
          class="w-full h-full object-cover"
          @error="$event.target.style.display='none'"
        />
        <Icon 
          v-else
          name="UserIcon" 
          icon-class="w-4 h-4 text-purple-600" 
        />
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import aiDefault from '../../assets/fluently.png'
import Icon from '../icons/Icon.vue'

const props = defineProps({
  message: {
    type: Object,
    required: true
  },
  aiAvatar: {
    type: String,
    default: ''
  },
  userAvatar: {
    type: String,
    default: ''
  },
  userName: {
    type: String,
    default: 'User'
  }
})

// Format message content (basic markdown to HTML)
const formattedContent = computed(() => {
  return props.message.content
    .replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>')
    .replace(/\*(.*?)\*/g, '<em>$1</em>')
    .replace(/`(.*?)`/g, '<code class="bg-gray-200 px-1 rounded">$1</code>')
    .replace(/\n/g, '<br>')
})

// Format timestamp
const formatTime = (timestamp) => {
  if (!timestamp) return ''
  const date = new Date(timestamp)
  return date.toLocaleTimeString('vi-VN', { 
    hour: '2-digit', 
    minute: '2-digit' 
  })
}

const defaultAiAvatar = aiDefault
</script>

<style scoped>
/* Custom styling for code blocks */
:deep(code) {
  font-family: 'Courier New', monospace;
  font-size: 0.875rem;
}

/* Smooth animations */
.animate-pulse {
  animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
}

@keyframes pulse {
  0%, 100% {
    opacity: 1;
  }
  50% {
    opacity: .5;
  }
}
</style>
