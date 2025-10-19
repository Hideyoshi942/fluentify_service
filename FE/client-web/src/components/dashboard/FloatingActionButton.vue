<template>
  <div class="floating-action-button">
    <!-- Main FAB -->
    <button 
      @click="toggleMenu"
      class="fixed bottom-6 right-6 w-14 h-14 bg-gradient-to-r from-purple-500 to-blue-600 text-white rounded-full shadow-lg hover:shadow-xl transition-all duration-300 transform hover:scale-110 z-40 flex items-center justify-center"
    >
      <svg 
        class="w-6 h-6 transition-transform duration-300" 
        :class="{ 'rotate-45': isOpen }"
        fill="none" 
        stroke="currentColor" 
        viewBox="0 0 24 24"
      >
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
      </svg>
    </button>
    
    <!-- Action Buttons -->
    <TransitionGroup
      name="fab-action"
      tag="div"
      class="fixed bottom-6 right-6 z-30"
    >
      <button
        v-for="(action, index) in visibleActions"
        :key="action.id"
        @click="handleAction(action)"
        class="absolute w-12 h-12 bg-white text-gray-700 rounded-full shadow-lg hover:shadow-xl transition-all duration-300 transform hover:scale-110 flex items-center justify-center border border-gray-200"
        :style="getActionStyle(index)"
        :title="action.label"
      >
                 <Icon :name="action.icon" icon-class="w-5 h-5" />
      </button>
    </TransitionGroup>
    
    <!-- Backdrop -->
    <div 
      v-if="isOpen"
      @click="closeMenu"
      class="fixed inset-0 bg-black bg-opacity-20 z-20"
    />
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import Icon from '../icons/Icon.vue'

const props = defineProps({
  actions: {
    type: Array,
    default: () => [
      {
        id: 'ai-chat',
        label: 'Trò chuyện AI',
        icon: 'ChatIcon',
        color: 'text-blue-600'
      },
      {
        id: 'quick-lesson',
        label: 'Bài học nhanh',
        icon: 'BookOpenIcon',
        color: 'text-green-600'
      },
      {
        id: 'practice',
        label: 'Luyện tập',
        icon: 'MicrophoneIcon',
        color: 'text-purple-600'
      },
      {
        id: 'progress',
        label: 'Xem tiến trình',
        icon: 'ChartBarIcon',
        color: 'text-orange-600'
      }
    ]
  },
  openChatOnPrimary: {
    type: Boolean,
    default: false
  }
})

const emit = defineEmits(['action-click'])

const isOpen = ref(false)

const visibleActions = computed(() => {
  return isOpen.value ? props.actions : []
})

const toggleMenu = () => {
  if (props.openChatOnPrimary) {
    emit('action-click', { id: 'ai-chat', label: 'Trò chuyện AI' })
    return
  }
  isOpen.value = !isOpen.value
}

const closeMenu = () => {
  isOpen.value = false
}

const handleAction = (action) => {
  emit('action-click', action)
  closeMenu()
}

const getActionStyle = (index) => {
  const angle = (index * 90) - 45 // Distribute actions in a circle
  const radius = 80 // Distance from center
  const x = Math.cos(angle * Math.PI / 180) * radius
  const y = Math.sin(angle * Math.PI / 180) * radius
  
  return {
    transform: `translate(${x}px, ${y}px)`,
    transitionDelay: `${index * 100}ms`
  }
}
</script>

<style scoped>
.fab-action-enter-active,
.fab-action-leave-active {
  transition: all 0.3s ease;
}

.fab-action-enter-from {
  opacity: 0;
  transform: scale(0) translate(0, 0);
}

.fab-action-leave-to {
  opacity: 0;
  transform: scale(0) translate(0, 0);
}


</style>
