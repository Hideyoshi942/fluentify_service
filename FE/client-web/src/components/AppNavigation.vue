<template>
  <nav class="bg-white shadow-sm border-b border-gray-100 sticky top-0 z-50">
    <!-- Scroll Progress Indicator -->
    <div class="h-1 bg-gray-200">
      <div 
        class="h-full bg-teal-500 transition-all duration-300 ease-out"
        :style="{ width: scrollProgress + '%' }"
      ></div>
    </div>
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
      <div class="flex justify-between items-center h-16">
        <!-- Logo -->
        <div class="flex items-center">
          <a href="/" class="flex-shrink-0 flex items-center hover:opacity-80 transition-opacity duration-200">
            <div class="w-8 h-8 rounded-lg flex items-center justify-center mr-1">
              <img src="../assets/fluently.png" alt="Fluent Logo" class="h-6 w-6 rounded-lg shadow"></img>
            </div>
            <span class="text-2xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">Fluently</span>
          </a>
        </div>

        <!-- Navigation Links -->
        <div class="hidden md:block">
          <div class="ml-10 flex items-baseline space-x-8">
            <template v-for="link in navigationLinks" :key="link.name">
              <!-- Hash links for smooth scrolling -->
              <a 
                v-if="link.href"
                :href="link.href"
                :class="getLinkClass(link)"
                class="px-3 py-2 text-sm font-medium transition-all duration-200 cursor-pointer"
                @click.prevent="scrollToSection(link.href)"
              >
                {{ link.name }}
              </a>
              <!-- Router links for page navigation -->
              <router-link 
                v-else
                :to="link.to"
                :class="getLinkClass(link)"
                class="px-3 py-2 text-sm font-medium transition-all duration-200"
              >
                {{ link.name }}
              </router-link>
            </template>
          </div>
        </div>

        <!-- Auth Buttons -->
        <div class="flex items-center space-x-4">
          <!-- Show when not authenticated -->
          <template v-if="!isAuthenticated">
            <router-link 
              to="/login" 
              class="text-gray-600 hover:text-teal-600 font-medium text-sm transition-colors"
            >
              Đăng nhập
            </router-link>
            <router-link 
              to="/register" 
              class="bg-teal-500 hover:bg-teal-600 text-white px-6 py-2 rounded-full font-medium text-sm transition-all duration-200 transform hover:scale-105"
            >
              Bắt đầu ngay
            </router-link>
          </template>
          
          <!-- Show when authenticated -->
          <template v-else>
            <div class="relative user-menu-container">
              <button 
                @click="showUserMenu = !showUserMenu"
                class="flex items-center space-x-2 text-gray-700 hover:text-teal-600 transition-colors"
              >
                <div class="w-8 h-8 bg-gradient-to-br from-teal-400 to-teal-600 rounded-full flex items-center justify-center">
                  <span class="text-white text-sm font-medium">
                    {{ 'U' }}
                  </span>
                </div>
                <span class="text-sm font-medium">{{ 'User' }}</span>
                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M5.293 7.293a1 1 0 011.414 0L10 10.586l3.293-3.293a1 1 0 111.414 1.414l-4 4a1 1 0 01-1.414 0l-4-4a1 1 0 010-1.414z" clip-rule="evenodd" />
                </svg>
              </button>
            </div>
          </template>
        </div>

        <!-- Mobile menu button -->
        <div class="md:hidden">
          <button 
            @click="toggleMobileMenu" 
            class="text-gray-600 hover:text-gray-900"
            aria-label="Toggle mobile menu"
          >
            <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
            </svg>
          </button>
        </div>
      </div>
    </div>

    <!-- Mobile menu -->
    <div v-show="mobileMenuOpen" class="md:hidden bg-white border-t border-gray-100">
      <div class="px-2 pt-2 pb-3 space-y-1">
        <template v-for="link in navigationLinks" :key="`mobile-${link.name}`">
          <!-- Hash links for smooth scrolling -->
          <a 
            v-if="link.href"
            :href="link.href"
            :class="getMobileLinkClass(link)"
            class="block px-3 py-2 cursor-pointer transition-all duration-200"
            @click.prevent="handleMobileNavClick(link.href)"
          >
            {{ link.name }}
          </a>
          <!-- Router links for page navigation -->
          <router-link 
            v-else
            :to="link.to"
            :class="getMobileLinkClass(link)"
            class="block px-3 py-2"
            @click="closeMobileMenu"
          >
            {{ link.name }}
          </router-link>
        </template>
      </div>
    </div>
  </nav>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'

// Store and router
const router = useRouter()

// Reactive data
const mobileMenuOpen = ref(false)
const showUserMenu = ref(false)
const route = useRoute()
const currentSection = ref('home')
const scrollProgress = ref(0)

// Navigation links configuration
const navigationLinks = computed(() => [
  { 
    name: 'Trang chủ', 
    to: '#home',
    href: '#home',
    isActive: currentSection.value === 'home'
  },
  { 
    name: 'Tính năng',
    to: '#features',
    href: '#features',
    isActive: currentSection.value === 'features'
  },
  { 
    name: 'Cách hoạt động', 
    to: '#how-it-works',
    href: '#how-it-works',
    isActive: currentSection.value === 'how-it-works'
  },
  { 
    name: 'Khóa học', 
    to: '#courses',
    href: '#courses',
    isActive: currentSection.value === 'courses'
  },
  { 
    name: 'Bảng giá', 
    to: '#pricing',
    href: '#pricing',
    isActive: currentSection.value === 'pricing'
  },
  { 
    name: 'Liên hệ', 
    to: '/contact',
    href: null,
    isActive: route.path === '/contact'
  }
])

// Methods
const toggleMobileMenu = () => {
  mobileMenuOpen.value = !mobileMenuOpen.value
}

const closeMobileMenu = () => {
  mobileMenuOpen.value = false
}

const getLinkClass = (link) => {
  return link.isActive 
    ? 'text-teal-600 border-b-2 border-teal-600' 
    : 'text-gray-600 hover:text-teal-600'
}

const getMobileLinkClass = (link) => {
  return link.isActive 
    ? 'text-teal-600 bg-teal-50' 
    : 'text-gray-600 hover:text-teal-600'
}

const scrollToSection = async (hash) => {
  if (!hash) return
  
  // If we're not on the Landing page, navigate there with the hash first
  if (route.path !== '/') {
    await router.push({ path: '/', hash })
    return
  }
  
  const element = document.querySelector(hash)
  if (element) {
    // Close mobile menu if open
    mobileMenuOpen.value = false
    
    // Get header height for offset
    const header = document.querySelector('nav')
    const headerHeight = header ? header.offsetHeight : 0
    
    // Calculate target position with offset
    const elementPosition = element.offsetTop - headerHeight
    
    // Smooth scroll to element with offset
    window.scrollTo({
      top: elementPosition,
      behavior: 'smooth'
    })
    
    // Update URL hash without triggering scroll
    history.pushState(null, null, hash)
  } else {
    // If element not found (e.g., dynamic rendering), navigate by updating hash
    await router.push({ path: '/', hash })
  }
}

const handleMobileNavClick = async (hash) => {
  if (hash) {
    await scrollToSection(hash)
  }
  closeMobileMenu()
}

const updateCurrentSection = () => {
  // Only track sections on Landing page; otherwise, clear highlight
  if (route.path !== '/') {
    currentSection.value = ''
    return
  }

  const sections = ['home', 'features', 'courses', 'how-it-works', 'pricing']
  const header = document.querySelector('nav')
  const headerHeight = header ? header.offsetHeight : 0
  const scrollPosition = window.scrollY + headerHeight + 100 // Add some offset

  // Calculate scroll progress
  const documentHeight = document.documentElement.scrollHeight - window.innerHeight
  scrollProgress.value = Math.min((window.scrollY / documentHeight) * 100, 100)

  // Check if we're at the very top of the page
  if (window.scrollY < 100) {
    currentSection.value = 'home'
    return
  }

  for (const section of sections) {
    const element = document.getElementById(section)
    if (element) {
      const elementTop = element.offsetTop
      const elementBottom = elementTop + element.offsetHeight
      
      if (scrollPosition >= elementTop && scrollPosition < elementBottom) {
        currentSection.value = section
        break
      }
    }
  }
}

const handleLogout = () => {
  showUserMenu.value = false
  router.push('/login')
}

// Initialize auth on mount
onMounted(() => {
  // Close user menu when clicking outside
  document.addEventListener('click', (event) => {
    const userMenu = document.querySelector('.user-menu-container')
    if (userMenu && !userMenu.contains(event.target)) {
      showUserMenu.value = false
    }
  })
  
  // Handle initial hash on page load
  if (route.hash) {
    setTimeout(() => {
      scrollToSection(route.hash)
    }, 100)
  }
  
  // Add scroll event listener for section tracking
  window.addEventListener('scroll', updateCurrentSection)
  
  // Initial section update
  updateCurrentSection()
})

// Cleanup on unmount
onUnmounted(() => {
  window.removeEventListener('scroll', updateCurrentSection)
})
</script>
