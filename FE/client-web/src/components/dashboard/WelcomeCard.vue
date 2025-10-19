<template>
  <div class="bg-white/70 backdrop-blur-sm rounded-3xl shadow-xl p-8 border border-white/20">
    <!-- Header with Avatar and Greeting -->
    <div class="flex items-center mb-6">
      <div class="relative">
        <img 
          v-if="user.avatar && !avatarError"
          :src="user.avatar" 
          :alt="user.name"
          class="w-16 h-16 rounded-full border-4 border-white shadow-lg object-cover"
          @error="onAvatarError"
        />
        <div v-else class="w-16 h-16 rounded-full border-4 border-white shadow-lg bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center text-white text-xl font-semibold">
          {{ userInitial }}
        </div>
        <div class="absolute -bottom-1 -right-1 w-6 h-6 bg-green-500 rounded-full border-2 border-white flex items-center justify-center">
          <svg class="w-3 h-3 text-white" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
          </svg>
        </div>
      </div>
      <div class="ml-4">
        <h1 class="text-2xl md:text-3xl font-bold text-gray-800 mb-1">
          Xin chào, {{ user.name }}! 👋
        </h1>
        <p class="text-lg text-gray-600">Hôm nay bạn muốn học gì?</p>
        <div class="flex items-center mt-2">
          <div class="flex items-center text-sm text-gray-500">
            <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
            </svg>
            Trình độ {{ user.level }}
          </div>
          <div class="mx-2 text-gray-300">•</div>
          <div class="flex items-center text-sm text-gray-500">
            <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
            </svg>
            {{ user.xp.toLocaleString() }} XP
          </div>
      </div>
      </div>
    </div>
    
    <!-- Quick Search Bar -->
    <div class="mb-6">
      <div class="relative">
        <div class="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
          <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
          </svg>
      </div>
        <input
          v-model="searchQuery"
          @keyup.enter="handleSearch"
          @input="handleSearchInput"
          @focus="showSuggestions = true"
          @blur="hideSuggestions"
          type="text"
          placeholder="Tìm khóa học, bài học, từ vựng…"
          class="w-full pl-12 pr-20 py-4 border border-gray-300 rounded-2xl focus:ring-2 focus:ring-purple-500 focus:border-transparent text-gray-700 placeholder-gray-500 bg-white/80 backdrop-blur-sm text-base"
        />
        <button
          @click="handleSearch"
          class="absolute inset-y-0 right-0 pr-2 flex items-center"
        >
          <div class="bg-gradient-to-r from-purple-500 to-blue-600 hover:from-purple-600 hover:to-blue-700 text-white px-4 py-2 rounded-xl text-sm font-medium transition-all shadow-md">
            Tìm kiếm
          </div>
        </button>
        
        <!-- Search Suggestions (overlay) -->
        <transition name="fade">
          <div v-if="showSuggestions && searchSuggestions.length > 0" class="absolute z-50 left-0 right-0 top-full mt-2">
            <div class="bg-white rounded-2xl shadow-xl border border-gray-200 max-h-72 overflow-y-auto">
              <div class="p-2">
                <div
                  v-for="suggestion in searchSuggestions"
                  :key="suggestion.id"
                  @click="selectSuggestion(suggestion)"
                  class="px-4 py-3 hover:bg-gray-50 cursor-pointer rounded-xl transition-colors"
                >
                  <div class="flex items-center">
                    <div class="w-10 h-10 rounded-xl flex items-center justify-center mr-3 shadow-sm overflow-hidden bg-blue-100">
                      <img v-if="suggestion.image" :src="suggestion.image" alt="thumb" class="w-full h-full object-cover" />
                      <svg v-else class="w-5 h-5 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                      </svg>
                    </div>
                    <div class="flex-1">
                      <div class="font-semibold text-gray-900">{{ suggestion.title }}</div>
                      <div class="text-xs text-gray-500">Khóa học • {{ suggestion.category || suggestion.level || suggestion.language }}</div>
                    </div>
                    <div v-if="suggestion.category" class="text-xs text-gray-600 bg-gray-100 px-2 py-1 rounded-full">
                      {{ suggestion.category }}
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </transition>
      </div>
    </div>
    
    <!-- Quick Actions -->
    <div class="grid grid-cols-2 gap-3 mb-6">
      <button 
        @click="handleQuickAction('ai-learning')"
        class="flex items-center justify-center p-4 bg-gradient-to-r from-purple-50 to-blue-50 hover:from-purple-100 hover:to-blue-100 rounded-2xl border border-purple-200 transition-all group"
      >
        <div class="w-10 h-10 rounded-xl bg-gradient-to-r from-purple-500 to-blue-500 flex items-center justify-center mr-3 group-hover:scale-110 transition-transform">
          <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
          </svg>
        </div>
        <div class="text-left">
          <div class="font-semibold text-gray-800 text-sm">AI Learning</div>
          <div class="text-xs text-gray-500">Luyện tập với AI</div>
        </div>
      </button>
      
      <button 
        @click="handleQuickAction('courses')"
        class="flex items-center justify-center p-4 bg-gradient-to-r from-green-50 to-teal-50 hover:from-green-100 hover:to-teal-100 rounded-2xl border border-green-200 transition-all group"
      >
        <div class="w-10 h-10 rounded-xl bg-gradient-to-r from-green-500 to-teal-500 flex items-center justify-center mr-3 group-hover:scale-110 transition-transform">
          <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
          </svg>
        </div>
        <div class="text-left">
          <div class="font-semibold text-gray-800 text-sm">Khóa học</div>
          <div class="text-xs text-gray-500">Học bài mới</div>
      </div>
      </button>
    </div>
    
    <!-- CTA Button -->
    <button 
      @click="handleContinueLearning"
      class="w-full bg-gradient-to-r from-purple-500 to-blue-600 hover:from-purple-600 hover:to-blue-700 text-white font-semibold px-8 py-4 rounded-2xl shadow-lg transition-all text-lg transform hover:scale-105 active:scale-95"
    >
      <div class="flex items-center justify-center">
        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8" />
        </svg>
      {{ actionButtonText }}
      </div>
    </button>
    
    <!-- Motivational Quote -->
    <div v-if="showMotivationalQuote" class="mt-6">
      <MotivationalQuote />
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import MotivationalQuote from '../MotivationalQuote.vue'
import { getAllCoursesPublic } from '../../services/courseService'
import { GetCourseRequest } from '../../dto/requests/course/getCourseRequest'

const props = defineProps({
  user: {
    type: Object,
    required: true
  },
  subtitle: {
    type: String,
    default: 'Sẵn sàng tiếp tục hành trình ngôn ngữ của bạn?'
  },
  actionButtonText: {
    type: String,
    default: 'Khám phá ngay'
  },
  showMotivationalQuote: {
    type: Boolean,
    default: true
  }
})

const emit = defineEmits(['continue-learning', 'search', 'suggestion-select', 'quick-action', 'navigate-to'])
// Avatar fallback handling
const avatarError = ref(false)
const onAvatarError = () => { avatarError.value = true }
const userInitial = computed(() => {
  const n = (props.user?.name || '').trim()
  return n ? n.charAt(0) : 'U'
})

// Search functionality
const searchQuery = ref('')
const showSuggestions = ref(false)
const searchSuggestions = ref([])
const suggestionsDebounce = ref(null)
const isLoadingSuggestions = ref(false)

// Fetch suggestions from GET_ALL_COURSES_PUBLIC
const fetchCourseSuggestions = async (query) => {
  try {
    isLoadingSuggestions.value = true
    const request = new GetCourseRequest(query || '', 0, 8, 'createdAt')
    const resp = await getAllCoursesPublic(request)
    const list = resp?.result?.content || []
    searchSuggestions.value = list.map(course => ({
      id: course.id,
      title: course.title,
      type: 'Khóa học',
      category: course.theme,
      level: course.level,
      language: course.language,
      image: course.imageUrl,
      route: `/course/${course.id}`
    }))
  } catch (e) {
    searchSuggestions.value = []
  } finally {
    isLoadingSuggestions.value = false
  }
}

const handleSearchInput = () => {
  const q = searchQuery.value.trim()
  if (suggestionsDebounce.value) clearTimeout(suggestionsDebounce.value)
  if (q.length > 0) {
    suggestionsDebounce.value = setTimeout(async () => {
      await fetchCourseSuggestions(q)
      showSuggestions.value = true
    }, 250)
  } else {
    showSuggestions.value = false
    searchSuggestions.value = []
  }
}

const hideSuggestions = () => {
  // Delay hiding to allow click events to fire
  setTimeout(() => {
    showSuggestions.value = false
  }, 200)
}

const handleSearch = () => {
  if (searchQuery.value.trim()) {
    emit('search', searchQuery.value)
    showSuggestions.value = false
  }
}

const selectSuggestion = (suggestion) => {
  searchQuery.value = suggestion.title
  emit('suggestion-select', suggestion)
  showSuggestions.value = false
  
  // Navigate to the appropriate route
  if (suggestion.route) {
    emit('navigate-to', suggestion.route)
  }
}

const handleQuickAction = (action) => {
  emit('quick-action', action)
}

const handleContinueLearning = () => {
  emit('continue-learning')
}
</script>

<style scoped>
.fade-enter-active, .fade-leave-active {
  transition: opacity 0.2s ease;
}
.fade-enter-from, .fade-leave-to {
  opacity: 0;
}
</style>
