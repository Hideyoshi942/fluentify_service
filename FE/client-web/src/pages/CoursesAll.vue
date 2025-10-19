<template>
  <div class="min-h-screen flex flex-col bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
    <DashboardHeader
      :user="userProfile"
      :streak="learningStreak"
      :last-study-date="userProfile.lastStudyDate"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />

    <main class="flex-1">
      <section class="py-10">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div class="flex items-center justify-between mb-6">
            <h1 class="text-2xl font-bold text-gray-800">{{ pageTitle }}</h1>
            <router-link to="/courses" class="text-sm text-purple-600 hover:text-purple-700">Quay lại trang khóa học</router-link>
          </div>

          <!-- Loading -->
          <div v-if="isLoading" class="text-center py-12">
            <div class="w-16 h-16 mx-auto mb-4 border-4 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
            <h3 class="text-xl font-semibold text-gray-700 mb-2">Đang tải...</h3>
            <p class="text-gray-500">Vui lòng chờ trong giây lát</p>
          </div>

          <!-- Error -->
          <div v-else-if="error" class="text-center py-12">
            <div class="w-24 h-24 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
              <Icon name="ExclamationTriangleIcon" icon-class="w-12 h-12 text-red-500" />
            </div>
            <h3 class="text-xl font-semibold text-gray-700 mb-2">Có lỗi xảy ra</h3>
            <p class="text-gray-500 mb-6">{{ error }}</p>
            <button @click="loadData" class="px-6 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors">
              Thử lại
            </button>
          </div>

          <!-- Controls -->
          <div v-else>
            <div class="mb-6 flex flex-wrap items-center gap-3 bg-white/80 border border-white/40 rounded-xl p-4">
              <div class="flex-1 min-w-[220px]">
                <input
                  v-model="searchQuery"
                  type="text"
                  placeholder="Tìm kiếm khóa học, chủ đề..."
                  class="w-full px-4 py-2.5 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-purple-500"
                />
              </div>
              <div class="flex items-center gap-2">
                <span class="text-sm text-gray-600">Hiển thị:</span>
                <div class="inline-flex rounded-md overflow-hidden border border-gray-300">
                  <button type="button" @click="viewMode = 'grid'" :class="['px-3 py-1.5 text-sm', viewMode==='grid' ? 'bg-purple-600 text-white' : 'bg-white text-gray-700']">Lưới</button>
                  <button type="button" @click="viewMode = 'list'" :class="['px-3 py-1.5 text-sm', viewMode==='list' ? 'bg-purple-600 text-white' : 'bg-white text-gray-700']">Danh sách</button>
                </div>
              </div>
              
              <div class="flex items-center gap-2">
                <span class="text-sm text-gray-600">Sắp xếp:</span>
                <div class="relative">
                    <select v-model="sortBy" class="px-3 py-2 border border-gray-300 rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-purple-500 appearance-none pr-10">
                  <option value="newest">Mới nhất</option>
                  <option value="title">Tiêu đề (A-Z)</option>
                  <option value="level">Cấp độ</option>
                  <option value="language">Ngôn ngữ</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                </div>
                </div>
              </div>
              <button v-if="hasActiveFilters" @click="clearFilters" class="ml-auto text-sm text-purple-600 hover:text-purple-700">Xóa tìm kiếm</button>
            </div>

            <!-- Results -->
            <div v-if="filteredCourses.length > 0" :class="viewMode === 'grid' ? 'grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6' : 'space-y-4'">
              <CourseCard
                v-for="course in filteredCourses"
                :key="course.id"
                :course="course"
                :view-mode="viewMode"
                @enroll="handleEnroll"
                @resume="handleResume"
                @preview="handlePreview"
              />
            </div>
            <div v-else class="text-center py-16">
              <div class="w-24 h-24 mx-auto mb-4 bg-gray-100 rounded-full flex items-center justify-center">
                <Icon name="BookOpenIcon" icon-class="w-12 h-12 text-gray-400" />
              </div>
              <h3 class="text-xl font-semibold text-gray-700 mb-2">Không có khóa học</h3>
              <p class="text-gray-500">Hiện tại chưa có khóa học trong mục này.</p>
            </div>
          </div>
        </div>
      </section>
    </main>

    <AppFooter />

    <NotificationToast
      :show="showNotification"
      :type="notificationData.type"
      :title="notificationData.title"
      :message="notificationData.message"
      @close="closeNotification"
    />
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import CourseCard from '../components/courses/CourseCard.vue'
import Icon from '../components/icons/Icon.vue'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import { removeToken } from '../stores/localStorage'
import { getAllCoursesPublic, getInProgressCourses, getCompletedCourses, getSuggestCourses, validateEnrollCourse, enrollCourse } from '../services/courseService'
import { GetCourseRequest } from '../dto/requests/course/getCourseRequest'

const route = useRoute()
const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

const section = ref('')
const isLoading = ref(false)
const error = ref(null)
const courses = ref([])
const searchQuery = ref('')
const debouncedFetch = ref(null)
const sortBy = ref('newest')
const viewMode = ref('grid')


const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || '',
      level: userStore.userLevel || '',
      xp: userStore.userProgress || 0,
      avatar: userStore.userAvatar || null,
      lastStudyDate: new Date()
    }
  }
  return {
    name: '',
    level: '',
    xp: 0,
    avatar: null,
    lastStudyDate: new Date()
  }
})

const learningStreak = computed(() => userStore.userStreak || 12)

const pageTitle = computed(() => {
  switch (section.value) {
    case 'featured':
      return 'Tất cả khóa học nổi bật'
    case 'suggested':
      return 'Gợi ý cho bạn'
    case 'inprogress':
      return 'Tiếp tục học'
    case 'completed':
      return 'Khóa học đã hoàn thành'
    case 'all':
    default:
      return 'Tất cả khóa học'
  }
})

const showNotification = ref(false)
const notificationData = ref({ type: 'success', title: '', message: '' })

const showSuccessNotification = (title, message) => {
  notificationData.value = { type: 'success', title, message }
  showNotification.value = true
}
const showErrorNotification = (title, message) => {
  notificationData.value = { type: 'error', title, message }
  showNotification.value = true
}
const closeNotification = () => { showNotification.value = false }

const loadData = async () => {
  try {
    isLoading.value = true
    error.value = null
    const sec = section.value || 'all'

    if (sec === 'inprogress' || sec === 'completed' || sec === 'suggested') {
      const serviceMap = {
        inprogress: getInProgressCourses,
        completed: getCompletedCourses,
        suggested: getSuggestCourses
      }
      const params = buildQueryParams()
      const resp = await serviceMap[sec](params)
      const list = resp?.result?.content || resp?.data?.content || resp?.result || resp?.data || []
      courses.value = list.map((c, i) => ({
        id: c.id || `${sec}-${i}`,
        title: c.title || c.theme || 'Untitled',
        description: c.description || '',
        image: c.imageUrl,
        category: c.theme,
        level: c.level || 'Beginner',
        tags: [c.theme, c.level, c.language].filter(Boolean),
        language: c.language,
        createdAt: c.createdAt,
        enrolled: sec === 'inprogress' || sec === 'completed'
      }))
      // For suggested list, enrollment may vary; validate to enable Resume button when applicable
      await checkEnrollmentStatusForCourses()
    } else {
      // all or featured -> fetch all and optionally filter featured
      const request = new GetCourseRequest(searchQuery.value || '', 0, 60, mapSortField(sortBy.value))
      const resp = await getAllCoursesPublic(request)
      const list = resp?.result?.content || []
      let mapped = list.map(course => ({
        id: course.id,
        title: course.title,
        description: course.description,
        image: course.imageUrl,
        category: course.theme,
        level: course.level || 'Beginner',
        tags: [course.theme, course.level, course.language].filter(Boolean),
        language: course.language,
        published: course.published,
        createdAt: course.createdAt,
        featured: course.featured
      }))
      if (sec === 'featured') {
        mapped = mapped.filter(c => !!c.featured)
      }
      courses.value = mapped
      await checkEnrollmentStatusForCourses()
    }
  } catch (e) {
    console.error('Failed to load courses:', e)
    error.value = e?.message || 'Không thể tải dữ liệu'
    showErrorNotification('Lỗi tải dữ liệu', 'Không thể tải danh sách khóa học.')
  } finally {
    isLoading.value = false
  }
}

const mapSortField = (val) => {
  switch (val) {
    case 'newest': return 'createdAt'
    case 'title': return 'title'
    case 'level': return 'level'
    case 'language': return 'language'
    default: return 'createdAt'
  }
}

const buildQueryParams = () => {
  const params = {
    keyword: searchQuery.value || '',
    page: 0,
    size: 60,
    sort: mapSortField(sortBy.value),
    direction: 'desc'
  }
  return params
}

const checkEnrollmentStatusForCourses = async () => {
  try {
    for (const course of courses.value) {
      try {
        const enrolled = await validateEnrollCourse(course.id)
        course.enrolled = enrolled
      } catch (e) {
        course.enrolled = false
      }
    }
  } catch {}
}

const handleEnroll = async (course) => {
  try {
    await enrollCourse(course.id)
    course.enrolled = true
    showSuccessNotification('Đăng ký thành công', `Bạn đã đăng ký ${course.title}`)
    router.push(`/course/${course.id}/learn`)
  } catch (e) {
    showErrorNotification('Lỗi đăng ký', e?.message || 'Không thể đăng ký')
  }
}

const handleResume = async (course) => {
  try {
    await enrollCourse(course.id)
    showSuccessNotification('Mở khóa học', `Đang mở ${course.title}`)
    router.push(`/course/${course.id}/learn`)
  } catch (e) {
    showErrorNotification('Lỗi', e?.message || 'Không thể mở khóa học')
  }
}

const handlePreview = (course) => {
  router.push({ name: 'CourseDetail', params: { id: course.id } })
}

const handleLogout = () => {
  removeToken()
  userStore.clearUser()
  router.push('/login')
}
const handleNotificationClick = (n) => { notificationStore.markAsRead(n.id) }
const handleMarkAllRead = () => { notificationStore.markAllAsRead() }
const handleViewAllNotifications = () => {}
const toggleNotifications = () => {}

onMounted(async () => {
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  section.value = String(route.query?.section || 'all')
  await loadData()
})

watch(
  () => route.query?.section,
  async (q) => {
    section.value = String(q || 'all')
    await loadData()
  }
)

// Debounced search
watch(searchQuery, () => {
  if (debouncedFetch.value) clearTimeout(debouncedFetch.value)
  debouncedFetch.value = setTimeout(() => {
    loadData()
  }, 400)
})

// Sort triggers reload for server-backed sections
watch(sortBy, () => {
  loadData()
})

const filteredCourses = computed(() => {
  let list = courses.value.slice()
  // Client-side filter for level/language
  // BE handles personalization; no extra client filters needed

  // Client-side sort for non-server sections (all/featured already fetched with sort, but allow client sort when needed)
  if (section.value === 'all' || section.value === 'featured') {
    list.sort((a, b) => {
      switch (sortBy.value) {
        case 'title': return a.title.localeCompare(b.title)
        case 'level': return (a.level || '').localeCompare(b.level || '')
        case 'language': return (a.language || '').localeCompare(b.language || '')
        case 'newest':
        default:
          return new Date(b.createdAt) - new Date(a.createdAt)
      }
    })
  }
  return list
})

const hasActiveFilters = computed(() => !!searchQuery.value)

const clearFilters = () => {
  searchQuery.value = ''
}
</script>

<style scoped>
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>


