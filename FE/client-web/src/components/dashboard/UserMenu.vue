<template>
  <div class="relative group user-menu-container">
    <!-- Avatar or Name Initial -->
    <div 
      v-if="user.avatar"
      class="w-9 h-9 rounded-full border-2 border-purple-400 shadow cursor-pointer hover:border-purple-500 transition-colors overflow-hidden"
      @click="toggleMenu"
    >
      <img 
        :src="user.avatar" 
        :alt="user.name" 
        class="w-full h-full object-cover"
      />
    </div>
    <div 
      v-else
      class="w-9 h-9 rounded-full border-2 border-teal-400 shadow cursor-pointer hover:border-teal-500 transition-colors bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center"
      @click="toggleMenu"
    >
      <span class="text-white text-sm font-medium">{{ getUserInitial() }}</span>
    </div>
    
    <!-- Dropdown Menu -->
    <div 
      v-if="isOpen"
      class="absolute top-full -left-[180px] mt-2 bg-white shadow-lg rounded-lg p-4 min-w-[220px] border border-gray-100 z-50"
    >
      <!-- User Info -->
      <div class="flex items-center gap-3 pb-3 border-b border-gray-100">
        <div>
          <div class="text-sm font-semibold text-gray-800">{{ user.name }}</div>
          <div class="text-xs text-gray-500">{{ user.level }} • {{ user.xp }} XP</div>
        </div>
      </div>
      
      <!-- Menu Items -->
      <div class="py-2">
        <button 
          v-for="item in menuItems" 
          :key="item.id"
          @click="handleMenuClick(item)"
          class="w-full text-left px-3 py-2 text-sm text-gray-700 hover:bg-gray-50 rounded-md transition-colors flex items-center gap-2"
        >
          <Icon :name="item.icon" icon-class="w-4 h-4" />
          {{ item.label }}
        </button>
      </div>
      
      <!-- Divider -->
      <div class="border-t border-gray-100 my-2"></div>
      
      <!-- Logout -->
      <button 
        @click="handleLogout"
        class="w-full text-left px-3 py-2 text-sm text-red-600 hover:bg-red-50 rounded-md transition-colors flex items-center gap-2"
      >
        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
        </svg>
        Đăng xuất
      </button>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '../icons/Icon.vue'
import { logOut } from '../../services/authenticationService'
import { LogoutRequest } from '../../dto/requests/auth/logoutRequest'

const router = useRouter()

const props = defineProps({
  user: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['logout', 'menu-click'])

const isOpen = ref(false)

const getUserInitial = () => {
  if (!props.user.name) return 'U'
  return props.user.name.charAt(0)
}

const menuItems = [
  {
    id: 'profile',
    label: 'Cài đặt hồ sơ',
    icon: 'UserIcon',
    action: 'profile'
  },
  {
    id: 'help',
    label: 'Trợ giúp & Hỗ trợ',
    icon: 'QuestionMarkCircleIcon',
    action: 'help'
  }
]

// Debounce toggle to prevent multiple rapid clicks
let toggleTimeout = null
const toggleMenu = () => {
  if (toggleTimeout) {
    clearTimeout(toggleTimeout)
  }
  
  toggleTimeout = setTimeout(() => {
    console.log('Toggle menu clicked, current state:', isOpen.value)
    isOpen.value = !isOpen.value
  }, 50) // 50ms debounce
}

const handleMenuClick = async (item) => {
  console.log('Menu item clicked:', item)
  emit('menu-click', item)
  isOpen.value = false
  
  // Handle navigation for specific menu items
  try {
    if (item.action === 'profile') {
      await router.push('/profile')
    } else if (item.action === 'help') {
      await router.push('/help')
    }
  } catch (error) {
    // Fallback: try to navigate to home if profile navigation fails
    if (item.action === 'profile') {
      try {
        await router.push('/home')
      } catch (fallbackError) {
        console.error('Fallback navigation also failed:', fallbackError)
      }
    }
  }
}

const handleLogout = async () => {
  try {
    const request = new LogoutRequest()
    await logOut(request)
    emit('logout')
  } catch (error) {
    // Even if API fails, the service already attempts local logout and redirect
    emit('logout')
  } finally {
    isOpen.value = false
  }
}

// Close menu when clicking outside
const handleClickOutside = (event) => {
  // Only close if clicking outside the entire UserMenu component
  const userMenuElement = event.target.closest('.user-menu-container')
  if (!userMenuElement) {
    isOpen.value = false
  }
}

onMounted(() => {
  // Use a small delay to avoid conflicts with other click handlers
  setTimeout(() => {
    document.addEventListener('click', handleClickOutside, { capture: true })
  }, 100)
})

onUnmounted(() => {
  document.removeEventListener('click', handleClickOutside, { capture: true })
  if (toggleTimeout) {
    clearTimeout(toggleTimeout)
  }
})
</script>