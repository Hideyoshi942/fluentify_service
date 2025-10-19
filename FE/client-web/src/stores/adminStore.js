import { defineStore } from 'pinia'
import { ref } from 'vue'

// Tab configuration
export const tabs = [
  {
    id: 'overview',
    name: 'Tổng quan hệ thống',
    icon: 'overview',
    route: '/admin'
  },
  {
    id: 'users',
    name: 'Quản lý người dùng',
    icon: 'users',
    route: '/admin/users'
  },
  {
    id: 'courses',
    name: 'Quản lý khóa học',
    icon: 'courses',
    route: '/admin/courses'
  },
  {
    id: 'ai-writing',
    name: 'AI Writing',
    icon: 'ai-writing',
    route: '/admin/ai-writing'
  },
  {
    id: 'ai-speaking',
    name: 'AI Speaking',
    icon: 'ai-speaking',
    route: '/admin/ai-speaking'
  },
  {
    id: 'ai-pronounce',
    name: 'AI Pronounce',
    icon: 'ai-pronounce',
    route: '/admin/ai-pronounce'
  },
  {
    id: 'placement-test',
    name: 'Quản lý bài kiểm tra trình độ',
    icon: 'placement-test',
    route: '/admin/placement-test'
  },
  {
    id: 'logs',
    name: 'Theo dõi hoạt động & Nhật ký hệ thống',
    icon: 'logs',
    route: '/admin/logs'
  },
  {
    id: 'profile',
    name: 'Hồ sơ cá nhân',
    icon: 'profile',
    route: '/admin/profile'
  }
]

// Mock data
export const recentActivities = [
  { id: 1, message: 'New user registered: john.doe@example.com', time: '2 minutes ago' },
  { id: 2, message: 'Course "Advanced English" was updated', time: '15 minutes ago' },
  { id: 3, message: 'Exam "TOEIC Practice Test" was created', time: '1 hour ago' },
  { id: 4, message: 'User completed course "Basic Spanish"', time: '2 hours ago' },
  { id: 5, message: 'System backup completed successfully', time: '3 hours ago' }
]

export const users = [
  { id: 1, name: 'John Doe', email: 'john.doe@example.com', status: 'active', joined: '2024-01-15' },
  { id: 2, name: 'Jane Smith', email: 'jane.smith@example.com', status: 'active', joined: '2024-01-10' },
  { id: 3, name: 'Bob Johnson', email: 'bob.johnson@example.com', status: 'inactive', joined: '2024-01-05' },
  { id: 4, name: 'Alice Brown', email: 'alice.brown@example.com', status: 'active', joined: '2024-01-01' }
]

export const courses = [
  { id: 1, title: 'Advanced English', description: 'Master advanced English grammar and vocabulary', duration: '8 weeks', status: 'active' },
  { id: 2, title: 'Basic Spanish', description: 'Learn Spanish fundamentals', duration: '6 weeks', status: 'active' },
  { id: 3, title: 'French Conversation', description: 'Improve French speaking skills', duration: '10 weeks', status: 'draft' },
  { id: 4, title: 'German Grammar', description: 'Comprehensive German grammar course', duration: '12 weeks', status: 'active' },
  { id: 5, title: 'Japanese Basics', description: 'Introduction to Japanese language', duration: '4 weeks', status: 'active' },
  { id: 6, title: 'Italian for Travel', description: 'Essential Italian for travelers', duration: '5 weeks', status: 'draft' }
]

export const systemLogs = [
  { id: 1, level: 'INFO', message: 'User login successful: admin@fluently.com', timestamp: '2024-01-20 10:30:15', module: 'Authentication' },
  { id: 2, level: 'WARNING', message: 'High memory usage detected: 85%', timestamp: '2024-01-20 10:25:42', module: 'System' },
  { id: 3, level: 'ERROR', message: 'Database connection timeout', timestamp: '2024-01-20 10:20:18', module: 'Database' },
  { id: 4, level: 'INFO', message: 'New course created: Advanced French', timestamp: '2024-01-20 10:15:33', module: 'Course Management' },
  { id: 5, level: 'INFO', message: 'User registration: john.doe@example.com', timestamp: '2024-01-20 10:10:55', module: 'User Management' },
  { id: 6, level: 'WARNING', message: 'API rate limit approaching', timestamp: '2024-01-20 10:05:27', module: 'API Gateway' },
  { id: 7, level: 'INFO', message: 'Backup completed successfully', timestamp: '2024-01-20 10:00:12', module: 'System' },
  { id: 8, level: 'ERROR', message: 'Payment processing failed', timestamp: '2024-01-20 09:55:48', module: 'Payment' }
]

export const activityLogs = [
  { id: 1, user: 'admin@fluently.com', action: 'Created new course', details: 'Advanced French Course', timestamp: '2024-01-20 10:15:33', ip: '192.168.1.100' },
  { id: 2, user: 'john.doe@example.com', action: 'Completed lesson', details: 'Lesson 5 - Basic Grammar', timestamp: '2024-01-20 10:12:18', ip: '203.45.67.89' },
  { id: 3, user: 'jane.smith@example.com', action: 'Updated profile', details: 'Changed email address', timestamp: '2024-01-20 10:08:45', ip: '156.78.90.123' },
  { id: 4, user: 'admin@fluently.com', action: 'Deleted user', details: 'Removed inactive user account', timestamp: '2024-01-20 10:05:22', ip: '192.168.1.100' },
  { id: 5, user: 'bob.johnson@example.com', action: 'Started course', details: 'Basic Spanish Course', timestamp: '2024-01-20 10:02:11', ip: '98.76.54.32' },
  { id: 6, user: 'admin@fluently.com', action: 'System maintenance', details: 'Scheduled backup initiated', timestamp: '2024-01-20 10:00:00', ip: '192.168.1.100' }
]

// Admin store using Pinia
export const useAdminStore = defineStore('admin', () => {
  // Load active tab from localStorage or default to 'overview'
  const getInitialActiveTab = () => {
    try {
      const savedTab = localStorage.getItem('admin_activeTab')
      return savedTab || 'overview'
    } catch (error) {
      console.warn('Could not load active tab from localStorage:', error)
      return 'overview'
    }
  }

  const activeTab = ref(getInitialActiveTab())
  const showMobileMenu = ref(false)
  const isLoading = ref(false)
  // Cross-tab action flags
  const shouldOpenCreateCourseModal = ref(false)

  const setActiveTab = (tabId) => {
    activeTab.value = tabId
    // Save to localStorage
    try {
      localStorage.setItem('admin_activeTab', tabId)
    } catch (error) {
      console.warn('Could not save active tab to localStorage:', error)
    }
  }

  const navigateToTab = (tabId) => {
    const tab = tabs.find(t => t.id === tabId)
    if (tab && tab.route) {
      // Use router from Vue app instance
      const router = window.__VUE_APP__?.$router
      if (router) {
        router.push(tab.route)
      } else {
        // Fallback to window.location if router not available
        window.location.href = tab.route
      }
    }
  }

  const requestOpenCreateCourse = () => {
    shouldOpenCreateCourseModal.value = true
    // Navigate with query to ensure modal opens on mount
    import('../router').then(({ default: router }) => {
      router.push({ path: '/admin/courses', query: { create: '1' } })
    })
  }

  const consumeOpenCreateCourseRequest = () => {
    shouldOpenCreateCourseModal.value = false
  }

  const getActiveTabFromRoute = (path) => {
    // Check if we're on a course-related page
    if (path.includes('/admin/courses/')) {
      return 'courses'
    }
    
    // Check if we're on a placement test detail page
    if (path.includes('/admin/placement-test/')) {
      return 'placement-test'
    }
    
    // Check if we're on a speaking detail page
    if (path.includes('/admin/speaking/')) {
      return 'ai-speaking'
    }
    
    // Check for exact matches first
    const exactMatch = tabs.find(tab => tab.route === path)
    if (exactMatch) {
      return exactMatch.id
    }
    
    // Default to overview
    return 'overview'
  }

  const toggleMobileMenu = () => {
    showMobileMenu.value = !showMobileMenu.value
  }

  const closeMobileMenu = () => {
    showMobileMenu.value = false
  }

  const resetToOverview = () => {
    setActiveTab('overview')
  }

  return {
    // State
    activeTab,
    showMobileMenu,
    isLoading,
    shouldOpenCreateCourseModal,
    tabs,
    recentActivities,
    users,
    courses,
    systemLogs,
    activityLogs,
    
    // Actions
    setActiveTab,
    navigateToTab,
    requestOpenCreateCourse,
    consumeOpenCreateCourseRequest,
    getActiveTabFromRoute,
    toggleMobileMenu,
    closeMobileMenu,
    resetToOverview
  }
})
