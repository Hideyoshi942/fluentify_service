<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Top Header Bar -->
    <div class="bg-white border-b border-gray-200 px-6 py-4">
      <div class="flex items-center justify-between">
        <!-- Left: Back Button -->
        <button 
          @click="goBack"
          class="flex items-center gap-2 text-gray-600 hover:text-gray-800 transition-colors"
        >
          <Icon name="ArrowLeftIcon" icon-class="w-5 h-5" />
          <span>Quay lại</span>
        </button>

        <!-- Center: Task Title -->
        <div class="text-center">
          <h1 class="text-lg font-semibold text-gray-800">
            Nhiệm vụ 1: 20 phút - Viết ít nhất 150 từ
          </h1>
        </div>

        <!-- Right: Timer and Controls -->
        <div class="flex items-center gap-4">
          <div :class="[
            'flex items-center gap-2',
            submitResult ? 'text-green-600' : 
            timeRemaining <= 120 ? 'text-red-600' : 'text-gray-600'
          ]">
            <Icon name="ClockIcon" icon-class="w-5 h-5" />
            <span class="font-mono text-lg">{{ formattedTime }}</span>
          </div>
          <!-- AI Tutor Toggle Button -->
          <button 
            @click="toggleSidebar"
            :class="[
              'flex items-center gap-2 px-4 py-2 rounded-lg transition-all duration-200',
              isSidebarCollapsed 
                ? 'bg-purple-600 text-white hover:bg-purple-700' 
                : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
            ]"
            :title="isSidebarCollapsed ? 'Mở AI Tutor' : 'Thu gọn AI Tutor'"
          >
            <Icon name="ChatIcon" icon-class="w-5 h-5" />
            <span class="text-sm font-medium">
              {{ isSidebarCollapsed ? 'Mở AI' : 'Thu gọn AI' }}
            </span>
          </button>
          <!-- History Button -->
          <button 
            @click="openHistory"
            :class="[
              'relative group p-2 rounded-lg transition-all duration-200',
              showHistory 
                ? 'bg-purple-100 text-purple-700 hover:bg-purple-200' 
                : 'bg-gray-100 text-gray-700 hover:bg-gray-200'
            ]"
            :title="showHistory ? 'Đóng lịch sử' : 'Mở lịch sử'"
            aria-label="Lịch sử"
          >
            <Icon name="HistoryIcon" icon-class="w-5 h-5" />
            <span 
              class="pointer-events-none absolute -bottom-9 left-1/2 -translate-x-1/2 whitespace-nowrap bg-gray-900 text-white text-xs px-2 py-1 rounded opacity-0 group-hover:opacity-100"
              role="tooltip"
            >
              {{ showHistory ? 'Đóng lịch sử' : 'Mở lịch sử' }}
            </span>
          </button>
        </div>
      </div>
    </div>

    <!-- Main Content Area -->
    <div class="flex h-[calc(100vh-80px)]">
      <!-- Left Column: Writing Task -->
      <div class="flex-1 bg-white border-r border-gray-200 overflow-y-auto">
        <div class="p-6">
          <!-- Loading State -->
          <div v-if="isLoading" class="flex justify-center py-12">
            <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-purple-600"></div>
          </div>

          <!-- Error State -->
          <div v-else-if="error" class="text-center py-12">
            <div class="text-red-500 text-lg mb-4">{{ error }}</div>
            <button 
              @click="loadWritingTask"
              class="px-4 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors"
            >
              Thử lại
            </button>
          </div>

          <!-- Task Content -->
          <div v-else-if="writingTask" class="space-y-6">
            <!-- Instructions -->
            <div>
              <h2 class="text-lg font-semibold text-gray-800 mb-4">Nhiệm vụ viết</h2>
              <p class="text-gray-700 leading-relaxed">
                {{ writingTask.description }}
              </p>
            </div>

            <!-- Graph/Image -->
            <div class="bg-gray-50 rounded-lg p-6">
              <h3 class="text-md font-medium text-gray-800 mb-4">
                {{ writingTask.title || 'Data Visualization' }}
              </h3>
              
              <!-- Image Display -->
              <div v-if="writingTask.imageUrl && isValidImageUrl" class="relative">
                <div class="flex justify-center">
                  <img 
                    :src="writingTask.imageUrl" 
                    :alt="writingTask.title || 'Task Image'"
                    class="max-w-full h-auto max-h-96 rounded-lg shadow-sm border border-gray-200 object-contain"
                    @error="handleImageError"
                    @load="handleImageLoad"
                    loading="lazy"
                  />
                </div>
                <!-- Loading overlay -->
                <div v-if="imageLoading" class="absolute inset-0 flex items-center justify-center bg-white bg-opacity-75 rounded-lg">
                  <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-purple-600"></div>
                </div>
                <!-- Error overlay -->
                <div v-if="imageError" class="absolute inset-0 flex items-center justify-center bg-red-50 rounded-lg">
                  <div class="text-center text-red-500">
                    <Icon name="PhotoIcon" icon-class="w-12 h-12 mx-auto mb-2" />
                    <p class="text-sm">Không thể tải ảnh</p>
                    <button 
                      @click="retryImageLoad"
                      class="mt-2 px-3 py-1 text-xs bg-red-100 text-red-700 rounded hover:bg-red-200"
                    >
                      Thử lại
                    </button>
                  </div>
                </div>
              </div>

              <!-- Placeholder when no image -->
              <div v-else class="h-64 bg-white rounded border border-gray-200 flex items-center justify-center text-gray-500">
                <div class="text-center">
                  <Icon name="ChartBarIcon" icon-class="w-12 h-12 mx-auto mb-2 text-gray-300" />
                  <p class="text-sm">Không có ảnh để hiển thị</p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Center Column: Your Answer / Results -->
      <div class="flex-1 bg-white border-r border-gray-200 overflow-y-auto">
        <div class="p-6">
          <!-- Writing Editor (when not submitted) -->
          <div v-if="!submitResult">
            <h2 class="text-lg font-semibold text-gray-800 mb-4">Câu trả lời của bạn</h2>
            
            <!-- Writing Editor -->
            <div class="space-y-4">
              <textarea
                v-model="userWriting"
                placeholder="Viết câu trả lời của bạn ở đây..."
                rows="20"
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent resize-none text-gray-700"
              ></textarea>
              
              <!-- Word Count -->
              <div class="text-sm text-gray-500">
                Số lượng từ: {{ wordCount }}
              </div>
            </div>

            <!-- Action Buttons -->
            <div class="flex gap-3 mt-6">
              <button
                @click="submitWriting"
                :disabled="!userWriting.trim() || isSubmitting"
                class="flex-1 px-4 py-3 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2"
              >
                <div v-if="isSubmitting" class="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
                {{ isSubmitting ? 'Đang nộp bài...' : 'Nộp bài' }}
              </button>
            </div>
          </div>

          <!-- Results (when submitted) -->
          <div v-else class="space-y-6">
            <div class="flex items-center justify-between">
              <h2 class="text-lg font-semibold text-gray-800">Kết quả bài viết</h2>
              <button
                @click="resetWriting"
                class="px-4 py-2 bg-gray-100 text-gray-700 rounded-lg hover:bg-gray-200 transition-colors text-sm"
              >
                Viết lại
              </button>
            </div>

            <!-- Score / Level Summary -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div v-if="submitResult.score" class="bg-gradient-to-r from-purple-500 to-blue-500 text-white p-6 rounded-lg">
                <div class="text-center">
                  <div class="text-3xl font-bold mb-2">{{ submitResult.score }}</div>
                  <div class="text-purple-100">Điểm số</div>
                </div>
              </div>
              <div v-if="submitResult.level" class="bg-gradient-to-r from-emerald-500 to-teal-500 text-white p-6 rounded-lg">
                <div class="text-center">
                  <div class="text-3xl font-bold mb-2">{{ submitResult.level }}</div>
                  <div class="text-emerald-100">Trình độ</div>
                </div>
              </div>
            </div>

            <!-- Feedback (strengths & weaknesses) -->
            <div class="bg-blue-50 border border-blue-200 rounded-lg p-4">
              <h3 class="text-md font-semibold text-blue-800 mb-3 flex items-center gap-2">
                <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-5 h-5" />
                Nhận xét (điểm mạnh & điểm yếu)
              </h3>
              <p class="text-blue-700 leading-relaxed">{{ submitResult.feedback }}</p>
            </div>

            <!-- Corrections (liệt kê lỗi & giải thích ngắn) -->
            <div v-if="submitResult.corrections" class="bg-yellow-50 border border-yellow-200 rounded-lg p-4 whitespace-pre-wrap">
              <h3 class="text-md font-semibold text-yellow-800 mb-3 flex items-center gap-2">
                <Icon name="ExclamationTriangleIcon" icon-class="w-5 h-5" />
                Sửa lỗi
              </h3>
              <p class="text-yellow-700 leading-relaxed">{{ submitResult.corrections }}</p>
            </div>

            <!-- Rewritten Version (bản viết lại tự nhiên hơn) -->
            <div class="bg-green-50 border border-green-200 rounded-lg p-4" v-if="submitResult.rewritten">
              <h3 class="text-md font-semibold text-green-800 mb-3 flex items-center gap-2">
                <Icon name="PencilIcon" icon-class="w-5 h-5" />
                Phiên bản được cải thiện
              </h3>
              <div class="text-green-700 leading-relaxed whitespace-pre-wrap">{{ submitResult.rewritten }}</div>
            </div>
          </div>
        </div>
      </div>

      <!-- Right Column: AI Tutor -->
      <div v-if="!isSidebarCollapsed" class="bg-white overflow-y-auto transition-all duration-300 w-80">
        <div class="p-6 h-full flex flex-col">
          <!-- AI Tutor Header -->
          <div class="flex items-center gap-3 mb-6">
            <div class="w-8 h-8 bg-purple-600 rounded-full flex items-center justify-center">
              <Icon name="ChatIcon" icon-class="w-5 h-5 text-white" />
            </div>
            <h3 class="text-lg font-semibold text-gray-800">AI Trợ lý</h3>
          </div>

          <!-- Chat View -->
          <div class="flex-1 flex flex-col">
            <!-- Welcome Message -->
            <div class="mb-6 p-4 bg-gray-50 rounded-lg">
              <p class="text-gray-700 text-sm">
                Xin chào! Tôi là trợ lý học tập của bạn. Cần giúp gì cho nhiệm vụ viết? Hãy đặt câu hỏi nhé.
              </p>
            </div>

            <!-- Chat Messages -->
            <div class="flex-1 overflow-y-auto mb-4">
              <div v-if="chatMessages.length === 0" class="text-center text-gray-500 text-sm py-8">
                Chưa có cuộc trò chuyện nào. Hãy bắt đầu bằng cách hỏi AI!
              </div>
              <div v-else class="space-y-3">
                <div 
                  v-for="message in chatMessages" 
                  :key="message.id"
                  :class="[
                    'p-3 rounded-lg text-sm',
                    message.type === 'user' 
                      ? 'bg-purple-100 text-purple-800 ml-4' 
                      : 'bg-gray-100 text-gray-800 mr-4'
                  ]"
                >
                  <div class="font-medium mb-1">
                    {{ message.type === 'user' ? 'Bạn' : 'AI Trợ lý' }}
                  </div>
                  <div class="whitespace-pre-wrap">{{ message.content }}</div>
                  <div class="text-xs opacity-70 mt-1">
                    {{ new Date(message.timestamp).toLocaleTimeString('vi-VN') }}
                  </div>
                </div>
              </div>
              
              <!-- Loading indicator -->
              <div v-if="isAILoading" class="text-center py-4">
                <div class="inline-flex items-center gap-2 text-sm text-gray-500">
                  <div class="animate-spin rounded-full h-4 w-4 border-b-2 border-purple-600"></div>
                  AI đang suy nghĩ...
                </div>
              </div>
            </div>

            <!-- Quick Help Buttons -->
            <div class="mb-4">
              <h4 class="text-xs font-medium text-gray-600 mb-2">Gợi ý nhanh</h4>
              <div class="grid grid-cols-1 gap-1">
                <button 
                  v-for="helpOption in helpOptions"
                  :key="helpOption.id"
                  @click="askAI(helpOption.prompt)"
                  :disabled="isAILoading"
                  class="w-full p-1.5 text-left bg-gray-50 hover:bg-gray-100 rounded transition-colors text-xs text-gray-600 disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {{ helpOption.label }}
                </button>
              </div>
            </div>

            <!-- Chat Input -->
            <div class="mt-auto">
              <div class="relative">
                <input
                  v-model="chatInput"
                  @keyup.enter="sendMessage"
                  :disabled="isAILoading"
                  placeholder="Hỏi AI bất cứ điều gì..."
                  class="w-full px-4 py-3 pr-12 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent text-sm disabled:opacity-50 disabled:cursor-not-allowed"
                />
                <button 
                  @click="sendMessage"
                  :disabled="isAILoading || !chatInput.trim()"
                  class="absolute right-3 top-1/2 transform -translate-y-1/2 text-purple-600 hover:text-purple-700 disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  <Icon name="PaperAirplaneIcon" icon-class="w-5 h-5" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- History Sidebar -->
      <div v-if="showHistory" class="bg-white overflow-y-auto transition-all duration-300 w-80 border-l border-gray-200">
        <div class="p-6 h-full flex flex-col">
          <!-- History Header -->
          <div class="flex items-center gap-3 mb-6">
            <div class="w-8 h-8 bg-blue-600 rounded-full flex items-center justify-center">
              <Icon name="ClockIcon" icon-class="w-5 h-5 text-white" />
            </div>
            <h3 class="text-lg font-semibold text-gray-800">Lịch sử viết</h3>
          </div>

          <!-- History Detail View -->
          <div v-if="showHistoryDetail" class="flex-1 overflow-y-auto">
            <!-- Back Button -->
            <div class="mb-4">
              <button 
                @click="goBackToHistoryList"
                class="flex items-center gap-2 text-gray-600 hover:text-gray-800 transition-colors text-sm"
              >
                <Icon name="ArrowLeftIcon" icon-class="w-4 h-4" />
                <span>Quay lại danh sách</span>
              </button>
            </div>

            <!-- Detail Loading State -->
            <div v-if="isHistoryDetailLoading" class="flex justify-center py-8">
              <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
            </div>

            <!-- Detail Content -->
            <div v-else-if="selectedHistoryItem" class="space-y-4">
              <!-- Turn Header -->
              <div class="flex items-center justify-between mb-4">
                <div class="flex items-center gap-2">
                  <span class="text-sm font-medium text-gray-600">Chi tiết lần viết</span>
                  <span class="text-xs text-gray-500">
                    {{ new Date(selectedHistoryItem.createdAt).toLocaleString('vi-VN') }}
                  </span>
                </div>
                <div v-if="selectedHistoryItem.score || selectedHistoryItem.level" class="flex items-center gap-2">
                  <span v-if="selectedHistoryItem.score" class="px-2 py-1 bg-purple-100 text-purple-700 text-xs rounded">
                    {{ selectedHistoryItem.score }}
                  </span>
                  <span v-if="selectedHistoryItem.level" class="px-2 py-1 bg-emerald-100 text-emerald-700 text-xs rounded">
                    {{ selectedHistoryItem.level }}
                  </span>
                </div>
              </div>

              <!-- User Message -->
              <div v-if="selectedHistoryItem.message" class="mb-4">
                <div class="text-sm font-medium text-gray-600 mb-2">Bài viết của bạn:</div>
                <div class="text-sm text-gray-800 bg-white p-4 rounded border">
                  {{ selectedHistoryItem.message }}
                </div>
              </div>

              <!-- Feedback -->
              <div v-if="selectedHistoryItem.feedback" class="mb-4">
                <div class="text-sm font-medium text-blue-600 mb-2 flex items-center gap-2">
                  <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4" />
                  Nhận xét
                </div>
                <div class="text-sm text-blue-700 bg-blue-50 p-3 rounded">
                  {{ selectedHistoryItem.feedback }}
                </div>
              </div>

              <!-- Corrections -->
              <div v-if="selectedHistoryItem.corrections" class="mb-4">
                <div class="text-sm font-medium text-yellow-600 mb-2 flex items-center gap-2">
                  <Icon name="ExclamationTriangleIcon" icon-class="w-4 h-4" />
                  Sửa lỗi
                </div>
                <div class="text-sm text-yellow-700 bg-yellow-50 p-3 rounded whitespace-pre-wrap">
                  {{ selectedHistoryItem.corrections }}
                </div>
              </div>

              <!-- Rewritten Version -->
              <div v-if="selectedHistoryItem.rewritten">
                <div class="text-sm font-medium text-green-600 mb-2 flex items-center gap-2">
                  <Icon name="PencilIcon" icon-class="w-4 h-4" />
                  Phiên bản cải thiện
                </div>
                <div class="text-sm text-green-700 bg-green-50 p-3 rounded whitespace-pre-wrap">
                  {{ selectedHistoryItem.rewritten }}
                </div>
              </div>
            </div>
          </div>

          <!-- History List View -->
          <div v-else class="flex-1 overflow-y-auto">
            <!-- Loading State -->
            <div v-if="isHistoryLoading" class="flex justify-center py-8">
              <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
            </div>

            <!-- Empty State -->
            <div v-else-if="writingHistory.length === 0" class="text-center text-gray-500 text-sm py-8">
              <Icon name="DocumentTextIcon" icon-class="w-12 h-12 mx-auto mb-3 text-gray-300" />
              <p>Chưa có lịch sử viết nào</p>
            </div>

            <!-- History List -->
            <div v-else class="space-y-3">
              <div 
                v-for="(turn, index) in writingHistory" 
                :key="turn.id"
                @click="loadWritingHistoryDetail(turn.id)"
                class="border border-gray-200 rounded-lg p-4 bg-gray-50 hover:bg-gray-100 cursor-pointer transition-colors"
              >
                <!-- Turn Header -->
                <div class="flex items-center justify-between mb-2">
                  <div class="flex items-center gap-2">
                    <span class="text-sm font-medium text-gray-600">Lần {{ index + 1 }}</span>
                    <span class="text-xs text-gray-500">
                      {{ new Date(turn.createdAt).toLocaleString('vi-VN') }}
                    </span>
                  </div>
                  <div v-if="turn.score || turn.level" class="flex items-center gap-2">
                    <span v-if="turn.score" class="px-2 py-1 bg-purple-100 text-purple-700 text-xs rounded">
                      {{ turn.score }}
                    </span>
                    <span v-if="turn.level" class="px-2 py-1 bg-emerald-100 text-emerald-700 text-xs rounded">
                      {{ turn.level }}
                    </span>
                  </div>
                </div>

                <!-- Preview of User Message -->
                <div v-if="turn.message" class="mb-2">
                  <div class="text-xs font-medium text-gray-600 mb-1">Bài viết:</div>
                  <div class="text-xs text-gray-700 bg-white p-2 rounded border line-clamp-2">
                    {{ turn.message.length > 100 ? turn.message.substring(0, 100) + '...' : turn.message }}
                  </div>
                </div>

                <!-- Click hint -->
                <div class="text-xs text-gray-500 flex items-center gap-1 mt-2">
                  <Icon name="EyeIcon" icon-class="w-3 h-3" />
                  <span>Nhấn để xem chi tiết</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Help Modal -->
    <div v-if="showHelpModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg shadow-xl max-w-md w-full mx-4 p-6">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-800">Trợ giúp viết</h3>
          <button @click="showHelpModal = false" class="text-gray-400 hover:text-gray-600">
            <Icon name="XMarkIcon" icon-class="w-6 h-6" />
          </button>
        </div>
        <p class="text-gray-600 mb-4">
          Dưới đây là một vài gợi ý để bạn làm tốt nhiệm vụ viết:
        </p>
        <ul class="text-sm text-gray-600 space-y-2">
          <li>• Đọc kỹ yêu cầu đề bài</li>
          <li>• Xác định các xu hướng chính trong dữ liệu</li>
          <li>• Dùng từ vựng phù hợp để mô tả xu hướng</li>
          <li>• So sánh khi phù hợp</li>
          <li>• Viết ít nhất 150 từ</li>
        </ul>
        <button 
          @click="showHelpModal = false"
          class="w-full mt-4 px-4 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors"
        >
          Đã hiểu!
        </button>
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
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted, watch, nextTick } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getWritingTaskById, askAI as askAIService, submitWriting as submitWritingService, getWritingHistory, getWritingHistoryById } from '../services/aiService'

const router = useRouter()
const route = useRoute()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// State
const writingTask = ref(null)
const isLoading = ref(false)
const error = ref(null)
const userWriting = ref('')
const showHelpModal = ref(false)
const chatInput = ref('')
const timeRemaining = ref(20 * 60) // 20 minutes in seconds
const timerInterval = ref(null)
const imageLoading = ref(false)
const imageError = ref(false)
const isSidebarCollapsed = ref(false)
const conversationId = ref(null)
const currentConversationId = ref(null)
const chatMessages = ref([])
const isAILoading = ref(false)
const isSubmitting = ref(false)
const submitResult = ref(null)
const showHistory = ref(false)
const writingHistory = ref([])
const isHistoryLoading = ref(false)
const selectedHistoryItem = ref(null)
const isHistoryDetailLoading = ref(false)
const showHistoryDetail = ref(false)

// Help options for AI tutor (translated)
const helpOptions = ref([
  { id: 1, label: 'Bắt đầu như thế nào?', prompt: 'Hãy hướng dẫn tôi cách bắt đầu bài viết này.' },
  { id: 2, label: 'Từ vựng hữu ích', prompt: 'Tôi nên dùng những từ vựng nào để mô tả xu hướng?' },
  { id: 3, label: 'Gợi ý ý tưởng', prompt: 'Bạn có thể gợi ý cho tôi một số ý tưởng cho nhiệm vụ viết này không?' },
  { id: 4, label: 'Hướng dẫn nội dung', prompt: 'Tôi nên bao gồm những phần nào trong câu trả lời của mình?' },
  { id: 5, label: 'Bài mẫu', prompt: 'Bạn có thể cung cấp một bài mẫu tham khảo không?' }
])

// User profile data
const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || 'User',
      level: userStore.userLevel || 'Beginner',
      xp: userStore.userProgress || 0,
      avatar: userStore.userAvatar || 'https://randomuser.me/api/portraits/men/32.jpg',
      lastStudyDate: new Date()
    }
  }
  return {
    name: 'Alex Johnson',
    level: 'Intermediate',
    xp: 2840,
    avatar: 'https://randomuser.me/api/portraits/men/32.jpg',
    lastStudyDate: new Date()
  }
})

const learningStreak = computed(() => userStore.userStreak || 12)

// Computed properties
const wordCount = computed(() => {
  return userWriting.value.trim() ? userWriting.value.trim().split(/\s+/).length : 0
})

const characterCount = computed(() => {
  return userWriting.value.length
})

const formattedTime = computed(() => {
  if (submitResult.value) {
    return 'Hoàn thành'
  }
  const minutes = Math.floor(timeRemaining.value / 60)
  const seconds = timeRemaining.value % 60
  return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
})

const isValidImageUrl = computed(() => {
  if (!writingTask.value?.imageUrl) return false
  try {
    new URL(writingTask.value.imageUrl)
    return true
  } catch {
    return false
  }
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Helper functions (same as AILearning.vue)
const getTaskIcon = (taskType) => {
  const iconMap = {
    'Bar Chart': 'ChartBarIcon',
    'Line Graph': 'ChartLineIcon',
    'Maps': 'MapIcon',
    'Multiple Graph': 'ChartPieIcon',
    'Pie Chart': 'ChartPieIcon',
    'Process Diagram': 'FlowChartIcon',
    'Table': 'TableCellsIcon',
    'Other': 'DocumentTextIcon'
  }
  return iconMap[taskType] || 'DocumentTextIcon'
}

const getTaskIconBg = (taskType) => {
  const bgMap = {
    'Bar Chart': 'bg-blue-500',
    'Line Graph': 'bg-green-500',
    'Maps': 'bg-red-500', 
    'Multiple Graph': 'bg-purple-500',
    'Pie Chart': 'bg-orange-500',
    'Process Diagram': 'bg-indigo-500',
    'Table': 'bg-gray-500',
    'Other': 'bg-teal-500'
  }
  return bgMap[taskType] || 'bg-blue-500'
}

const formatDate = (dateString) => {
  if (!dateString) return ''
  const date = new Date(dateString)
  return date.toLocaleDateString('vi-VN', {
    year: 'numeric',
    month: 'long',
    day: 'numeric'
  })
}

// Methods
const loadWritingTask = async () => {
  const taskId = route.params.id
  if (!taskId) {
    error.value = 'Không tìm thấy ID nhiệm vụ'
    return
  }

  try {
    isLoading.value = true
    error.value = null
    imageError.value = false
    imageLoading.value = false
    
    const response = await getWritingTaskById(taskId)
    
    if (response.code === 0 && response.result) {
      writingTask.value = response.result
      console.log('Writing task loaded:', response.result)
      console.log('Image URL:', response.result.imageUrl)
      // Start loading image if URL exists
      if (response.result.imageUrl) {
        imageLoading.value = true
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin nhiệm vụ')
    }
  } catch (err) {
    console.error('Error loading writing task:', err)
    error.value = 'Không thể tải thông tin nhiệm vụ. Vui lòng thử lại.'
  } finally {
    isLoading.value = false
  }
}

const goBack = () => {
  router.push('/ai-learning')
}

const saveDraft = () => {
  // Save to localStorage
  localStorage.setItem(`writing_draft_${route.params.id}`, userWriting.value)
  showSuccessNotification('Thành công', 'Đã lưu nháp!')
}

const submitWriting = async () => {
  if (!userWriting.value.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập nội dung bài viết trước khi nộp!')
    return
  }

  try {
    isSubmitting.value = true
    
    // Generate conversation ID if not exists
    if (!currentConversationId.value) {
      currentConversationId.value = generateConversationId()
      localStorage.setItem(`writing_conversation_${route.params.id}`, currentConversationId.value)
    }
    
    // Prepare image file if exists
    let imageFile = null
    if (writingTask.value?.imageUrl) {
      try {
        const response = await fetch(writingTask.value.imageUrl)
        const blob = await response.blob()
        imageFile = new File([blob], 'task-image.jpg', { type: blob.type })
      } catch (error) {
        console.warn('Could not convert image URL to file:', error)
      }
    }
    
    // Call API
    const response = await submitWritingService(
      writingTask.value?.description || '', // question = writing task description
      userWriting.value, // message = user's writing content
      imageFile, // image = writing task image as file
      currentConversationId.value, // conversationId = generated conversation ID
      writingTask.value?.id || route.params.id // writingId
    )
    
    if (response.code === 0 && response.result) {
      submitResult.value = response.result
      // Stop timer when submission is successful
      stopTimer()
      showSuccessNotification('Thành công', 'Đã nộp bài và nhận được kết quả!')
    } else {
      throw new Error(response.message || 'Không thể nộp bài')
    }
  } catch (error) {
    console.error('Error submitting writing:', error)
    showErrorNotification('Lỗi', 'Không thể nộp bài. Vui lòng thử lại.')
  } finally {
    isSubmitting.value = false
  }
}

const uploadFile = () => {
  // TODO: Implement file upload
  console.log('Upload file clicked')
  showSuccessNotification('Thông báo', 'Tính năng upload file sẽ được triển khai!')
}

const askAI = async (userMessage) => {
  try {
    isAILoading.value = true
    
    // Generate conversation ID if not exists
    if (!currentConversationId.value) {
      currentConversationId.value = generateConversationId()
      // Save to localStorage
      localStorage.setItem(`writing_conversation_${route.params.id}`, currentConversationId.value)
    }
    
    // Add user message to chat
    const userChatMessage = {
      id: Date.now(),
      type: 'user',
      content: userMessage,
      timestamp: new Date()
    }
    chatMessages.value.push(userChatMessage)
    
    // Prepare image file if exists
    let imageFile = null
    if (writingTask.value?.imageUrl) {
      try {
        // Convert image URL to File object
        const response = await fetch(writingTask.value.imageUrl)
        const blob = await response.blob()
        imageFile = new File([blob], 'task-image.jpg', { type: blob.type })
      } catch (error) {
        console.warn('Could not convert image URL to file:', error)
      }
    }
    
    // Call API with correct parameters
    const response = await askAIService(
      writingTask.value?.description || '', // question = writing task description
      userMessage, // message = user input
      imageFile,   // image = writing task image as file
      currentConversationId.value // conversationId = generated conversation ID
    )
    
    if (response.code === 0 && response.result) {
      // Add AI response to chat
      const aiMessage = {
        id: Date.now() + 1,
        type: 'ai',
        content: response.result.message,
        timestamp: new Date()
      }
      chatMessages.value.push(aiMessage)
      
      // Update conversation ID if provided by server
      if (response.result.conversationId) {
        currentConversationId.value = response.result.conversationId
        // Save to localStorage
        localStorage.setItem(`writing_conversation_${route.params.id}`, currentConversationId.value)
      }
      
      showSuccessNotification('AI Tutor', 'Đã nhận được phản hồi từ AI!')
    } else {
      throw new Error(response.message || 'Không thể nhận phản hồi từ AI')
    }
  } catch (error) {
    console.error('Error asking AI:', error)
    showErrorNotification('Lỗi', 'Không thể gửi câu hỏi đến AI. Vui lòng thử lại.')
  } finally {
    isAILoading.value = false
  }
}

const sendMessage = () => {
  if (chatInput.value.trim()) {
    askAI(chatInput.value)
    chatInput.value = ''
  }
}

const scrollToBottom = () => {
  const chatContainer = document.querySelector('.overflow-y-auto')
  if (chatContainer) {
    chatContainer.scrollTop = chatContainer.scrollHeight
  }
}

const generateConversationId = () => {
  // Generate a unique conversation ID
  return `conv_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
}

const resetWriting = () => {
  // Reset to writing mode
  submitResult.value = null
  // Reset timer to initial value (20 minutes)
  timeRemaining.value = 20 * 60
  // Restart timer
  startTimer()
}

const startTimer = () => {
  timerInterval.value = setInterval(() => {
    if (timeRemaining.value > 0) {
      timeRemaining.value--
      
      // Warning notifications
      if (timeRemaining.value === 5 * 60) { // 5 minutes left
        showSuccessNotification('Cảnh báo', 'Còn 5 phút nữa!')
      } else if (timeRemaining.value === 60) { // 1 minute left
        showSuccessNotification('Cảnh báo', 'Còn 1 phút nữa!')
      }
    } else {
      // Time's up - auto submit
      clearInterval(timerInterval.value)
      if (userWriting.value.trim() && !submitResult.value) {
        showSuccessNotification('Hết giờ', 'Thời gian làm bài đã hết! Tự động nộp bài...')
        submitWriting()
      } else {
        showSuccessNotification('Hết giờ', 'Thời gian làm bài đã hết!')
      }
    }
  }, 1000)
}

const stopTimer = () => {
  if (timerInterval.value) {
    clearInterval(timerInterval.value)
    timerInterval.value = null
  }
}

// Image handling methods
const handleImageLoad = () => {
  imageLoading.value = false
  imageError.value = false
}

const handleImageError = () => {
  imageLoading.value = false
  imageError.value = true
  console.error('Failed to load image:', writingTask.value?.imageUrl)
}

const retryImageLoad = () => {
  imageError.value = false
  imageLoading.value = true
  // Force reload by updating the src
  const img = document.querySelector('img[alt*="Task Image"]')
  if (img && writingTask.value?.imageUrl) {
    img.src = writingTask.value.imageUrl + '?retry=' + Date.now()
  }
}

const toggleSidebar = () => {
  isSidebarCollapsed.value = !isSidebarCollapsed.value
  // Save state to localStorage
  localStorage.setItem('writing_sidebar_collapsed', isSidebarCollapsed.value.toString())
}

const openHistory = async () => {
  if (showHistory.value) {
    // Toggle off history sidebar
    showHistory.value = false
    showHistoryDetail.value = false
    selectedHistoryItem.value = null
  } else {
    // Toggle on history sidebar
    showHistory.value = true
    showHistoryDetail.value = false
    selectedHistoryItem.value = null
    await loadWritingHistory()
  }
}

const loadWritingHistory = async () => {
  const writingId = writingTask.value?.id || route.params.id
  if (!writingId) {
    showErrorNotification('Lỗi', 'Không tìm thấy ID nhiệm vụ')
    return
  }

  try {
    isHistoryLoading.value = true
    const response = await getWritingHistory(writingId)
    
    if (response.code === 0 && response.result) {
      writingHistory.value = response.result
      console.log('Writing history loaded:', response.result)
    } else {
      throw new Error(response.message || 'Không thể tải lịch sử')
    }
  } catch (error) {
    console.error('Error loading writing history:', error)
    showErrorNotification('Lỗi', 'Không thể tải lịch sử. Vui lòng thử lại.')
  } finally {
    isHistoryLoading.value = false
  }
}

const loadWritingHistoryDetail = async (turnId) => {
  try {
    isHistoryDetailLoading.value = true
    const response = await getWritingHistoryById(turnId)
    
    if (response.code === 0 && response.result) {
      selectedHistoryItem.value = response.result
      showHistoryDetail.value = true
      console.log('Writing history detail loaded:', response.result)
    } else {
      throw new Error(response.message || 'Không thể tải chi tiết lịch sử')
    }
  } catch (error) {
    console.error('Error loading writing history detail:', error)
    showErrorNotification('Lỗi', 'Không thể tải chi tiết lịch sử. Vui lòng thử lại.')
  } finally {
    isHistoryDetailLoading.value = false
  }
}

const goBackToHistoryList = () => {
  showHistoryDetail.value = false
  selectedHistoryItem.value = null
}


const showSuccessNotification = (title, message) => {
  notificationData.value = {
    type: 'success',
    title,
    message
  }
  showNotification.value = true
}

const showErrorNotification = (title, message) => {
  notificationData.value = {
    type: 'error',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Event handlers
const handleLogout = () => {
  removeToken()
  userStore.clearUser()
  router.push('/login')
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  notificationStore.markAsRead(notification.id)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read')
  notificationStore.markAllAsRead()
}

const handleViewAllNotifications = () => {
  console.log('View all notifications')
}

const toggleNotifications = () => {
  console.log('Toggle notifications')
}

// Lifecycle
onMounted(async () => {
  await loadWritingTask()
  
  // Load draft if exists
  const draft = localStorage.getItem(`writing_draft_${route.params.id}`)
  if (draft) {
    userWriting.value = draft
  }
  
  // Load sidebar state
  const savedSidebarState = localStorage.getItem('writing_sidebar_collapsed')
  if (savedSidebarState !== null) {
    isSidebarCollapsed.value = savedSidebarState === 'true'
  }
  
  // Load conversation ID if exists
  const savedConversationId = localStorage.getItem(`writing_conversation_${route.params.id}`)
  if (savedConversationId) {
    currentConversationId.value = savedConversationId
  }
  
  
  // Start timer
  startTimer()
})

// Watch for new messages and auto-scroll
watch(chatMessages, async () => {
  await nextTick()
  scrollToBottom()
}, { deep: true })

// Cleanup on unmount
onUnmounted(() => {
  stopTimer()
})
</script>

<style scoped>
/* Custom animations */
@keyframes fade-in {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.animate-fade-in {
  animation: fade-in 0.7s cubic-bezier(0.4,0,0.2,1);
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
