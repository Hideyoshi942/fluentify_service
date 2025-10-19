<template>
  <div class="min-h-screen flex flex-col bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
    <DashboardHeader
      :user="userHeader"
      :streak="userStore.userStreak || 0"
      :last-study-date="new Date()"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="noop"
      @notification-click="noop"
      @mark-all-read="markAll"
      @view-all="noop"
    />

    <main class="flex-1">
      <section class="max-w-5xl mx-auto w-full px-4 py-8">
        <div class="bg-white/80 backdrop-blur-sm rounded-2xl shadow-sm border border-white/40 p-6">
          <div class="flex items-center justify-between mb-4">
            <h1 class="text-xl font-bold text-gray-900">Thông báo của bạn</h1>
            <div class="flex items-center gap-2">
              <button @click="refresh" :disabled="loading" class="px-3 py-2 bg-teal-600 text-white rounded-lg disabled:opacity-60">{{ loading ? 'Đang làm mới...' : 'Làm mới' }}</button>
              <button @click="markAll" class="px-3 py-2 bg-gray-100 text-gray-700 rounded-lg hover:bg-gray-200">Đánh dấu đã đọc tất cả</button>
            </div>
          </div>

          <div v-if="loading" class="py-8 text-center text-gray-500">Đang tải...</div>
          <div v-else-if="items.length === 0" class="py-8 text-center text-gray-500">Chưa có thông báo</div>
          <ul v-else class="divide-y divide-gray-100">
            <li v-for="n in items" :key="n.id" class="py-4 flex items-start gap-3">
              <div class="mt-1">
                <span :class="badgeClass(n.type)">{{ n.type || '—' }}</span>
              </div>
              <div class="flex-1 min-w-0">
                <div class="flex items-center justify-between">
                  <h3 class="text-sm font-semibold text-gray-900 truncate">{{ n.title }}</h3>
                  <span class="text-xs text-gray-500 whitespace-nowrap ml-3">{{ formatDate(n.createdAt) }}</span>
                </div>
                <p class="text-sm text-gray-600 mt-1 truncate">{{ n.message }}</p>
              </div>
              <div class="ml-2">
                <span :class="priorityClass(n.priority)">{{ n.priority || 'LOW' }}</span>
              </div>
            </li>
          </ul>

          <div v-if="total > size" class="flex items-center justify-between pt-4 mt-4 border-t border-gray-100">
            <div class="text-sm text-gray-600">Tổng: {{ total }}</div>
            <div class="flex items-center gap-2">
              <button @click="prev" :disabled="page<=0" class="h-8 min-w-[2.25rem] px-2 border rounded disabled:opacity-50">Trước</button>
              <button @click="next" :disabled="(page+1)*size >= total" class="h-8 min-w-[2.25rem] px-2 border rounded disabled:opacity-50">Sau</button>
            </div>
          </div>
        </div>
      </section>
    </main>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import { removeToken } from '../stores/localStorage'

const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

const loading = ref(false)
const page = computed(() => notificationStore.page)
const size = computed(() => notificationStore.size)
const total = computed(() => notificationStore.total)
const items = computed(() => notificationStore.notifications)

const userHeader = computed(() => ({
  name: userStore.userName || '',
  level: userStore.userLevel || '',
  xp: userStore.userProgress || 0,
  avatar: userStore.userAvatar || null,
  lastStudyDate: new Date()
}))

function badgeClass(type) {
  return 'inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-medium bg-gray-100 text-gray-700 uppercase'
}

function priorityClass(priority) {
  if (priority === 'HIGH') return 'inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-red-100 text-red-800'
  if (priority === 'NORMAL') return 'inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-yellow-100 text-yellow-800'
  return 'inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-semibold bg-green-100 text-green-800'
}

function formatDate(v) {
  try { return new Date(v).toLocaleString('vi-VN') } catch { return '' }
}

async function refresh() {
  try { loading.value = true; await notificationStore.loadUserNotifications(page.value, size.value) } finally { loading.value = false }
}
function prev() { if (page.value > 0) { notificationStore.loadUserNotifications(page.value - 1, size.value) } }
function next() { if ((page.value + 1) * size.value < total.value) { notificationStore.loadUserNotifications(page.value + 1, size.value) } }

function markAll() { notificationStore.markAllAsRead() }
function handleLogout() { removeToken(); userStore.clearUser(); router.push('/login') }
function noop() {}

onMounted(refresh)
</script>

<style scoped>
</style>


