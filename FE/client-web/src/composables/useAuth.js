import { ref, computed } from 'vue'
import { getToken, getRole } from '../stores/localStorage'
import { validateToken } from '../utils/authUtils'

// Global state
const isAuthenticated = ref(false)
const userRole = ref(null)
const isCheckingAuth = ref(false)

export function useAuth() {
  // Computed properties
  const isUser = computed(() => userRole.value === 'USER')
  const isAdmin = computed(() => userRole.value === 'ADMIN')
  const hasToken = computed(() => !!getToken())

  // Initialize auth state
  const initAuth = async () => {
    isCheckingAuth.value = true
    
    try {
      const token = getToken()
      const role = getRole()
      
      if (token && role) {
        // Validate token
        const validationResult = await validateToken()
        if (validationResult.isValid) {
          isAuthenticated.value = true
          userRole.value = validationResult.role || role
        } else {
          // Token invalid, clear state
          isAuthenticated.value = false
          userRole.value = null
        }
      } else {
        isAuthenticated.value = false
        userRole.value = null
      }
    } catch (error) {
      console.error('Auth initialization failed:', error)
      isAuthenticated.value = false
      userRole.value = null
    } finally {
      isCheckingAuth.value = false
    }
  }

  // Check if user can access route
  const canAccess = (requiredRole) => {
    if (!isAuthenticated.value) return false
    if (!requiredRole) return true
    return userRole.value === requiredRole
  }

  // Update auth state after login
  const setAuthState = (authenticated, role) => {
    isAuthenticated.value = authenticated
    userRole.value = role
  }

  // Clear auth state
  const clearAuthState = () => {
    isAuthenticated.value = false
    userRole.value = null
  }

  return {
    // State
    isAuthenticated: computed(() => isAuthenticated.value),
    userRole: computed(() => userRole.value),
    isCheckingAuth: computed(() => isCheckingAuth.value),
    isUser,
    isAdmin,
    hasToken,
    
    // Methods
    initAuth,
    canAccess,
    setAuthState,
    clearAuthState
  }
}
