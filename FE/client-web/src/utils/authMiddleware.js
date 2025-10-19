import { getToken, getRole } from '../stores/localStorage'
import { validateToken } from './authUtils'
import { useAuth } from '../composables/useAuth'

/**
 * Middleware để kiểm tra và khởi tạo authentication state
 * Nên được gọi khi ứng dụng khởi động
 */
export const initAuthMiddleware = async () => {
  const { initAuth } = useAuth()
  
  try {
    await initAuth()
    console.log('Auth middleware initialized successfully')
  } catch (error) {
    console.error('Auth middleware initialization failed:', error)
  }
}

/**
 * Kiểm tra token validity và redirect nếu cần
 * @param {string} currentPath - Đường dẫn hiện tại
 * @returns {Promise<boolean>} - true nếu có thể tiếp tục, false nếu cần redirect
 */
export const checkAuthAndRedirect = async (currentPath) => {
  const token = getToken()
  const role = getRole()
  
  // Nếu không có token, không cần kiểm tra
  if (!token) {
    return true
  }
  
  try {
    const isValid = await validateToken()
    
    if (!isValid) {
      // Token không hợp lệ, clear localStorage và redirect
      localStorage.removeItem('access_token')
      localStorage.removeItem('role')
      
      // Redirect về login với redirect path
      window.location.href = `/login?redirect=${encodeURIComponent(currentPath)}`
      return false
    }
    
    return true
  } catch (error) {
    console.error('Auth check failed:', error)
    return false
  }
}

/**
 * Kiểm tra quyền truy cập dựa trên role
 * @param {string} requiredRole - Role yêu cầu
 * @param {string} currentPath - Đường dẫn hiện tại
 * @returns {boolean} - true nếu có quyền, false nếu không
 */
export const checkRoleAccess = (requiredRole, currentPath) => {
  const userRole = getRole()
  
  if (!userRole) {
    return false
  }
  
  if (userRole !== requiredRole) {
    // Redirect đến error page với thông tin phù hợp
    let errorType = 'forbidden'
    
    if (requiredRole === 'ADMIN' && userRole === 'USER') {
      errorType = 'admin_only'
    } else if (requiredRole === 'USER' && userRole === 'ADMIN') {
      errorType = 'user_only'
    }
    
    window.location.href = `/error?type=${errorType}&code=403`
    return false
  }
  
  return true
}
