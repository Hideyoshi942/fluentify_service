import { createRouter, createWebHistory } from 'vue-router'
import { getToken, getRole } from '../stores/localStorage'
import { checkTokenAndRedirect, redirectToRoleHome } from '../utils/authUtils'
import { useAuth } from '../composables/useAuth'
import Landing from '../pages/Landing.vue'
import Login from '../pages/Login.vue'
import Register from '../pages/Register.vue'
import Profile from '../pages/Profile.vue'
import Authenticate from '../components/Authenticate.vue'
import ForgotPassword from '../pages/ForgotPassword.vue'

import SetPassword from '../pages/SetPassword.vue'
import SetPasswordGoogle from '../pages/SetPasswordGoogle.vue'

import Home from '../pages/Home.vue'
import Courses from '../pages/Courses.vue'
import CoursesAll from '../pages/CoursesAll.vue'
import CourseDetail from '../pages/CourseDetail.vue'
import CourseLearning from '../pages/CourseLearning.vue'
import AILearning from '../pages/AILearning.vue'
import Exercises from '../pages/Exercises.vue'
import VerifyEmail from '../pages/VerifyEmail.vue'
import VerifyCode from '../pages/VerifyCode.vue'
import AccountSettings from '../pages/AccountSettings.vue'
import Notifications from '../pages/Notifications.vue'
import Admin from '../pages/Admin.vue'
import ErrorPage from '../pages/ErrorPage.vue'

const routes = [
  {
    path: '/authenticate',
    name: 'Authenticate',
    component: Authenticate,
    meta: { requiresAuth: false }
  },
  {
    path: '/',
    name: 'Landing',
    component: Landing,
    meta: { requiresAuth: false }
  },
  {
    path: '/login',
    name: 'Login',
    component: Login,
    meta: { requiresAuth: false }
  },
  {
    path: '/forgot-password',
    name: 'ForgotPassword',
    component: ForgotPassword
  },
  {
    path: '/set-password',
    name: 'SetPassword',
    component: SetPassword
  },
  {
    path: '/set-password-google',
    name: 'SetPasswordGoogle',
    component: SetPasswordGoogle
  },
  {
    path: '/home',
    name: 'Home',
    component: Home,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/notifications',
    name: 'Notifications',
    component: Notifications,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/register',
    name: 'Register',
    component: Register,
    meta: { requiresAuth: false }
  },
  {
    path: '/profile',
    name: 'Profile',
    component: Profile,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/courses',
    name: 'Courses',
    component: Courses,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/courses-all',
    name: 'CoursesAll',
    component: CoursesAll,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/course/:id',
    name: 'CourseDetail',
    component: CourseDetail,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/course/:courseId/learn',
    name: 'CourseLearning',
    component: CourseLearning,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/ai-learning',
    name: 'AILearning',
    component: AILearning,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/exercises',
    name: 'Exercises',
    component: Exercises
  },
  {
    path: '/placement/language-selection',
    name: 'PlacementLanguageSelection',
    component: () => import('../pages/PlacementLanguageSelection.vue'),
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/placement/test',
    name: 'PlacementTest',
    component: () => import('../pages/PlacementTest.vue'),
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/verify-email',
    name: 'VerifyEmail',
    component: VerifyEmail
  },
  {
    path: '/verify-code',
    name: 'VerifyCode',
    component: VerifyCode
  },
  {
    path: '/contact',
    name: 'Contact',
    component: () => import('../pages/Contact.vue')
  },
  {
    path: '/account-settings',
    name: 'AccountSettings',
    component: AccountSettings,
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/admin',
    name: 'Admin',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/users',
    name: 'AdminUsers',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/courses',
    name: 'AdminCourses',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/logs',
    name: 'AdminLogs',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/profile',
    name: 'AdminProfile',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/ai-writing',
    name: 'AdminAIWriting',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/ai-speaking',
    name: 'AdminAISpeaking',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/speaking/:id',
    name: 'AdminSpeakingDetail',
    component: () => import('../pages/admin/SpeakingDetail.vue'),
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/ai-pronounce',
    name: 'AdminAIPronounce',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/pronounce/:id',
    name: 'AdminPronounceDetail',
    component: () => import('../pages/admin/PronounceDetail.vue'),
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/placement-test',
    name: 'AdminPlacementTest',
    component: Admin,
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/admin/placement-test/:id',
    name: 'AdminPlacementTestDetail',
    component: () => import('../pages/admin/PlacementTestDetail.vue'),
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/placement-test/:id',
    name: 'PlacementTestDetail',
    component: () => import('../pages/PlacementTestDetail.vue'),
    meta: { requiresAuth: true }
  },
  {
    path: '/admin/writing/:id',
    name: 'AdminWritingDetail',
    component: () => import('../pages/admin/WritingDetail.vue'),
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
  {
    path: '/speaking/:id',
    name: 'SpeakingDetail',
    component: () => import('../pages/SpeakingDetail.vue'),
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/writing/:id',
    name: 'WritingDetail',
    component: () => import('../pages/WritingDetail.vue'),
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/pronounce/:id',
    name: 'PronounceDetail',
    component: () => import('../pages/PronounceDetail.vue'),
    meta: { requiresAuth: true, role: 'USER' }
  },
  {
    path: '/admin/courses/:id/edit',
    name: 'AdminCourseEdit',
    component: () => import('../pages/admin/CourseEdit.vue'),
    meta: { requiresAuth: true, role: 'ADMIN' }
  },
        {
        path: '/admin/courses/:courseId/sections/:sectionId',
        name: 'AdminSectionDetail',
        component: () => import('../pages/admin/SectionDetail.vue'),
        meta: { requiresAuth: true, role: 'ADMIN' }
      },
      {
        path: '/admin/courses/:courseId/sections/:sectionId/lessons/:lessonId',
        name: 'AdminLessonDetail',
        component: () => import('../pages/admin/LessonDetail.vue'),
        meta: { requiresAuth: true, role: 'ADMIN' }
      },
      {
        path: '/admin/courses/:courseId/sections/:sectionId/lessons/:lessonId/exercises/:exerciseId',
        name: 'AdminExerciseDetail',
        component: () => import('../pages/admin/ExerciseDetail.vue'),
        meta: { requiresAuth: true, role: 'ADMIN' }
      },
  {
    path: '/error',
    name: 'ErrorPage',
    component: ErrorPage,
    meta: { requiresAuth: false }
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'NotFound',
    component: ErrorPage,
    meta: { requiresAuth: false }
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// Public routes that don't require authentication
const publicPaths = [
  '/',
  '/login',
  '/register',
  '/authenticate',
  '/forgot-password',
  '/set-password',
  '/verify-email',
  '/verify-code',
  '/contact',
  '/placement/language-selection',
  '/placement/test'
]

router.beforeEach(async (to, from, next) => {
  const token = getToken()
  const userRole = getRole()
  const isPublic = publicPaths.includes(to.path)
  
  // Debug logs for all routes (only for non-placement routes to reduce noise)
  if (!to.path.startsWith('/placement/')) {
    console.log('🔍 Router Guard Debug:')
    console.log('- To path:', to.path)
    console.log('- From path:', from.path)
    console.log('- Token exists:', !!token)
    console.log('- User role:', userRole)
    console.log('- Is public:', isPublic)
    console.log('- Route meta:', to.meta)
  }

  // Handle 404 - page not found
  if (to.name === 'NotFound') {
    next({ 
      path: '/error', 
      query: { 
        type: 'notfound', 
        code: '404' 
      } 
    })
    return
  }

  // If already authenticated, redirect away from auth pages to home
  // BUT NOT from placement test pages
  if (token && isPublic && (to.path === '/' || to.path === '/login' || to.path === '/register') && !to.path.startsWith('/placement/')) {
    console.log('🔍 Authenticated user trying to access auth page:', to.path)
    // Kiểm tra token validity trước khi redirect
    const isValid = await checkTokenAndRedirect(to.path)
    if (isValid) {
      console.log('✅ Token is valid, proceeding with redirect logic')
      // Check if user needs placement test before redirecting to home
      const { useUserStore } = await import('../stores/userStore')
      const userStore = useUserStore()
      
      // If user hasn't loaded profile yet, load it
      if (!userStore.user) {
        console.log('🔍 Loading user profile before redirect')
        await userStore.fetchUserProfile(true) // Skip redirect to avoid loop
      }
      
      // Check if user needs placement test
      const role = getRole()
      if (role === 'USER' && userStore.user?.firstPlacementDone === false) {
        console.log('🚀 User needs placement test, redirecting to placement instead of home')
        next('/placement/language-selection')
        return
      }
      
      // Redirect về trang chủ của role
      const homePath = role === 'ADMIN' ? '/admin' : '/home'
      next(homePath)
      return
    }
    // Token không hợp lệ, redirect về login
    console.log('❌ Token is invalid, clearing token and redirecting to login')
    // Clear token trước khi redirect để tránh infinite loop
    const { removeToken, removeRole } = await import('../stores/localStorage')
    removeToken()
    removeRole()
    
    next({ 
      path: '/login',
      query: { 
        redirect: to.fullPath 
      } 
    })
    return
  }

  // Check authentication
  if (!isPublic && !token) {
    console.log('❌ Authentication failed: No token for protected route')
    next({ 
      path: '/login',
      query: { 
        redirect: to.fullPath 
      } 
    })
    return
  }

  // Nếu có token nhưng không phải public route, kiểm tra token validity
  // Placement pages are now public, so they won't go through this check
  if (!isPublic && token) {
    if (to.path.startsWith('/placement/')) {
      console.log('🔍 Checking token validity for placement page')
    }
    const isValid = await checkTokenAndRedirect(to.path)
    if (!isValid) {
      // Token không hợp lệ, redirect về login
      console.log('❌ Token validation failed for protected route:', to.path)
      if (to.path.startsWith('/placement/')) {
        console.log('❌ Token check failed, redirecting to login')
      }
      // Clear token trước khi redirect để tránh infinite loop
      const { removeToken, removeRole } = await import('../stores/localStorage')
      removeToken()
      removeRole()
      
      next({ 
        path: '/login',
        query: { 
          redirect: to.fullPath 
        } 
      })
      return
    }
    if (to.path.startsWith('/placement/')) {
      console.log('✅ Token check passed')
    }
  }

  // Check role-based access
  if (to.meta.role) {
    const requiredRole = to.meta.role
    
    // Debug logs for all routes with role requirements
    console.log('🔍 Checking role access:')
    console.log('- Route:', to.path)
    console.log('- Required role:', requiredRole)
    console.log('- User role:', userRole)
    console.log('- Token exists:', !!token)
    
    // If user doesn't have the required role
    if (userRole !== requiredRole) {
      console.log('❌ Role check failed:')
      console.log('- Required role:', requiredRole)
      console.log('- User role:', userRole)
      console.log('- Route:', to.path)
      
      let errorType = 'forbidden'
      let errorCode = '403'
      
      // Specific error types for better UX
      if (requiredRole === 'ADMIN' && userRole === 'USER') {
        errorType = 'admin_only'
      } else if (requiredRole === 'USER' && userRole === 'ADMIN') {
        errorType = 'user_only'
      }
      
      console.log('❌ Role check failed, redirecting to error page')
      
      next({ 
        path: '/error', 
        query: { 
          type: errorType, 
          code: errorCode 
        } 
      })
      return
    }
    
    if (to.path.startsWith('/placement/')) {
      console.log('✅ Role check passed')
    }
  }

  // Special handling for placement test pages
  if (to.path.startsWith('/placement/') && token) {
    console.log('🔍 Special handling for placement pages')
    // Import userStore to check firstPlacementDone
    const { useUserStore } = await import('../stores/userStore')
    const userStore = useUserStore()
    
    // If user hasn't loaded profile yet, load it
    if (!userStore.user) {
      console.log('🔍 Loading user profile for placement check')
      await userStore.fetchUserProfile(true) // Skip redirect to avoid loop
    }
    
    // Check if user needs placement test
    const userRole = getRole()
    if (userRole === 'USER' && userStore.user?.firstPlacementDone === false) {
      console.log('✅ User needs placement test, allowing access to placement pages')
      // Allow access to placement pages, continue to next()
    } else if (userRole === 'USER' && userStore.user?.firstPlacementDone === true) {
      console.log('⚠️ User already completed placement test, redirecting to home')
      next('/home')
      return
    }
  }
  
  if (to.path.startsWith('/placement/')) {
    console.log('✅ All checks passed, proceeding to placement page')
  }
  
  console.log('✅ All navigation guard checks passed, proceeding to:', to.path)
  next()
})

export default router
