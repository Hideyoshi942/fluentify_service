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
        <!-- Left: Pronounce Content + Audio Recording -->
        <div class="flex-1 space-y-6">
          <!-- Pronounce Content -->
          <div class="bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6">
            <div class="flex flex-wrap gap-2 mb-4">
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-800">{{ pronounce?.text || 'N/A' }}</span>
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800">{{ pronounce?.level || 'Beginner' }}</span>
              <span class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-purple-100 text-purple-800">{{ pronounce?.language || 'General' }}</span>
              <span v-if="pronounce?.createdAt" class="inline-flex items-center px-3 py-1 rounded-full text-xs font-medium bg-emerald-50 text-emerald-700">{{ formatDate(pronounce?.createdAt) }}</span>
            </div>
            <div class="flex items-center mb-3 text-gray-500">
              <svg class="w-5 h-5 mr-2" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M8 9l4-4 4 4m0 6l-4 4-4-4"/></svg>
              <h2 class="text-lg font-semibold text-gray-900">Nhiệm vụ phát âm</h2>
            </div>
            <div class="prose prose-sm max-w-none text-gray-700 whitespace-pre-line">
              <!-- Main word/text to pronounce -->
              <div v-if="pronounce?.text" class="text-3xl font-bold text-gray-900 mb-3 text-center">{{ pronounce.text }}</div>
              
              <!-- Phonetic transcription -->
              <div v-if="pronounce?.transcription" class="text-xl text-blue-600 mb-3 text-center font-mono">/{{ pronounce.transcription }}/</div>
              
              <!-- Meaning -->
              <div v-if="pronounce?.mean" class="text-lg text-gray-700 mb-4 text-center">{{ pronounce.mean }}</div>
              
              <!-- Language and Level info -->
              <div class="flex justify-center gap-4 text-sm text-gray-500">
                <span v-if="pronounce?.language" class="flex items-center">
                  <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 5h12M9 3v2m1.048 9.5A18.022 18.022 0 016.412 9m6.088 9h7M11 21l5-10 5 10M12.751 5C11.783 10.77 8.07 15.61 3 18.129" />
                  </svg>
                  {{ pronounce.language }}
                </span>
                <span v-if="pronounce?.level" class="flex items-center">
                  <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4M7.835 4.697a3.42 3.42 0 001.946-.806 3.42 3.42 0 014.438 0 3.42 3.42 0 001.946.806 3.42 3.42 0 013.138 3.138 3.42 3.42 0 00.806 1.946 3.42 3.42 0 010 4.438 3.42 3.42 0 00-.806 1.946 3.42 3.42 0 01-3.138 3.138 3.42 3.42 0 00-1.946.806 3.42 3.42 0 01-4.438 0 3.42 3.42 0 00-1.946-.806 3.42 3.42 0 01-3.138-3.138 3.42 3.42 0 00-.806-1.946 3.42 3.42 0 010-4.438 3.42 3.42 0 00.806-1.946 3.42 3.42 0 013.138-3.138z" />
                  </svg>
                  Level {{ pronounce.level }}
                </span>
              </div>
            </div>
          </div>

          <!-- Media Section (if available) -->
          <div v-if="pronounce?.mediaUrl" class="bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6">
            <div class="flex items-center mb-4">
              <svg class="w-5 h-5 mr-2 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
              </svg>
              <h3 class="text-lg font-semibold text-gray-900">Tư liệu tham khảo</h3>
            </div>
            
            <div class="flex justify-center">
              <!-- Image -->
              <div v-if="getMediaTypeFromUrl(pronounce.mediaUrl) === 'IMAGE'" class="relative">
                <img 
                  :src="pronounce.mediaUrl" 
                  :alt="pronounce.text"
                  class="max-w-full h-auto max-h-64 rounded-lg shadow-sm" 
                  @error="handleMediaError"
                  @load="handleMediaLoad" />
                <div v-if="mediaError" class="max-w-full h-32 bg-gray-100 rounded-lg flex items-center justify-center">
                  <div class="text-center">
                    <svg class="w-8 h-8 text-gray-400 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                    </svg>
                    <p class="text-sm text-gray-500">Không thể tải hình ảnh</p>
                  </div>
                </div>
              </div>
              
              <!-- Video -->
              <div v-else-if="getMediaTypeFromUrl(pronounce.mediaUrl) === 'VIDEO'" class="relative">
                <video 
                  :src="pronounce.mediaUrl" 
                  controls
                  class="max-w-full h-auto max-h-64 rounded-lg shadow-sm"
                  @error="handleMediaError"
                  @loadstart="handleMediaLoad"
                  @canplay="handleMediaLoad">
                  Trình duyệt của bạn không hỗ trợ video.
                </video>
                <div v-if="mediaError" class="max-w-full h-32 bg-gray-100 rounded-lg flex items-center justify-center">
                  <div class="text-center">
                    <svg class="w-8 h-8 text-gray-400 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                    </svg>
                    <p class="text-sm text-gray-500">Không thể tải video</p>
                  </div>
                </div>
              </div>
              
              <!-- Audio -->
              <div v-else-if="getMediaTypeFromUrl(pronounce.mediaUrl) === 'AUDIO'" class="w-full max-w-md">
                <div class="bg-gray-50 rounded-lg p-4">
                  <div class="flex items-center justify-center mb-4">
                    <div class="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
                      <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                      </svg>
                    </div>
                  </div>
                  <audio 
                    :src="pronounce.mediaUrl" 
                    controls 
                    class="w-full" 
                    @error="handleMediaError"
                    @loadstart="handleMediaLoad"
                    @canplay="handleMediaLoad">
                    Trình duyệt của bạn không hỗ trợ audio.
                  </audio>
                </div>
              </div>
            </div>
          </div>

          <!-- Audio Recording Section -->
          <div class="bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6">
            <div class="flex items-center justify-between mb-4">
              <h3 class="text-lg font-semibold text-gray-900">Thu âm phát âm của bạn</h3>
              <span :class="['px-2.5 py-1 rounded-full text-xs font-medium', isRecording ? 'bg-red-50 text-red-700 ring-1 ring-red-100' : 'bg-gray-100 text-gray-700']">{{ isRecording ? 'Đang thu' : 'Chờ' }}</span>
            </div>
            
            <!-- Recording Controls -->
            <div class="flex flex-col items-center space-y-4">
              <button @click="toggleRecording" :class="['w-20 h-20 rounded-full flex items-center justify-center text-white shadow-lg transition transform ring-4', isRecording ? 'bg-red-500 hover:bg-red-600 scale-105 ring-red-100' : 'bg-gradient-to-br from-teal-500 to-blue-500 hover:opacity-90 ring-teal-100']">
                <svg xmlns="http://www.w3.org/2000/svg" class="h-9 w-9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path v-if="!isRecording" d="M12 1a3 3 0 00-3 3v7a3 3 0 006 0V4a3 3 0 00-3-3z"/>
                  <path v-if="!isRecording" d="M19 10v2a7 7 0 01-14 0v-2"/>
                  <line v-if="!isRecording" x1="12" y1="19" x2="12" y2="23"/>
                  <line v-if="!isRecording" x1="8" y1="23" x2="16" y2="23"/>
                  <circle v-else cx="12" cy="12" r="6" />
                </svg>
              </button>

              <div class="text-center">
                <p class="text-gray-700">{{ isRecording ? 'Đang thu...' : 'Bấm để bắt đầu thu' }}</p>
                <div v-if="isRecording" class="mt-2 px-4 py-2 rounded-full bg-red-100 text-red-800 font-mono">{{ mm }}:{{ ss }}</div>
              </div>

              <!-- Audio Playback -->
              <div v-if="audioBlob" class="w-full max-w-md">
                <div class="bg-gray-50 rounded-xl p-4 ring-1 ring-gray-100">
                  <p class="text-sm text-gray-600 mb-2">Bản thu của bạn:</p>
                  <audio :src="audioUrl" controls class="w-full"></audio>
                  <div class="mt-3 flex flex-wrap gap-2">
                    <button @click="submitPronunciation" :disabled="isSaving" class="inline-flex items-center px-3 py-2 bg-emerald-600 text-white rounded-md hover:bg-emerald-700 disabled:opacity-50 text-sm">
                      <svg class="w-4 h-4 mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>
                      {{ isSaving ? 'Đang gửi...' : 'Đánh giá phát âm' }}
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

        <!-- Right: AI Feedback -->
        <div class="w-96 bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6 flex flex-col h-full min-h-0 overflow-hidden">
          <div class="flex items-center justify-between mb-4">
            <h3 class="text-lg font-semibold text-gray-900">Phản hồi phát âm từ AI</h3>
            <span class="text-xs text-gray-500">Phân tích thời gian thực</span>
          </div>
          
          <!-- Feedback Messages -->
          <div ref="feedbackBox" class="flex-1 overflow-y-auto border rounded-xl p-4 mb-4 bg-gray-50">
            <div class="space-y-4">
              <div v-for="(feedback, index) in feedbackMessages" :key="index">
                <div class="flex items-start">
                  <div class="mr-3 w-8 h-8 rounded-full bg-teal-100 text-teal-700 flex items-center justify-center text-xs font-semibold">AI</div>
                  <div class="flex-1">
                    <div class="bg-white border rounded-lg p-3 shadow-sm">
                      <div class="flex items-center mb-2">
                        <span class="text-sm font-medium text-gray-900">{{ feedback.type }}</span>
                        <span v-if="feedback.turnId" class="ml-2 px-2 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                          ID: {{ feedback.turnId.substring(0, 8) }}...
                        </span>
                      </div>
                      
                      <!-- AI Text Response -->
                      <div class="text-sm text-gray-700 whitespace-pre-wrap mb-3">{{ feedback.message }}</div>
                      
                      <!-- AI Audio Response -->
                      <div v-if="feedback.audioUrl" class="mt-3 p-3 bg-blue-50 rounded-lg border border-blue-200">
                        <div class="flex items-center mb-2">
                          <svg class="w-4 h-4 mr-2 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                          </svg>
                          <span class="text-xs font-medium text-blue-800">AI Pronunciation Reference</span>
                        </div>
                        <audio 
                          :src="feedback.audioUrl" 
                          controls 
                          class="w-full h-8"
                          @error="handleAudioError"
                          @loadstart="handleAudioLoad">
                          Trình duyệt của bạn không hỗ trợ audio.
                        </audio>
                      </div>
                    </div>
                    <div class="mt-1 text-[11px] text-gray-400">{{ formatTime(feedback.ts) }}</div>
                  </div>
                </div>
              </div>
              <div v-if="feedbackMessages.length === 0" class="text-gray-500 text-center py-8">
                Thu âm để nhận phản hồi từ AI...
              </div>
              <div v-if="isAnalyzing" class="flex items-start">
                <div class="mr-3 w-8 h-8 rounded-full bg-teal-100 text-teal-700 flex items-center justify-center text-xs font-semibold">AI</div>
                <div class="bg-white border rounded-lg p-3 shadow-sm">
                  <span class="inline-flex space-x-1">
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:0ms"></span>
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:100ms"></span>
                    <span class="w-2 h-2 bg-gray-400 rounded-full animate-bounce" style="animation-delay:200ms"></span>
                  </span>
                  <span class="ml-2 text-sm text-gray-600">Đang phân tích phát âm...</span>
                </div>
              </div>
            </div>
          </div>

          <!-- Pronunciation Tips -->
          <div class="bg-blue-50 rounded-xl p-4 border border-blue-100">
            <h4 class="text-sm font-medium text-blue-900 mb-2">💡 Mẹo phát âm</h4>
            <ul class="text-xs text-blue-800 space-y-1">
              <li>• Nói rõ ràng, tốc độ vừa phải</li>
              <li>• Chú ý trọng âm và ngữ điệu</li>
              <li>• Luyện các âm khó nhiều lần</li>
              <li>• Nghe người bản ngữ để tham khảo</li>
            </ul>
          </div>
        </div>

        <!-- History Sidebar -->
        <div v-if="showHistory" class="relative w-96 bg-white rounded-2xl shadow-sm ring-1 ring-gray-100 p-6 flex flex-col h-full min-h-0 overflow-hidden border-l border-gray-200">
          <!-- History Header -->
          <div class="flex items-center gap-3 mb-6">
            <div class="w-8 h-8 bg-blue-600 rounded-full flex items-center justify-center">
              <Icon name="ClockIcon" icon-class="w-5 h-5 text-white" />
            </div>
            <h3 class="text-lg font-semibold text-gray-800">Lịch sử phát âm</h3>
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
              <div class="bg-gray-50 rounded-lg p-4">
                <h4 class="font-medium text-gray-900 mb-2">Chi tiết lịch sử</h4>
                <div class="space-y-2 text-sm">
                  <div v-if="selectedHistoryItem.userText" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">Người dùng:</span>
                    <span class="text-gray-800">{{ selectedHistoryItem.userText }}</span>
                  </div>
                  <div v-if="selectedHistoryItem.assistantText" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">AI:</span>
                    <span class="text-gray-800">{{ selectedHistoryItem.assistantText }}</span>
                  </div>
                  <div v-if="selectedHistoryItem.audioUserUrl" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">Audio:</span>
                    <audio :src="selectedHistoryItem.audioUserUrl" controls class="w-full h-8"></audio>
                  </div>
                  <div v-if="selectedHistoryItem.audioAiUrl" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">AI Audio:</span>
                    <audio :src="selectedHistoryItem.audioAiUrl" controls class="w-full h-8"></audio>
                  </div>
                  <div v-if="selectedHistoryItem.typeSpeaking" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">Loại:</span>
                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                      {{ selectedHistoryItem.typeSpeaking }}
                    </span>
                  </div>
                  <div v-if="selectedHistoryItem.createdAt" class="flex items-start gap-2">
                    <span class="font-medium text-gray-600 w-20">Thời gian:</span>
                    <span class="text-gray-800">{{ formatDate(selectedHistoryItem.createdAt) }}</span>
                  </div>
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
            <div v-else-if="pronounceHistory.length === 0" class="text-center text-gray-500 text-sm py-8">
              <Icon name="MicrophoneIcon" icon-class="w-12 h-12 mx-auto mb-3 text-gray-300" />
              <p>Chưa có lịch sử phát âm nào</p>
            </div>

            <!-- History List -->
            <div v-else class="space-y-3">
              <div 
                v-for="(turn, index) in pronounceHistory" 
                :key="turn.id || index"
                @click="loadPronounceHistoryDetail(turn.id)"
                class="p-4 bg-gray-50 rounded-lg cursor-pointer hover:bg-gray-100 transition-colors border border-gray-200"
              >
                <div class="flex items-center justify-between mb-2">
                  <span class="text-sm font-medium text-gray-900">Lần {{ index + 1 }}</span>
                  <span v-if="turn.typeSpeaking" class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                    {{ turn.typeSpeaking }}
                  </span>
                </div>
                <div class="text-xs text-gray-500 mb-2">
                  {{ formatDate(turn.createdAt) }}
                </div>
                <div v-if="turn.userText" class="text-sm text-gray-700 mb-2">
                  {{ turn.userText.substring(0, 100) }}{{ turn.userText.length > 100 ? '...' : '' }}
                </div>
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
</template>

<script setup>
import { ref, onMounted, computed, nextTick } from 'vue'
import Icon from '../components/icons/Icon.vue'
import { useRoute } from 'vue-router'
import { getToken } from '../stores/localStorage'
import { getPronounceById, submitPronunciationToAI, getPronounceHistory, getPronounceHistoryById } from '../services/pronounceService'

const route = useRoute()
const pronounce = ref(null)
const isLoading = ref(false)
const error = ref('')

// Audio recording state
const isRecording = ref(false)
const seconds = ref(0)
const audioBlob = ref(null)
const audioUrl = ref('')
const isSaving = ref(false)
const isAnalyzing = ref(false)
let mediaRecorder = null
let timer = null

// Media state
const mediaLoading = ref(false)
const mediaError = ref(false)

// Feedback state
const feedbackMessages = ref([])

// History state
const showHistory = ref(false)
const pronounceHistory = ref([])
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
    loadPronounceHistory()
  }
}

async function loadPronounceHistory() {
  const pronounceId = pronounce.value?.id || route.params.id
  if (!pronounceId) {
    alert('Không tìm thấy ID nhiệm vụ')
    return
  }

  try {
    isHistoryLoading.value = true
    const response = await getPronounceHistory(pronounceId)
    pronounceHistory.value = response?.result || response?.data || []
  } catch (error) {
    console.error('Error loading pronounce history:', error)
    alert('Không thể tải lịch sử phát âm')
  } finally {
    isHistoryLoading.value = false
  }
}

async function loadPronounceHistoryDetail(id) {
  try {
    isHistoryDetailLoading.value = true
    const response = await getPronounceHistoryById(id)
    selectedHistoryItem.value = response?.result || response?.data || response
    showHistoryDetail.value = true
  } catch (error) {
    console.error('Error loading pronounce history detail:', error)
    alert('Không thể tải chi tiết lịch sử')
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
    const response = await getPronounceById(id)
    pronounce.value = response?.result || response?.data || response
  } catch (e) {
    error.value = e?.message || 'Không thể tải chi tiết pronunciation'
  } finally {
    isLoading.value = false
  }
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
    const stream = await navigator.mediaDevices.getUserMedia({ 
      audio: {
        echoCancellation: true,
        noiseSuppression: true,
        sampleRate: 44100
      } 
    })
    
    // Try to use MP3 format, fallback to webm if not supported
    let mimeType = 'audio/mp3'
    if (!MediaRecorder.isTypeSupported('audio/mp3')) {
      mimeType = 'audio/webm;codecs=opus'
    }
    
    mediaRecorder = new MediaRecorder(stream, { mimeType })
    const audioChunks = []

    mediaRecorder.ondataavailable = (event) => {
      audioChunks.push(event.data)
    }

    mediaRecorder.onstop = () => {
      // Create blob with MP3 type regardless of actual format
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

function deleteRecording() {
  audioBlob.value = null
  audioUrl.value = ''
  if (audioUrl.value) {
    URL.revokeObjectURL(audioUrl.value)
  }
}

// Submit pronunciation for AI analysis
async function submitPronunciation() {
  if (!audioBlob.value) return
  
  try {
    isSaving.value = true
    isAnalyzing.value = true
    
    // Generate a unique conversation ID (36 characters like UUID)
    const conversationId = generateConversationId()
    
    // Create a proper MP3 file with correct name and type
    const mp3File = new File([audioBlob.value], 'pronunciation.mp3', { 
      type: 'audio/mp3' 
    })
    
    // Create the request object according to PronounceTurnnRequest structure
    const pronounceTurnRequest = {
      conversationId: conversationId,
      context: `Pronunciation practice for: ${pronounce.value?.text || 'unknown word'}`,
      userVoice: mp3File,
      expectedLanguage: pronounce.value?.language || 'English',
      pronounceId: pronounce.value?.id || route.params.id,
      speakingId: pronounce.value?.id || route.params.id
    }
    
    console.log('Submitting pronunciation to AI...', pronounceTurnRequest)
    
    // Call the real API
    const response = await submitPronunciationToAI(pronounceTurnRequest)
    
    // Handle the API response
    if (response && response.code === 0 && response.result) {
      const aiResult = response.result
      
      // Create feedback message from API response
      const feedback = {
        type: 'AI Pronunciation Analysis',
        turnId: aiResult.turnId,
        message: aiResult.assistantText || 'Phân tích phát âm hoàn tất.',
        audioUrl: aiResult.audioAiUrl || null,
        ts: Date.now()
      }
      
      feedbackMessages.value.push(feedback)
      scrollToBottom()
      
      // Clear current recording
      deleteRecording()
      
    } else {
      // Handle API error response
      throw new Error(response?.message || 'API response không hợp lệ')
    }
    
  } catch (error) {
    console.error('Error analyzing pronunciation:', error)
    
    // Show error feedback
    feedbackMessages.value.push({
      type: 'Lỗi phân tích',
      message: `Có lỗi xảy ra khi phân tích phát âm: ${error.message || 'Vui lòng thử lại.'}`,
      ts: Date.now()
    })
    scrollToBottom()
    
  } finally {
    isSaving.value = false
    isAnalyzing.value = false
  }
}

const mm = computed(() => String(Math.floor(seconds.value / 60)).padStart(2, '0'))
const ss = computed(() => String(seconds.value % 60).padStart(2, '0'))

onMounted(loadDetail)
onMounted(() => {
  // ensure auto-scroll on first render
  scrollToBottom()
})

const feedbackBox = ref(null)
function scrollToBottom() {
  if (feedbackBox.value) {
    requestAnimationFrame(() => {
      feedbackBox.value.scrollTop = feedbackBox.value.scrollHeight
    })
  }
}

// Media handling functions
const handleMediaLoad = () => {
  mediaLoading.value = false
  mediaError.value = false
}

const handleMediaError = () => {
  mediaLoading.value = false
  mediaError.value = true
}

// Audio handling functions for AI response
const handleAudioLoad = () => {
  console.log('AI audio loaded successfully')
}

const handleAudioError = () => {
  console.error('Error loading AI audio')
}

// Helper function to determine media type from URL
const getMediaTypeFromUrl = (url) => {
  if (!url) return null
  
  const extension = url.split('.').pop().toLowerCase()
  
  // Image extensions
  if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg'].includes(extension)) {
    return 'IMAGE'
  }
  
  // Video extensions
  if (['mp4', 'avi', 'mov', 'wmv', 'flv', 'webm', 'mkv'].includes(extension)) {
    return 'VIDEO'
  }
  
  // Audio extensions
  if (['mp3', 'wav', 'ogg', 'aac', 'flac', 'm4a'].includes(extension)) {
    return 'AUDIO'
  }
  
  return 'UNKNOWN'
}

// Generate a 36-character conversation ID (UUID format)
const generateConversationId = () => {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, function(c) {
    const r = Math.random() * 16 | 0
    const v = c === 'x' ? r : (r & 0x3 | 0x8)
    return v.toString(16)
  })
}
</script>
