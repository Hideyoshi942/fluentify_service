<template>
  <Transition
    enter-active-class="transform ease-out duration-300 transition"
    enter-from-class="translate-y-2 opacity-0 sm:translate-y-0 sm:translate-x-2"
    enter-to-class="translate-y-0 opacity-100 sm:translate-x-0"
    leave-active-class="transition ease-in duration-100"
    leave-from-class="opacity-100"
    leave-to-class="opacity-0"
  >
    <div
      v-if="show"
      class="fixed top-4 right-4 z-50 max-w-sm w-full bg-white shadow-lg rounded-lg pointer-events-auto ring-1 ring-black ring-opacity-5 overflow-hidden"
    >
      <div class="p-4">
        <div class="flex items-start">
          <div class="flex-shrink-0">
            <component
              :is="iconComponent"
              :class="iconClass"
              class="h-6 w-6"
              aria-hidden="true"
            />
          </div>
          <div class="ml-3 w-0 flex-1 pt-0.5">
            <p class="text-sm font-medium text-gray-900">
              {{ title }}
            </p>
            <p v-if="message" class="mt-1 text-sm text-gray-500">
              {{ message }}
            </p>
          </div>
          <div class="ml-4 flex-shrink-0 flex">
            <button
              @click="close"
              class="bg-white rounded-md inline-flex text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500"
            >
              <span class="sr-only">Đóng</span>
              <svg class="h-5 w-5" viewBox="0 0 20 20" fill="currentColor">
                <path
                  fill-rule="evenodd"
                  d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z"
                  clip-rule="evenodd"
                />
              </svg>
            </button>
          </div>
        </div>
      </div>
      
      <!-- Progress Bar -->
      <div v-if="duration > 0" class="h-1 bg-gray-200">
        <div 
          class="h-full transition-all duration-100 ease-linear"
          :class="progressBarClass"
          :style="{ width: progressWidth + '%' }"
        ></div>
      </div>
    </div>
  </Transition>
</template>

<script setup>
import { computed, ref, onMounted, onUnmounted, watch } from 'vue'

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  },
  type: {
    type: String,
    default: 'info',
    validator: (value) => ['success', 'error', 'warning', 'info'].includes(value)
  },
  title: {
    type: String,
    required: true
  },
  message: {
    type: String,
    default: ''
  },
  duration: {
    type: Number,
    default: 5000
  }
})

const emit = defineEmits(['close'])

const progressWidth = ref(100)
let progressInterval = null

// Listen for custom toast events
const handleShowToast = (event) => {
  const { title, message, type, duration, showProgress } = event.detail
  
  // Update props (this would need to be handled by parent component)
  // For now, we'll emit an event to the parent
  emit('show-toast', { title, message, type, duration, showProgress })
}

const handleCloseToast = () => {
  close()
}

const iconComponent = computed(() => {
  const icons = {
    success: 'CheckCircleIcon',
    error: 'XCircleIcon',
    warning: 'ExclamationTriangleIcon',
    info: 'InformationCircleIcon'
  }
  return icons[props.type] || 'InformationCircleIcon'
})

const iconClass = computed(() => {
  const classes = {
    success: 'text-green-400',
    error: 'text-red-400',
    warning: 'text-yellow-400',
    info: 'text-blue-400'
  }
  return classes[props.type] || 'text-blue-400'
})

const progressBarClass = computed(() => {
  const classes = {
    success: 'bg-green-500',
    error: 'bg-red-500',
    warning: 'bg-yellow-500',
    info: 'bg-blue-500'
  }
  return classes[props.type] || 'bg-blue-500'
})

const close = () => {
  emit('close')
}

const startProgress = () => {
  if (props.duration <= 0) return
  
  const startTime = Date.now()
  const endTime = startTime + props.duration
  
  progressInterval = setInterval(() => {
    const currentTime = Date.now()
    const elapsed = currentTime - startTime
    const remaining = Math.max(0, endTime - currentTime)
    
    progressWidth.value = (remaining / props.duration) * 100
    
    if (remaining <= 0) {
      clearInterval(progressInterval)
      close()
    }
  }, 50) // Update every 50ms for smooth animation
}

const stopProgress = () => {
  if (progressInterval) {
    clearInterval(progressInterval)
    progressInterval = null
  }
}

onMounted(() => {
  if (props.show && props.duration > 0) {
    startProgress()
  }
  
  // Add event listeners
  document.addEventListener('show-toast', handleShowToast)
  document.addEventListener('close-toast', handleCloseToast)
})

onUnmounted(() => {
  stopProgress()
  
  // Remove event listeners
  document.removeEventListener('show-toast', handleShowToast)
  document.removeEventListener('close-toast', handleCloseToast)
})

// Watch for show prop changes
watch(() => props.show, (newVal) => {
  if (newVal && props.duration > 0) {
    progressWidth.value = 100
    startProgress()
  } else {
    stopProgress()
  }
})

// Auto-close after duration (fallback)
if (props.duration > 0) {
  setTimeout(() => {
    if (props.show) {
      close()
    }
  }, props.duration)
}
</script>

<style scoped>
/* Custom icon components */
.CheckCircleIcon {
  @apply h-6 w-6;
}
.XCircleIcon {
  @apply h-6 w-6;
}
.ExclamationTriangleIcon {
  @apply h-6 w-6;
}
.InformationCircleIcon {
  @apply h-6 w-6;
}
</style>
