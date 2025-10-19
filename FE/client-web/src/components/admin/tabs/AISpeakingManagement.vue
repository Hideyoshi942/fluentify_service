<template>
  <div class="space-y-6">
    <!-- Header Section -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Quản lý bài Speaking</h1>
          <p class="text-gray-600 mt-1">Quản lý và theo dõi các bài tập Speaking của người dùng</p>
        </div>
        <button @click="openCreate" class="bg-teal-600 text-white px-4 py-2 rounded-lg hover:bg-teal-700 transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
          </svg>
          Tạo bài Speaking mới
        </button>
      </div>
    </div>

    <!-- Summary -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <div class="bg-white rounded-lg shadow-sm p-6">
        <div class="flex items-center">
          <div class="p-3 rounded-full bg-blue-100">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng số bài Speaking</p>
            <p class="text-2xl font-bold text-gray-900">{{ totalItems }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Filters and Search -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div class="flex flex-col sm:flex-row gap-4">
          <!-- Search -->
          <div class="relative">
            <svg class="absolute left-3 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
            </svg>
            <input
              v-model="keyword"
              type="text"
              placeholder="Tìm kiếm bài Speaking..."
              class="pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Data Display -->
    <div class="bg-white rounded-lg shadow-sm overflow-hidden">
      <div class="px-6 py-4 border-b border-gray-200">
        <div class="flex items-center justify-between">
          <h2 class="text-lg font-semibold text-gray-900">Danh sách bài Speaking</h2>
          
          <!-- View Mode Toggle -->
          <div class="flex border border-gray-300 rounded-lg overflow-hidden">
            <button 
              @click="viewMode = 'list'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'list' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
              title="Hiển thị dạng danh sách"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16" />
              </svg>
            </button>
            <button 
              @click="viewMode = 'grid'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'grid' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
              title="Hiển thị dạng lưới"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z" />
              </svg>
            </button>
          </div>
        </div>
      </div>
      
      <!-- List View -->
      <div v-if="viewMode === 'list'" class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">
                STT
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-48" @click="onSort('theme')">
                Chủ đề
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='theme' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('targetLanguage')">
                Ngôn ngữ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='targetLanguage' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('level')">
                Cấp độ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='level' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider w-64">
                Ngữ cảnh
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('createdAt')">
                Ngày tạo
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='createdAt' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-20">
                Thao tác
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-if="loading">
              <td colspan="7" class="px-6 py-6 text-center text-sm text-gray-500">Đang tải...</td>
            </tr>
            <tr v-else-if="items.length === 0">
              <td colspan="7" class="px-6 py-6 text-center text-sm text-gray-500">Không có dữ liệu</td>
            </tr>
            <tr v-else v-for="(row, idx) in items" :key="row.id || row._id" 
              class="hover:bg-gray-50 cursor-pointer" @click="navigateToDetail(row.id || row._id)">
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900 text-center">{{ page * size + idx + 1 }}</td>
              <td class="px-4 py-4 text-sm text-gray-900">
                <div class="font-medium truncate">{{ row.theme || 'Chưa có chủ đề' }}</div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.targetLanguage || 'Chưa có ngôn ngữ' }}
                </span>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                  :class="levelBadgeClass(row.level)">{{ row.level || 'Chưa có cấp độ' }}</span>
              </td>
              <td class="px-4 py-4 text-sm text-gray-600">
                <div class="truncate max-w-xs">{{ row.context || 'Không có ngữ cảnh' }}</div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDate(row.createdAt) }}</td>
              <td class="px-4 py-4 whitespace-nowrap text-sm font-medium text-center" @click.stop>
                <button @click="onDelete(row.id || row._id)" class="text-red-600 hover:text-red-900 transition-colors">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                  </svg>
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- Grid View -->
      <div v-else-if="viewMode === 'grid'" class="p-6">
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
          <div 
            v-for="(row, idx) in items" 
            :key="row.id || row._id" 
            class="bg-white border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow cursor-pointer"
            @click="navigateToDetail(row.id || row._id)"
          >
            <!-- Header with Icon -->
            <div class="mb-4">
              <div class="flex items-center justify-center w-12 h-12 bg-blue-100 rounded-lg mb-3">
                <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
                </svg>
              </div>
              <h3 class="font-medium text-gray-900 truncate">{{ row.theme || 'Chưa có chủ đề' }}</h3>
            </div>
            
            <!-- Details -->
            <div class="space-y-2 mb-4">
              <div class="flex items-center text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.targetLanguage || 'Chưa có ngôn ngữ' }}
                </span>
              </div>
              
              <div class="flex items-center text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                  :class="levelBadgeClass(row.level)">{{ row.level || 'Chưa có cấp độ' }}</span>
              </div>
              
              <div class="text-sm text-gray-600">
                <div class="truncate">{{ row.context || 'Không có ngữ cảnh' }}</div>
              </div>
              
              <div class="text-xs text-gray-500">
                {{ formatDate(row.createdAt) }}
              </div>
            </div>
            
            <!-- Action Button -->
            <div class="pt-3 border-t border-gray-100" @click.stop>
              <button @click="onDelete(row.id || row._id)" class="w-full px-3 py-2 text-xs font-medium text-red-600 bg-red-50 rounded-md hover:bg-red-100 transition-colors">
                Xóa
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Pagination -->
      <div v-if="totalPages > 0" class="flex items-center justify-between px-6 py-4 border-t border-gray-200">
        <div class="flex items-center space-x-2">
          <span class="text-sm text-gray-600">Hiển thị</span>
          <div class="relative">
            <select v-model.number="size" @change="onSizeChange" class="px-2 py-1 border border-gray-300 rounded appearance-none pr-5">
              <option :value="10">10</option>
              <option :value="20">20</option>
              <option :value="50">50</option>
              <option :value="100">100</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
              <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
          </div>
          <span class="text-sm text-gray-600">mục mỗi trang</span>
        </div>

        <div class="flex items-center space-x-2">
          <button @click="goToPage(page-1)" :disabled="page<=0" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang trước">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M12.78 4.22a.75.75 0 010 1.06L8.06 10l4.72 4.72a.75.75 0 11-1.06 1.06l-5.25-5.25a.75.75 0 010-1.06l5.25-5.25a.75.75 0 011.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
          <template v-for="it in paginationItems" :key="`p-${it}-${page}-${totalPages}`">
            <button v-if="it !== '...'" @click="goToPage(it)" :disabled="it === page || totalPages <= 1" :class="['h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center text-sm', it === page ? 'bg-teal-600 text-white border-teal-600' : 'hover:bg-gray-50', (it === page || totalPages <= 1) ? 'disabled:opacity-50' : '']">{{ it + 1 }}</button>
            <span v-else class="h-8 min-w-[2.25rem] px-2 border border-transparent rounded flex items-center justify-center text-sm text-gray-400">...</span>
          </template>
          <button @click="goToPage(page+1)" :disabled="page>=totalPages-1 || totalPages<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang sau">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M7.22 15.78a.75.75 0 010-1.06L11.94 10 7.22 5.28a.75.75 0 111.06-1.06l5.25 5.25a.75.75 0 010 1.06l-5.25 5.25a.75.75 0 01-1.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
        </div>
      </div>
    </div>

    <!-- Create Modal -->
    <div v-if="showModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 w-full max-w-lg mx-4">
        <h4 class="text-lg font-semibold mb-4">Tạo bài Speaking</h4>
        <div class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Chủ đề</label>
              <input v-model="form.theme" type="text" class="w-full px-3 py-2 border rounded focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="Chủ đề" />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ đích</label>
              <div class="relative">
                <select v-model="form.targetLanguage" class="w-full px-3 py-2 border rounded appearance-none pr-10 focus:ring-2 focus:ring-teal-500 focus:border-teal-500">
                  <option value="">Chọn ngôn ngữ</option>
                  <option value="English">English</option>
                  <option value="Japanese">日本語</option>
                </select>
                <div class="absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none">
                  <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ</label>
              <div class="relative">
                <select v-model="form.level" class="w-full px-3 py-2 border rounded appearance-none pr-10 focus:ring-2 focus:ring-teal-500 focus:border-teal-500">
                  <option value="">Chọn cấp độ</option>
                  <option value="Beginner">Beginner</option>
                  <option value="A1">A1</option>
                  <option value="A2">A2</option>
                  <option value="B1">B1</option>
                  <option value="B2">B2</option>
                  <option value="C1">C1</option>
                  <option value="C2">C2</option>
                </select>
                <div class="absolute right-3 top-1/2 -translate-y-1/2 pointer-events-none">
                  <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>
          </div>
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Vai trò (phân tách bằng dấu phẩy)</label>
            <input v-model="form.rolesText" type="text" class="w-full px-3 py-2 border rounded focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="Ví dụ: USER, TUTOR, SYSTEM" />
          </div>
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Ngữ cảnh</label>
            <textarea v-model="form.context" rows="3" class="w-full px-3 py-2 border rounded focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="Mô tả ngữ cảnh, yêu cầu..."></textarea>
            <p class="mt-1 text-xs text-gray-500">Gợi ý cho người học: bối cảnh, mục tiêu cuộc hội thoại.</p>
          </div>
        </div>
        <div class="flex justify-end gap-2 mt-6">
          <button class="px-4 py-2 rounded border" @click="closeModal">Hủy</button>
          <button class="px-4 py-2 rounded bg-teal-600 text-white hover:bg-teal-700" @click="onSubmit" :disabled="saving">
            {{ saving ? 'Đang lưu...' : 'Tạo mới' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Notification Toast -->
    <NotificationToast 
      :show="showNotification"
      :type="notificationData.type"
      :title="notificationData.title"
      :message="notificationData.message"
      @close="closeNotification"
    />

    <!-- Confirm Modal -->
    <ConfirmModal
      :show="showConfirm"
      title="Xác nhận xóa"
      :message="confirmMessage"
      confirmText="Xóa"
      cancelText="Hủy"
      variant="danger"
      @confirm="confirmDelete"
      @cancel="() => showConfirm = false"
      @close="() => showConfirm = false"
    />
  </div>
</template>

<script setup>
import { ref, onMounted, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { getAllSpeakingAdmin, deleteSpeaking, createSpeaking } from '../../../services/speakingService'
import Icon from '../../icons/Icon.vue'
import ConfirmModal from '../../ConfirmModal.vue'
import NotificationToast from '../../NotificationToast.vue'

const router = useRouter()

const loading = ref(false)
const items = ref([])
const showModal = ref(false)
const saving = ref(false)
const form = ref({ theme: '', context: '', targetLanguage: '', level: '', rolesText: '' })

// Pagination and search
const page = ref(0)
const size = ref(20)
const totalItems = ref(0)
const totalPages = ref(0)
const keyword = ref('')
const sort = ref('createdAt')
const direction = ref('desc')
const viewMode = ref('list') // 'list' or 'grid'

// Confirm & Notification state
const showConfirm = ref(false)
const confirmId = ref(null)
const confirmMessage = ref('Bạn có chắc muốn xóa mục Speaking này? Hành động này không thể hoàn tác.')

const showNotification = ref(false)
const notificationData = ref({ type: 'info', title: '', message: '' })
const notify = (type, title, message) => { notificationData.value = { type, title, message }; showNotification.value = true }
const closeNotification = () => { showNotification.value = false }

async function load() {
  loading.value = true
  try {
    const resp = await getAllSpeakingAdmin(page.value, size.value, sort.value, direction.value, keyword.value)
    
    // Handle Page response structure
    if (resp?.result) {
      const pageData = resp.result
      items.value = pageData.content || pageData.data || []
      totalItems.value = pageData.totalElements || pageData.total || 0
      totalPages.value = pageData.totalPages || Math.ceil(totalItems.value / size.value)
    } else if (Array.isArray(resp)) {
      items.value = resp
      totalItems.value = resp.length
      totalPages.value = 1
    } else {
      items.value = []
      totalItems.value = 0
      totalPages.value = 0
    }
  } catch (e) {
    console.error('Failed to load speaking items', e)
    items.value = []
    totalItems.value = 0
    totalPages.value = 0
  } finally {
    loading.value = false
  }
}

function onDelete(id) {
  if (!id) return
  confirmId.value = id
  showConfirm.value = true
}

async function confirmDelete() {
  if (!confirmId.value) { showConfirm.value = false; return }
  try {
    await deleteSpeaking(confirmId.value)
    notify('success', 'Xóa thành công', 'Mục Speaking đã được xóa.')
    await load()
  } catch (e) {
    console.error('Delete speaking failed', e)
    const msg = e?.response?.data?.message || 'Không thể xóa mục Speaking. Vui lòng thử lại.'
    notify('error', 'Xóa thất bại', msg)
  } finally {
    showConfirm.value = false
    confirmId.value = null
  }
}

// Computed properties
const paginationItems = computed(() => {
  const items = []
  const current = page.value
  const total = totalPages.value
  
  if (total <= 7) {
    for (let i = 0; i < total; i++) {
      items.push(i)
    }
  } else {
    if (current <= 3) {
      for (let i = 0; i <= 4; i++) {
        items.push(i)
      }
      items.push('...')
      items.push(total - 1)
    } else if (current >= total - 4) {
      items.push(0)
      items.push('...')
      for (let i = total - 5; i < total; i++) {
        items.push(i)
      }
    } else {
      items.push(0)
      items.push('...')
      for (let i = current - 1; i <= current + 1; i++) {
        items.push(i)
      }
      items.push('...')
      items.push(total - 1)
    }
  }
  
  return items
})

// Methods
const onSort = (field) => {
  if (sort.value === field) {
    direction.value = direction.value === 'asc' ? 'desc' : 'asc'
  } else {
    sort.value = field
    direction.value = 'desc'
  }
  page.value = 0
  load()
}

const onSizeChange = () => {
  page.value = 0
  load()
}

const goToPage = (newPage) => {
  if (newPage >= 0 && newPage < totalPages.value) {
    page.value = newPage
    load()
  }
}

// Watch for keyword changes with debounce
let searchTimeout = null
watch(keyword, (newKeyword) => {
  if (searchTimeout) {
    clearTimeout(searchTimeout)
  }
  searchTimeout = setTimeout(() => {
    page.value = 0
    load()
  }, 500)
})

onMounted(load)

function openCreate() {
  form.value = { theme: '', context: '', targetLanguage: '', level: '', rolesText: '' }
  showModal.value = true
}

function closeModal() {
  showModal.value = false
}

async function onSubmit() {
  try {
    saving.value = true
    const payload = {
      theme: form.value.theme,
      context: form.value.context,
      targetLanguage: form.value.targetLanguage,
      level: form.value.level,
      roles: parseRoles(form.value.rolesText)
    }
    await createSpeaking(payload)
    showModal.value = false
    await load()
  } finally {
    saving.value = false
  }
}

function parseRoles(text) {
  if (!text) return []
  return text
    .split(',')
    .map(s => s.trim())
    .filter(Boolean)
}

function levelBadgeClass(level) {
  switch (level) {
    case 'Beginner':
      return 'bg-green-100 text-green-800'
    case 'A1':
    case 'A2':
      return 'bg-blue-100 text-blue-800'
    case 'B1':
    case 'B2':
      return 'bg-yellow-100 text-yellow-800'
    case 'C1':
    case 'C2':
      return 'bg-purple-100 text-purple-800'
    default:
      return 'bg-gray-100 text-gray-800'
  }
}

function navigateToDetail(speakingTaskId) {
  router.push(`/admin/speaking/${speakingTaskId}`)
}

function formatDate(iso) {
  if (!iso) return ''
  try {
    const d = new Date(iso)
    return d.toLocaleString()
  } catch {
    return iso
  }
}
</script>


