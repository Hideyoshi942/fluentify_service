<template>
  <div class="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 flex items-center justify-center p-4" :key="componentKey">
    <div class="max-w-2xl w-full">
      <!-- Header -->
      <div class="text-center mb-8">
        <div class="inline-flex items-center justify-center w-16 h-16 bg-blue-600 rounded-full mb-4">
          <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
        </div>
        <h1 class="text-3xl font-bold text-gray-900 mb-2">Chào mừng bạn đến với hệ thống học tập!</h1>
        <p class="text-lg text-gray-600">Để bắt đầu hành trình học tập của bạn, hãy chọn ngôn ngữ bạn muốn học và hoàn thành bài kiểm tra trình độ bắt buộc.</p>
      </div>

      <!-- Language Selection -->
      <div class="bg-white rounded-2xl shadow-xl p-8">
        <h2 class="text-xl font-semibold text-gray-900 mb-6 text-center">Chọn ngôn ngữ bạn muốn học</h2>
        
        <div class="grid gap-6" :class="gridLayoutClass">
          <!-- Loading State -->
          <div v-if="isLoadingTestTypes && availableLanguages.length === 0" class="flex justify-center py-8 col-span-full">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
          </div>
          
          <!-- Dynamic Language Options -->
          <div 
            v-for="language in availableLanguages" 
            :key="language?.code || 'unknown'"
            class="relative p-6 border-2 rounded-xl cursor-pointer transition-all duration-200 hover:shadow-lg"
            :class="selectedLanguage === language?.code ? 'border-blue-500 bg-blue-50' : 'border-gray-200 hover:border-blue-300'"
            @click="selectLanguage(language?.code)"
          >
            <div class="flex items-center justify-center mb-4">
              <div class="w-12 h-12 rounded-full flex items-center justify-center" :class="language?.bgColor || 'bg-gray-100'">
                <span class="text-2xl">{{ language?.flag || '🌐' }}</span>
              </div>
            </div>
            <h3 class="text-lg font-semibold text-gray-900 mb-2 text-center">{{ language?.name || 'Ngôn ngữ' }}</h3>
            <p class="text-sm text-gray-600 text-center mb-4">{{ language?.description || 'Mô tả ngôn ngữ' }}</p>
            
            <!-- Test Types -->
            <div class="space-y-2">
              <div class="text-xs text-gray-500 font-medium">Các loại kiểm tra:</div>
              <div v-if="isLoadingTestTypes" class="flex justify-center">
                <div class="animate-spin rounded-full h-4 w-4 border-b-2 border-blue-600"></div>
              </div>
              <div v-else-if="getTestTypesForLanguage(language.code).length > 0" class="space-y-2">
                <div 
                  v-for="test in getTestTypesForLanguage(language.code)" 
                  :key="test.id"
                  class="p-3 bg-gray-50 rounded-lg border border-gray-200"
                >
                  <div class="flex items-center justify-between mb-2">
                    <h4 class="text-sm font-medium text-gray-900">{{ test.title }}</h4>
                    <span class="px-2 py-1 bg-blue-100 text-blue-800 rounded text-xs">
                      {{ getTestTypeLabel(test.placementType) }}
                    </span>
                  </div>
                  <div class="flex items-center justify-between text-xs text-gray-600">
                    <span>{{ test.duration }} phút</span>
                    <span>{{ test.questions?.length || 0 }} câu hỏi</span>
                  </div>
                  <div v-if="test.description" class="text-xs text-gray-500 mt-1">
                    {{ test.description }}
                  </div>
                </div>
              </div>
              <div v-else class="text-xs text-gray-400">Không có bài kiểm tra</div>
            </div>
            
            <!-- Selection Indicator -->
            <div v-if="selectedLanguage === language?.code" class="absolute top-4 right-4">
              <div class="w-6 h-6 bg-blue-500 rounded-full flex items-center justify-center">
                <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                </svg>
              </div>
            </div>
          </div>
        </div>

        <!-- Continue Button -->
        <div class="mt-8 text-center">
          <button 
            @click="startPlacementTest"
            :disabled="!selectedLanguage || isLoading"
            class="px-8 py-3 bg-blue-600 text-white font-semibold rounded-lg hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors duration-200 flex items-center justify-center mx-auto"
          >
            <svg v-if="isLoading" class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <svg v-else class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7l5 5m0 0l-5 5m5-5H6" />
            </svg>
            {{ isLoading ? 'Đang tải...' : 'Bắt đầu kiểm tra trình độ (Bắt buộc)' }}
          </button>
        </div>

        <!-- Required Notice -->
        <div class="mt-6 p-4 bg-amber-50 border border-amber-200 rounded-lg">
          <div class="flex items-center">
            <svg class="w-5 h-5 text-amber-600 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
            <p class="text-sm text-amber-800 font-medium">
              <strong>Bắt buộc:</strong> Bạn phải hoàn thành bài kiểm tra trình độ để tiếp tục sử dụng hệ thống.
            </p>
          </div>
        </div>
      </div>

      <!-- Info Section -->
      <div class="mt-8 bg-white rounded-xl shadow-lg p-6">
        <h3 class="text-lg font-semibold text-gray-900 mb-4 text-center">Tại sao cần làm kiểm tra trình độ?</h3>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="text-center">
            <div class="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-3">
              <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <h4 class="font-medium text-gray-900 mb-2">Đánh giá chính xác</h4>
            <p class="text-sm text-gray-600">Xác định trình độ hiện tại của bạn một cách chính xác</p>
          </div>
          <div class="text-center">
            <div class="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center mx-auto mb-3">
              <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
              </svg>
            </div>
            <h4 class="font-medium text-gray-900 mb-2">Học tập hiệu quả</h4>
            <p class="text-sm text-gray-600">Được gợi ý khóa học phù hợp với trình độ của bạn</p>
          </div>
          <div class="text-center">
            <div class="w-12 h-12 bg-purple-100 rounded-full flex items-center justify-center mx-auto mb-3">
              <svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
              </svg>
            </div>
            <h4 class="font-medium text-gray-900 mb-2">Theo dõi tiến độ</h4>
            <p class="text-sm text-gray-600">Theo dõi sự tiến bộ của bạn qua thời gian</p>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../stores/userStore'
import { getFirstPlacementTest, getPlacementTypeTest } from '../services/placementService'

const router = useRouter()
const userStore = useUserStore()

const selectedLanguage = ref('')
const isLoading = ref(false)
const isLoadingTestTypes = ref(false)
const allTestTypes = ref([])
const componentKey = ref(0)

// Display meta mapping by language code
const languageDisplay = {
  'ENGLISH': {
    name: 'Tiếng Anh',
    description: 'Học tiếng Anh với các khóa học từ cơ bản đến nâng cao',
    flag: '🇺🇸',
    bgColor: 'bg-blue-100'
  },
  'JAPANESE': {
    name: 'Tiếng Nhật',
    description: 'Học tiếng Nhật với hệ thống JLPT và NAT-TEST',
    flag: '🇯🇵',
    bgColor: 'bg-red-100'
  }
}

// Computed properties
const availableLanguages = computed(() => {
  const result = []
  if (!Array.isArray(allTestTypes.value)) return result
  const languagesWithTests = [...new Set(allTestTypes.value.map(t => t?.language).filter(Boolean))]
  languagesWithTests.forEach(code => {
    const disp = languageDisplay[code] || { name: code, description: 'Ngôn ngữ được hỗ trợ', flag: '🌐', bgColor: 'bg-gray-100' }
    result.push({ code, ...disp })
  })
  return result
})

// Computed property for grid layout
const gridLayoutClass = computed(() => {
  if (availableLanguages.value.length === 1) {
    return 'grid-cols-1 justify-center max-w-md mx-auto'
  } else if (availableLanguages.value.length === 2) {
    return 'grid-cols-1 md:grid-cols-2'
  } else {
    return 'grid-cols-1 md:grid-cols-2 lg:grid-cols-3'
  }
})

const selectLanguage = (language) => {
  selectedLanguage.value = language
}

// Force component re-render (for HMR issues)
const forceRerender = () => {
  componentKey.value += 1
}

// Load test types for all languages
const loadTestTypes = async () => {
  if (isLoadingTestTypes.value) return // Prevent multiple calls
  
  isLoadingTestTypes.value = true
  
  try {
    // Load all test types
    const response = await getPlacementTypeTest()
    
    if (response && response.code === 0 && response.result) {
      allTestTypes.value = response.result || []
      
      // Log available languages
      const availableLangs = [...new Set(allTestTypes.value.map(test => test?.language).filter(Boolean))]
    } else {
      allTestTypes.value = []
    }
  } catch (error) {
    allTestTypes.value = []
  } finally {
    isLoadingTestTypes.value = false
    // Force re-render to fix HMR issues
    forceRerender()
  }
}

// Get test types for a specific language
const getTestTypesForLanguage = (languageCode) => {
  if (!allTestTypes.value || !Array.isArray(allTestTypes.value)) {
    return []
  }
  return allTestTypes.value.filter(test => test && test.language === languageCode)
}

// Get test type label for display
const getTestTypeLabel = (placementType) => {
  const labels = {
    'FIRST_TEST': 'Bài kiểm tra đầu tiên',
    'IELTS': 'IELTS',
    'TOEIC': 'TOEIC',
    'JLPT': 'JLPT',
    'NAT_TEST': 'NAT-TEST'
  }
  return labels[placementType] || placementType
}

const startPlacementTest = async () => {
  if (!selectedLanguage.value) return
  
  isLoading.value = true
  
  try {
    
    // Call API to get placement test with selected language
    const response = await getFirstPlacementTest(selectedLanguage.value)
    
    
    // Store selected language and API response in localStorage for the test
    localStorage.setItem('placement_language', selectedLanguage.value)
    localStorage.setItem('placement_test_data', JSON.stringify(response))
    
    // Navigate to placement test
    router.push('/placement/test')
  } catch (error) {
    // Still navigate to test page even if API fails (will use fallback)
    localStorage.setItem('placement_language', selectedLanguage.value)
    router.push('/placement/test')
  } finally {
    isLoading.value = false
  }
}

// Load test types when component mounts
onMounted(() => {
  // Add small delay to ensure component is fully mounted
  setTimeout(() => {
    loadTestTypes()
  }, 100)
})

</script>

<style scoped>
/* Custom styles if needed */
</style>
