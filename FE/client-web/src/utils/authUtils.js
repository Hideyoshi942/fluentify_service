import { removeToken, removeRole, getToken, getRole } from "../stores/localStorage";
import router from "../router";
import { introspect, refreshToken } from "../services/authenticationService";

// Biến để tránh redirect nhiều lần
let isRedirectingToLogin = false;
let isCheckingToken = false;

// Cache cho token validation để tránh gọi API liên tục
let tokenValidationCache = {
  token: null,
  isValid: false,
  role: null,
  timestamp: 0,
  cacheDuration: 30000 // 30 giây
};

/**
 * Xử lý logout và redirect về trang đăng nhập
 * @param {boolean} forceRedirect - Bắt buộc redirect ngay cả khi đang redirect
 */
export const handleLogoutAndRedirect = (forceRedirect = false) => {
  if (isRedirectingToLogin && !forceRedirect) return;
  
  isRedirectingToLogin = true;
  removeToken();
  removeRole();
  
  // Clear token validation cache
  tokenValidationCache = {
    token: null,
    isValid: false,
    role: null,
    timestamp: 0,
    cacheDuration: 30000
  };
  
  // Reset flag sau 2 giây để cho phép redirect lại nếu cần
  setTimeout(() => {
    isRedirectingToLogin = false;
  }, 2000);
  
  // Redirect to login page with redirect back to current path
  try {
    const currentPath = window?.location?.pathname || '/';
    const search = window?.location?.search || '';
    const redirect = encodeURIComponent(currentPath + search);
    // Prefer hard redirect to avoid navigation timing issues during app bootstrap
    window.location.replace(`/login?redirect=${redirect}`);
  } catch (e) {
    // Fallback to router
    try {
      router.push('/login');
    } catch {}
  }
};

/**
 * Xử lý logout mà không redirect (cho trường hợp user chủ động logout)
 */
export const handleLogout = () => {
  removeToken();
  removeRole();
  // Clear token validation cache
  tokenValidationCache = {
    token: null,
    isValid: false,
    role: null,
    timestamp: 0,
    cacheDuration: 30000
  };
  router.push('/login');
};

/**
 * Kiểm tra xem user có đang được redirect không
 */
export const isRedirecting = () => {
  return isRedirectingToLogin;
};

/**
 * Clear token validation cache
 */
export const clearTokenValidationCache = () => {
  tokenValidationCache = {
    token: null,
    isValid: false,
    role: null,
    timestamp: 0,
    cacheDuration: 30000
  };
  console.log('🔍 Token validation cache cleared');
};

/**
 * Redirect về trang chủ của role
 * @param {string} role - Role của user (USER hoặc ADMIN)
 */
export const redirectToRoleHome = (role) => {
  const homePath = role === 'ADMIN' ? '/admin' : '/home';
  router.push(homePath);
};

/**
 * Kiểm tra tính hợp lệ của token hiện tại
 * @returns {Promise<{isValid: boolean, role?: string}>} - Object chứa trạng thái token và role
 */
export const validateToken = async () => {
  const token = getToken();
  if (!token) {
    return { isValid: false };
  }

  // Kiểm tra cache trước
  const now = Date.now();
  if (tokenValidationCache.token === token && 
      (now - tokenValidationCache.timestamp) < tokenValidationCache.cacheDuration) {
    console.log('🔍 Using cached token validation result');
    return { 
      isValid: tokenValidationCache.isValid, 
      role: tokenValidationCache.role 
    };
  }

  // Tránh kiểm tra token nhiều lần đồng thời
  if (isCheckingToken) {
    return new Promise((resolve) => {
      const checkInterval = setInterval(() => {
        if (!isCheckingToken) {
          clearInterval(checkInterval);
          resolve(validateToken());
        }
      }, 100);
    });
  }

  isCheckingToken = true;
  
  try {
    console.log('🔍 Validating token with introspect API...');
    const response = await introspect(token);
    const isValid = response?.result?.valid ?? response?.valid ?? false;
    
    if (!isValid) {
      // Thử refresh token
      try {
        console.log('🔍 Token invalid, trying to refresh...');
        const refreshResponse = await refreshToken(token);
        const role = getRole();
        
        // Update cache
        tokenValidationCache = {
          token,
          isValid: true,
          role,
          timestamp: now,
          cacheDuration: 30000
        };
        
        isCheckingToken = false;
        return { isValid: true, role };
      } catch (refreshError) {
        console.error("Token refresh failed:", refreshError);
        
        // Update cache with invalid result
        tokenValidationCache = {
          token,
          isValid: false,
          role: null,
          timestamp: now,
          cacheDuration: 30000
        };
        // Redirect to login when refresh fails
        handleLogoutAndRedirect(true);
        
        isCheckingToken = false;
        return { isValid: false };
      }
    }
    
    const role = getRole();
    
    // Update cache with valid result
    tokenValidationCache = {
      token,
      isValid: true,
      role,
      timestamp: now,
      cacheDuration: 30000
    };
    
    isCheckingToken = false;
    return { isValid: true, role };
  } catch (error) {
    console.error("Token validation failed:", error);
    
    // Update cache with invalid result
    tokenValidationCache = {
      token,
      isValid: false,
      role: null,
      timestamp: now,
      cacheDuration: 30000
    };
    // Redirect to login on validation failure
    handleLogoutAndRedirect(true);
    
    isCheckingToken = false;
    return { isValid: false };
  }
};

/**
 * Kiểm tra và xử lý token hết hạn
 * @param {string} currentPath - Đường dẫn hiện tại
 * @returns {Promise<boolean>} - true nếu token hợp lệ, false nếu cần redirect
 */
export const checkTokenAndRedirect = async (currentPath) => {
  const validationResult = await validateToken();
  
  if (!validationResult.isValid) {
    // Token không hợp lệ, return false để navigation guard xử lý redirect
    return false;
  }
  
  // Nếu refresh token thành công và có role, kiểm tra xem có cần redirect không
  if (validationResult.role) {
    const homePath = validationResult.role === 'ADMIN' ? '/admin' : '/home';
    // Chỉ redirect nếu đang ở auth pages (/, /login, /register) và không phải placement pages
    const isAuthPage = currentPath === '/' || currentPath === '/login' || currentPath === '/register';
    const isPlacementPage = currentPath.startsWith('/placement/');
    
    if (isAuthPage && !isPlacementPage) {
      // Đang ở auth page, cho phép navigation guard xử lý redirect
      return true;
    }
  }
  
  return true;
};
