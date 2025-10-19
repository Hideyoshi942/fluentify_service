<template>
  <div class="min-h-screen bg-gray-50">
    <div class="w-full px-4 lg:px-8 py-4 lg:py-6">
      <!-- Header with Back Button -->
      <div class="flex items-center mb-6">
        <button @click="$router.back()" class="inline-flex items-center px-3 py-1.5 rounded-full bg-white shadow-sm ring-1 ring-gray-200 text-gray-700 hover:bg-gray-50 hover:text-gray-900 transition">
          <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
          </svg>
          Quay lại
        </button>
        <div class="flex-1 h-px bg-gradient-to-r from-gray-200 via-gray-100 to-gray-200 ml-4"></div>
        <!-- History Button aligned right -->
        <button 
          @click="openHistory"
          :class="[
            'relative group ml-4 p-2 rounded-full shadow-sm ring-1 transition',
            showHistory 
              ? 'bg-blue-100 text-blue-700 ring-blue-200 hover:bg-blue-200' 
              : 'bg-white text-gray-700 ring-gray-200 hover:bg-gray-50 hover:text-gray-900'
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

      <div v-if="isLoading" class="text-gray-500 text-center">Đang tải...</div>
      <div v-else-if="error" class="text-red-600 text-center">{{ error }}</div>
      <div v-else class="flex gap-6 h-[calc(100vh-7rem)] min-h-0">
        <!-- Left: Speaking Content + Audio Recording -->
        <div class="flex-1 space-y-6 min-w-0">
          <!-- Speaking Content -->
          <div class="bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6">
            <div class="flex flex-wrap gap-2 mb-4">
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-800">{{ speaking?.theme }}</span>
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800">{{ speaking?.targetLanguage }}</span>
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-purple-100 text-purple-800">{{ speaking?.level }}</span>
              <span v-if="speaking?.createdAt" class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-emerald-50 text-emerald-700">{{ formatDate(speaking?.createdAt) }}</span>
            </div>
            <div class="flex items-center mb-3 text-gray-500">
              <svg class="w-5 h-5 mr-2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M8 9l4-4 4 4m0 6l-4 4-4-4"/></svg>
              <h2 class="text-lg font-semibold text-gray-900">Nhiệm vụ nói</h2>
            </div>
            <div class="prose prose-sm max-w-none text-gray-700 whitespace-pre-line">{{ speaking?.context }}</div>
          </div>

          <!-- Audio Recording Section -->
          <div class="bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6">
            <div class="flex items-center justify-between mb-4">
              <h3 class="text-lg font-semibold text-gray-900">Nói với AI</h3>
              <span :class="['px-2.5 py-1 rounded-full text-xs font-medium', isRecording ? 'bg-red-50 text-red-700 ring-1 ring-red-100' : 'bg-gray-100 text-gray-700']">{{ isRecording ? 'Đang nói' : 'Idle' }}</span>
            </div>
            <!-- Role Selector (from API roles) -->
            <div class="mb-4" v-if="availableRoles.length">
              <label class="block text-sm font-medium text-gray-700 mb-2">Vai trò AI</label>
              <div class="flex flex-wrap gap-2">
                <button
                  v-for="(roleOpt, idx) in availableRoles"
                  :key="`role-${idx}`"
                  type="button"
                  @click="selectedRole = String(roleOpt)"
                  :class="['px-3 py-1.5 rounded-full text-sm border', selectedRole === roleOpt ? 'bg-teal-600 text-white border-teal-600' : 'bg-white text-gray-700 border-gray-300 hover:bg-gray-50']"
                >
                  {{ roleOpt }}
                </button>
              </div>
            </div>
            
            <!-- Recording Controls -->
            <div class="flex flex-col items-center space-y-4">
              <button @click="toggleRecording" :class="['w-20 h-20 rounded-full flex items-center justify-center text-white shadow-lg transition transform ring-4', isRecording ? 'bg-red-500 hover:bg-red-600 scale-105 ring-red-100' : 'bg-gradient-to-br from-blue-500 to-purple-500 hover:opacity-90 ring-indigo-100']">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path v-if="!isRecording" d="M12 1a3 3 0 00-3 3v7a3 3 0 006 0V4a3 3 0 00-3-3z"/>
                  <path v-if="!isRecording" d="M19 10v2a7 7 0 01-14 0v-2"/>
                  <line v-if="!isRecording" x1="12" y1="19" x2="12" y2="23"/>
                  <line v-if="!isRecording" x1="8" y1="23" x2="16" y2="23"/>
                  <circle v-else cx="12" cy="12" r="6" />
                </svg>
              </button>

              <div class="text-center">
                <p class="text-gray-700">{{ isRecording ? 'Đang nói...' : 'Bấm vào microphone để nói' }}</p>
                <div v-if="isRecording" class="mt-2 px-4 py-2 rounded-full bg-red-100 text-red-800 font-mono">{{ mm }}:{{ ss }}</div>
              </div>

              <!-- Audio Playback -->
              <div v-if="audioBlob" class="w-full max-w-md">
                <div class="bg-gray-50 rounded-xl p-4 ring-1 ring-gray-100">
                  <p class="text-sm text-gray-600 mb-2">Bạn đã nói:</p>
                  <audio :src="audioUrl" controls class="w-full"></audio>
                  <div class="mt-3 flex flex-wrap gap-2">
                    <button @click="submitVoiceTurn" :disabled="isSaving" class="inline-flex items-center px-3 py-2 bg-emerald-600 text-white rounded-md hover:bg-emerald-700 disabled:opacity-50 text-sm">
                      <svg class="w-4 h-4 mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>
                      {{ isSaving ? 'Đang gửi...' : 'Đồng ý' }}
                    </button>
                    <button @click="deleteRecording" class="inline-flex items-center px-3 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 text-sm">
                      <svg class="w-4 h-4 mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
                      Thu âm lại
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Right: Chat with AI -->
        <div class="w-96 bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6 flex flex-col h-full min-h-0 overflow-hidden">
          <div class="flex items-center justify-between mb-4">
            <h3 class="text-lg font-semibold text-gray-900">Trò chuyện với AI</h3>
            <span class="text-xs text-gray-500">Nhấn Enter để gửi</span>
          </div>
          
          <!-- Chat Messages -->
          <div ref="chatBox" class="flex-1 h-0 overflow-y-auto scroll-smooth border rounded-xl p-4 mb-4 bg-gray-50 min-h-0 max-h-full">
            <div class="space-y-4">
              <div v-for="(msg, index) in chatMessages" :key="index">
                <div :class="['flex items-end', msg.isUser ? 'justify-end' : 'justify-start']">
                  <img v-if="!msg.isUser" :src="getAiAvatarSrc(index, msg)" @error="onAiAvatarError" alt="AI" class="mr-2 w-8 h-8 rounded-full object-cover border" />
                  <div :class="['relative max-w-[75%] px-4 py-2 rounded-2xl shadow-sm leading-relaxed whitespace-pre-wrap break-words', msg.isUser ? 'bg-blue-600 text-white rounded-br-sm' : 'bg-white border rounded-bl-sm text-gray-800']">
                    {{ msg.message }}
                    <button
                      v-if="!msg.isUser && msg.audioUrl"
                      @click="playAudio(msg.audioUrl)"
                      class="absolute -right-10 bottom-1 inline-flex items-center justify-center w-8 h-8 rounded-full bg-indigo-600 text-white hover:bg-indigo-700 shadow-sm"
                      aria-label="Play AI audio"
                    >
                      <svg class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M11 5l-5 4H3v6h3l5 4V5z"/>
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 9a3 3 0 010 6"/>
                        <path stroke-linecap="round" stroke-linejoin="round" d="M17 7a6 6 0 010 10"/>
                      </svg>
                    </button>
                  </div>
                  <img v-if="msg.isUser" :src="userAvatar || 'https://ui-avatars.com/api/?name=You'" alt="You" class="ml-2 w-8 h-8 rounded-full object-cover border" />
                </div>
                <div :class="['mt-1 text-[11px] text-gray-400', msg.isUser ? 'text-right pr-10' : 'text-left pl-10']">{{ formatTime(msg.ts) }}</div>
              </div>
              <div v-if="chatMessages.length === 0" class="text-gray-500 text-center py-8">
                Bắt đầu cuộc trò chuyện với AI...
              </div>
              <div v-if="isSubmitting" class="flex items-end justify-start">
                <div class="mr-2 w-8 h-8 rounded-full bg-gray-200 animate-pulse"></div>
                <div class="px-4 py-2 rounded-2xl bg-white border text-gray-800 shadow-sm">
                  <span class="inline-flex space-x-1">
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:0ms"></span>
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:100ms"></span>
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:200ms"></span>
                  </span>
                </div>
              </div>
            </div>
          </div>

          <!-- Hidden AI audio player will be used for playback -->

          <!-- Chat Input -->
          <div class="space-y-3">
            <div class="relative">
              <div class="pointer-events-none absolute inset-y-0 left-3 flex items-center text-teal-600">
              </div>
              <input
                type="text"
                v-model="message"
                @keydown.enter.prevent="speakWithAI"
                :disabled="isSubmitting"
                class="w-full h-12 border rounded-full pl-10 pr-12 px-3 focus:ring-2 focus:ring-teal-200 focus:border-teal-400"
                placeholder="Nhập tin nhắn để gửi cho AI..."
              />
              <button @click="speakWithAI" :disabled="isSubmitting || !message" class="absolute right-2 top-1/2 -translate-y-1/2 inline-flex items-center justify-center w-10 h-10 rounded-full bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 shadow-sm" aria-label="Send">
                <svg class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M5 12h14M12 5l7 7-7 7"/></svg>
              </button>
            </div>
          </div>
        </div>

        <!-- History Sidebar -->
        <div v-if="showHistory" class="relative w-96 bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6 flex flex-col h-full min-h-0 overflow-hidden border-l border-gray-200">
          <!-- History Header -->
          <div class="flex items-center gap-3 mb-6">
            <div class="w-8 h-8 bg-blue-600 rounded-full flex items-center justify-center">
              <Icon name="ClockIcon" icon-class="w-5 h-5 text-white" />
            </div>
            <h3 class="text-lg font-semibold text-gray-800">Lịch sử nói</h3>
          </div>

          <!-- History Detail View -->
          <div 
            v-if="showHistoryDetail" 
            ref="historyDetailRef"
            @scroll="handleHistoryScroll"
            class="flex-1 overflow-y-auto scroll-smooth"
          >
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
                  <span class="text-sm font-medium text-gray-600">Chi tiết cuộc nói chuyện</span>
                  <span class="text-xs text-gray-500">
                    {{ new Date(selectedHistoryItem.createdAt).toLocaleString('vi-VN') }}
                  </span>
                </div>
                <div v-if="selectedHistoryItem.typeSpeaking" class="flex items-center gap-2">
                  <span class="px-2 py-1 bg-blue-100 text-blue-700 text-xs rounded">
                    {{ selectedHistoryItem.typeSpeaking }}
                  </span>
                </div>
              </div>

              <!-- User Message -->
              <div v-if="selectedHistoryItem.userText" class="mb-4">
                <div class="text-sm font-medium text-gray-600 mb-2">Bạn đã nói:</div>
                <div class="text-sm text-gray-800 bg-white p-4 rounded border">
                  {{ selectedHistoryItem.userText }}
                </div>
                <!-- User Audio -->
                <div v-if="selectedHistoryItem.audioUserUrl" class="mt-2">
                  <audio :src="selectedHistoryItem.audioUserUrl" controls class="w-full"></audio>
                </div>
              </div>

              <!-- AI Response -->
              <div v-if="selectedHistoryItem.assistantText" class="mb-4">
                <div class="text-sm font-medium text-blue-600 mb-2 flex items-center gap-2">
                  <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4" />
                  AI phản hồi
                </div>
                <div class="text-sm text-blue-700 bg-blue-50 p-3 rounded">
                  {{ selectedHistoryItem.assistantText }}
                </div>
                <!-- AI Audio -->
                <div v-if="selectedHistoryItem.audioAiUrl" class="mt-2">
                  <audio :src="selectedHistoryItem.audioAiUrl" controls class="w-full"></audio>
                </div>
              </div>
            </div>
          </div>

          <!-- History List View -->
          <div 
            v-else 
            ref="historyListRef"
            @scroll="handleHistoryScroll"
            class="flex-1 overflow-y-auto scroll-smooth"
          >
            <!-- Loading State -->
            <div v-if="isHistoryLoading" class="flex justify-center py-8">
              <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
            </div>

            <!-- Empty State -->
            <div v-else-if="speakingHistory.length === 0" class="text-center text-gray-500 text-sm py-8">
              <Icon name="MicrophoneIcon" icon-class="w-12 h-12 mx-auto mb-3 text-gray-300" />
              <p>Chưa có lịch sử nói chuyện nào</p>
            </div>

            <!-- History List -->
            <div v-else class="space-y-3">
              <div 
                v-for="(turn, index) in speakingHistory" 
                :key="turn.id"
                @click="loadSpeakingHistoryDetail(turn.id)"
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
                  <div v-if="turn.typeSpeaking" class="flex items-center gap-2">
                    <span class="px-2 py-1 bg-blue-100 text-blue-700 text-xs rounded">
                      {{ turn.typeSpeaking }}
                    </span>
                  </div>
                </div>

                <!-- Preview of User Message -->
                <div v-if="turn.userText" class="mb-2">
                  <div class="text-xs font-medium text-gray-600 mb-1">Bạn đã nói:</div>
                  <div class="text-xs text-gray-700 bg-white p-2 rounded border line-clamp-2">
                    {{ turn.userText.length > 100 ? turn.userText.substring(0, 100) + '...' : turn.userText }}
                  </div>
                </div>

                <!-- Preview of AI Response -->
                <div v-if="turn.assistantText" class="mb-2">
                  <div class="text-xs font-medium text-blue-600 mb-1">AI phản hồi:</div>
                  <div class="text-xs text-blue-700 bg-blue-50 p-2 rounded line-clamp-2">
                    {{ turn.assistantText.length > 100 ? turn.assistantText.substring(0, 100) + '...' : turn.assistantText }}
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

          <!-- Scroll to Top Button -->
          <div 
            v-if="showScrollToTop" 
            class="absolute bottom-4 right-4 z-10"
          >
            <button 
              @click="scrollToTop"
              class="w-10 h-10 bg-blue-600 text-white rounded-full shadow-lg hover:bg-blue-700 transition-colors flex items-center justify-center"
              title="Lên đầu trang"
            >
              <Icon name="ArrowUpIcon" icon-class="w-5 h-5" />
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
  <!-- Hidden AI audio element for reliable playback -->
  <audio ref="aiAudioEl" :src="aiAudioSrc" crossorigin="anonymous" class="hidden"></audio>
</template>

<script setup>
import { ref, onMounted, computed, nextTick } from 'vue'
import { useRoute } from 'vue-router'
import { getMyProfile } from '../services/userService'
import { getToken } from '../stores/localStorage'
import { getSpeakingById, speakingWithAI, speakingChatWithAI, getSpeakingHistory, getSpeakingHistoryById } from '../services/speakingService'
import Icon from '../components/icons/Icon.vue'

const route = useRoute()
const speaking = ref(null)
const isLoading = ref(false)
const error = ref('')

// Chat state
const message = ref('')
const chatMessages = ref([])
const isSubmitting = ref(false)

// Audio recording state
const isRecording = ref(false)
const seconds = ref(0)
const audioBlob = ref(null)
const audioUrl = ref('')
const isSaving = ref(false)
let mediaRecorder = null
let timer = null
let conversationId = (typeof crypto !== 'undefined' && crypto.randomUUID) ? crypto.randomUUID() : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, c => {
  const r = Math.random() * 16 | 0
  const v = c === 'x' ? r : (r & 0x3 | 0x8)
  return v.toString(16)
})
const aiAudioEl = ref(null)
const aiAudioSrc = ref('')
let aiAudio = null
const userAvatar = ref('')
const selectedRole = ref('TUTOR') // holds a string value
const availableRoles = ref([])

// History state
const showHistory = ref(false)
const speakingHistory = ref([])
const isHistoryLoading = ref(false)
const selectedHistoryItem = ref(null)
const isHistoryDetailLoading = ref(false)
const showHistoryDetail = ref(false)

// History scroll refs
const historyListRef = ref(null)
const historyDetailRef = ref(null)
const showScrollToTop = ref(false)

function openHistory() {
  if (showHistory.value) {
    // Toggle off history sidebar
    showHistory.value = false
    showHistoryDetail.value = false
    selectedHistoryItem.value = null
    showScrollToTop.value = false
  } else {
    // Toggle on history sidebar
    showHistory.value = true
    showHistoryDetail.value = false
    selectedHistoryItem.value = null
    showScrollToTop.value = false
    loadSpeakingHistory()
  }
}

async function loadSpeakingHistory() {
  const speakingId = speaking.value?.id || route.params.id
  if (!speakingId) {
    alert('Không tìm thấy ID nhiệm vụ')
    return
  }

  try {
    isHistoryLoading.value = true
    const response = await getSpeakingHistory(speakingId)
    
    if (response.code === 0 && response.result) {
      speakingHistory.value = response.result
      console.log('Speaking history loaded:', response.result)
    } else {
      throw new Error(response.message || 'Không thể tải lịch sử')
    }
  } catch (error) {
    console.error('Error loading speaking history:', error)
    alert('Không thể tải lịch sử. Vui lòng thử lại.')
  } finally {
    isHistoryLoading.value = false
  }
}

async function loadSpeakingHistoryDetail(turnId) {
  try {
    isHistoryDetailLoading.value = true
    const response = await getSpeakingHistoryById(turnId)
    
    if (response.code === 0 && response.result) {
      selectedHistoryItem.value = response.result
      showHistoryDetail.value = true
      console.log('Speaking history detail loaded:', response.result)
    } else {
      throw new Error(response.message || 'Không thể tải chi tiết lịch sử')
    }
  } catch (error) {
    console.error('Error loading speaking history detail:', error)
    alert('Không thể tải chi tiết lịch sử. Vui lòng thử lại.')
  } finally {
    isHistoryDetailLoading.value = false
  }
}

function goBackToHistoryList() {
  showHistoryDetail.value = false
  selectedHistoryItem.value = null
  showScrollToTop.value = false
  // Reset scroll position
  if (historyListRef.value) {
    historyListRef.value.scrollTop = 0
  }
}

// History scroll functions
function scrollToTop() {
  const scrollContainer = showHistoryDetail.value ? historyDetailRef.value : historyListRef.value
  if (scrollContainer) {
    scrollContainer.scrollTo({ top: 0, behavior: 'smooth' })
  }
}

function handleHistoryScroll(event) {
  const scrollTop = event.target.scrollTop
  showScrollToTop.value = scrollTop > 100
}
function getRandomAiAvatarUrl() {
  const seed = Math.random().toString(36).slice(2)
  return `https://api.dicebear.com/7.x/bottts-neutral/svg?seed=${seed}&size=64&backgroundType=gradientLinear`
}

function formatDate(iso) {
  if (!iso) return ''
  try { return new Date(iso).toLocaleString() } catch { return iso }
}

function formatTime(ts) {
  if (!ts) return ''
  try { return new Date(ts).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) } catch { return '' }
}

async function loadDetail() {
  isLoading.value = true
  try {
    const id = route.params.id
    const resp = await getSpeakingById(id)
    speaking.value = resp?.result || resp?.data || resp
    // Load roles from API response, default select first
    const apiRoles = Array.isArray(speaking.value?.roles) ? speaking.value.roles : []
    availableRoles.value = apiRoles
    if (apiRoles.length && !apiRoles.includes(selectedRole.value)) {
      selectedRole.value = apiRoles[0]
    }
  } catch (e) {
    error.value = e?.message || 'Không thể tải chi tiết speaking'
  } finally {
    isLoading.value = false
  }
}

async function speakWithAI() {
  if (!message.value) return
  
  // Add user message to chat
  chatMessages.value.push({
    message: message.value,
    isUser: true,
    ts: Date.now()
  })
  
  const userMessage = message.value
  message.value = ''
  await nextTick()
  scrollToBottom()
  
  try {
    isSubmitting.value = true
    const roleToSend = (typeof selectedRole.value === 'string' && selectedRole.value)
      ? selectedRole.value
      : (availableRoles.value[0] || 'USER')
    const payload = {
      conversationId,
      context: speaking.value?.context || '',
      message: userMessage,
      expectedLanguage: detectExpectedLanguage(userMessage) || (speaking.value?.targetLanguage || ''),
      role: roleToSend,
      speakingId: speaking.value?.id || route.params.id
    }
    const resp = await speakingChatWithAI(payload)
    const aiMessage = resp?.message || resp?.result?.message || ''
    
    // Add AI response to chat
    chatMessages.value.push({
      message: aiMessage,
      isUser: false,
      ts: Date.now(),
      avatar: getRandomAiAvatarUrl()
    })
    await nextTick()
    scrollToBottom()
  } catch (e) {
    chatMessages.value.push({
      message: e?.message || 'Có lỗi xảy ra',
      isUser: false
    })
  } finally {
    isSubmitting.value = false
  }
}

// Lightweight language detection for expectedLanguage
function detectExpectedLanguage(text) {
  if (!text) return ''
  const t = text.trim()
  // Japanese (Hiragana, Katakana, Kanji)
  const hasJapanese = /[\u3040-\u30ff\u31f0-\u31ff\u4e00-\u9faf\u3400-\u4dbf]/.test(t)
  if (hasJapanese) return 'Japanese'
  // Vietnamese diacritics
  const hasVietnamese = /[ăâđêôơưÀÁÂÃÈÉÊÌÍÒÓÔÕÙÚĂĐĨŨƠàáâãèéêìíòóôõùúăđĩũơƠƯĂÂÊÔàảãạẳẵằắặẳẵằắặẻẽẹềềểễệỉĩịỏõọổỗồốộủũụửứừữựỳỵỷỹ]/i.test(t)
  if (hasVietnamese) return 'Vietnamese'
  // Default to English if basic Latin and spaces/punct
  const isLikelyEnglish = /^[\p{L}\p{N}\p{P}\p{Zs}]+$/u.test(t)
  if (isLikelyEnglish) return 'English'
  return 'English'
}

// AI avatar helpers
function getAiAvatarSrc(index, msg) {
  // Prefer avatar provided by API or previously set
  if (msg && msg.avatar) return msg.avatar
  // Deterministic seed from index + timestamp to avoid re-render flicker
  const seedBase = `${index}-${msg?.ts || Date.now()}`
  return `https://api.dicebear.com/7.x/bottts-neutral/svg?seed=${encodeURIComponent(seedBase)}&size=64&backgroundType=gradientLinear`
}
function onAiAvatarError(e) {
  e.target.onerror = null
  e.target.src = 'https://api.dicebear.com/7.x/bottts-neutral/svg?seed=fallback&size=64&backgroundType=gradientLinear'
}

// Audio recording functions
async function toggleRecording() {
  if (!isRecording.value) {
    await startRecording()
  } else {
    stopRecording()
  }
}

async function startRecording() {
  try {
    const stream = await navigator.mediaDevices.getUserMedia({ audio: true })
    mediaRecorder = new MediaRecorder(stream)
    const audioChunks = []

    mediaRecorder.ondataavailable = (event) => {
      audioChunks.push(event.data)
    }

    mediaRecorder.onstop = () => {
      const audioBlobData = new Blob(audioChunks, { type: 'audio/mp3' })
      audioBlob.value = audioBlobData
      audioUrl.value = URL.createObjectURL(audioBlobData)
      
      // Stop all tracks to release microphone
      stream.getTracks().forEach(track => track.stop())
    }

    mediaRecorder.start()
    isRecording.value = true
    seconds.value = 0
    startTimer()
  } catch (error) {
    console.error('Error accessing microphone:', error)
    alert('Không thể truy cập microphone. Vui lòng kiểm tra quyền truy cập.')
  }
}

function stopRecording() {
  if (mediaRecorder && isRecording.value) {
    mediaRecorder.stop()
    isRecording.value = false
    stopTimer()
  }
}

function startTimer() {
  stopTimer()
  timer = setInterval(() => {
    seconds.value += 1
  }, 1000)
}

function stopTimer() {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
}

async function saveRecording() {
  if (!audioBlob.value) return
  
  try {
    isSaving.value = true
    
    // Create FormData to send audio file
    const formData = new FormData()
    formData.append('audio', audioBlob.value, 'recording.mp3')
    formData.append('speakingId', speaking.value?.id)
    
    // Here you would typically send the audio to your backend
    // For now, we'll just simulate saving
    console.log('Saving audio recording...', formData)
    
    // Simulate API call
    await new Promise(resolve => setTimeout(resolve, 1000))
    
    alert('Recording saved successfully!')
  } catch (error) {
    console.error('Error saving recording:', error)
    alert('Lỗi khi lưu recording')
  } finally {
    isSaving.value = false
  }
}

function deleteRecording() {
  audioBlob.value = null
  audioUrl.value = ''
  if (audioUrl.value) {
    URL.revokeObjectURL(audioUrl.value)
  }
}

// Submit a voice turn to AI (multipart): SpeakingTurnRequest
async function submitVoiceTurn() {
  if (!audioBlob.value) return
  try {
    isSaving.value = true
    const form = new FormData()
    const roleToSend = (typeof selectedRole.value === 'string' && selectedRole.value)
      ? selectedRole.value
      : (availableRoles.value[0] || 'TUTOR')
    form.append('conversationId', conversationId)
    form.append('context', speaking.value?.context || '')
    form.append('userVoice', audioBlob.value, 'recording.mp3')
    form.append('expectedLanguage', speaking.value?.targetLanguage || '')
    form.append('role', roleToSend)
    form.append('speakingId', speaking.value?.id || route.params.id)

    const resp = await speakingWithAI(form)
    // Expect SpeakingTurnResponse { turnId, userText, assistantText, audioAiUrl, audioUserUrl }
    const assistantText = resp?.assistantText || resp?.result?.assistantText || resp?.data?.assistantText
    const audioAiUrl = resp?.audioAiUrl || resp?.result?.audioAiUrl || resp?.data?.audioAiUrl

    if (assistantText) {
      chatMessages.value.push({ message: assistantText, isUser: false, ts: Date.now(), audioUrl: audioAiUrl || '' })
      await nextTick()
      scrollToBottom()
    }
    // Auto-play AI audio if available
    if (audioAiUrl) {
      try {
        await playAudio(audioAiUrl)
      } catch (e) {
        console.warn('Cannot play AI audio:', e)
      }
    }

    // Clear current user recording
    deleteRecording()
  } catch (e) {
    console.error('submitVoiceTurn error:', e)
    chatMessages.value.push({ message: e?.message || 'Có lỗi xảy ra', isUser: false, ts: Date.now() })
  } finally {
    isSaving.value = false
  }
}

const mm = computed(() => String(Math.floor(seconds.value / 60)).padStart(2, '0'))
const ss = computed(() => String(seconds.value % 60).padStart(2, '0'))

onMounted(loadDetail)
onMounted(() => {
  // ensure auto-scroll on first render
  scrollToBottom()
})
onMounted(async () => {
  try {
    const prof = await getMyProfile()
    const avatarUrl = prof?.result?.avatarUrl || prof?.data?.avatarUrl || prof?.avatarUrl || ''
    if (avatarUrl) userAvatar.value = avatarUrl
  } catch (e) {
    // silent fail, keep default avatar
  }
})

const chatBox = ref(null)
function scrollToBottom() {
  if (chatBox.value) {
    requestAnimationFrame(() => {
      try {
        chatBox.value.scrollTop = chatBox.value.scrollHeight
      } catch {}
    })
  }
}

function onEnterPress(e) {
  if ((e.ctrlKey || e.metaKey)) {
    speakWithAI()
  }
}

// Play audio helper using hidden audio element; supports direct or auth-fetched blob
async function playAudio(url) {
  if (!url) return
  try {
    aiAudioSrc.value = url
    // Try to fetch with auth to avoid CORS/cache issues, fallback to direct
    try {
      const token = getToken?.() || null
      const resp = await fetch(url, {
        headers: token ? { Authorization: `Bearer ${token}` } : {},
        credentials: 'include'
      })
      if (resp.ok) {
        const blob = await resp.blob()
        const objectUrl = URL.createObjectURL(blob)
        aiAudioSrc.value = objectUrl
      }
    } catch {}
    await nextTick()
    if (aiAudioEl.value) {
      try { aiAudioEl.value.pause() } catch {}
      aiAudioEl.value.currentTime = 0
      await aiAudioEl.value.play()
    }
  } catch (e) {
    console.warn('playAudio error:', e)
  }
}
</script>


