import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { getMyProfile } from '../services/userService'
import { getToken, getRole } from './localStorage'
import router from '../router'

export const useUserStore = defineStore('user', () => {
  // State
  const user = ref(null)
  const isLoading = ref(false)
  const error = ref(null)

  // Getters
  const isAuthenticated = computed(() => !!user.value && !!getToken())
  const userId = computed(() => user.value?.id || '')
  const userEmail = computed(() => user.value?.email || '')
  const userName = computed(() => user.value?.username || '')
  const userAvatar = computed(() => user.value?.avatarUrl || '')
  const userLevel = computed(() => user.value?.proficiencyLevel || '')
  const userStreak = computed(() => user.value?.learningStreak || 0)
  const userProgress = computed(() => Math.round((user.value?.aiProgressScore || 0) * 10))

  // Actions
  const fetchUserProfile = async (skipRedirect = false) => {
    if (!getToken()) {
      user.value = null
      return
    }

    isLoading.value = true
    error.value = null

    try {
      const response = await getMyProfile()
      
      if (response.code === 0 && response.result) {
        const apiData = response.result
        
        // Create clean user object with proper defaults
        user.value = {
          id: apiData.id || apiData.accountId || '', // Support both id and accountId fields
          email: apiData.email || '',
          username: apiData.username || '',
          gender: apiData.gender || '',
          birthday: apiData.birthday || '',
          country: apiData.country || '',
          nativeLanguage: apiData.nativeLanguage || '',
          targetLanguage: apiData.targetLanguage || '',
          proficiencyLevel: apiData.proficiencyLevel || '',
          learningGoal: apiData.learningGoal || '',
          totalLearningHours: apiData.totalLearningHours || 0,
          aiProgressScore: apiData.aiProgressScore || 0,
          learningStreak: apiData.learningStreak || 0,
          avatarUrl: apiData.avatarUrl || '',
          createdAt: apiData.createdAt || '',
          firstPlacementDone: apiData.firstPlacementDone || false
        }
        
        console.log('User profile loaded:', user.value)
        
        // Check if user needs placement test (only for USER role and not when skipRedirect is true)
        if (!skipRedirect) {
          const userRole = getRole()
          if (userRole === 'USER' && user.value.firstPlacementDone === false) {
          }
        }
      } else {
        console.warn('Failed to load user profile:', response)
        error.value = 'Failed to load user profile'
      }
    } catch (err) {
      console.error('Error fetching user profile:', err)
      error.value = 'Error loading user profile'
    } finally {
      isLoading.value = false
    }
  }

  const updateUserProfile = (newProfileData) => {
    if (user.value) {
      user.value = { ...user.value, ...newProfileData }
    }
  }

  const clearUser = () => {
    user.value = null
    error.value = null
    isLoading.value = false
  }

  const initializeUser = async () => {
    if (getToken() && !user.value) {
      await fetchUserProfile()
    }
  }

  return {
    // State
    user,
    isLoading,
    error,
    
    // Getters
    isAuthenticated,
    userId,
    userEmail,
    userName,
    userAvatar,
    userLevel,
    userStreak,
    userProgress,
    
    // Actions
    fetchUserProfile,
    updateUserProfile,
    clearUser,
    initializeUser
  }
})
