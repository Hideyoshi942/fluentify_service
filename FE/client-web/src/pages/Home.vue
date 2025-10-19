
<template>
  <div class="min-h-screen flex flex-col bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
    <!-- Header -->
    <DashboardHeader
      :user="userProfile"
      :streak="learningStreak"
      :last-study-date="userProfile.lastStudyDate"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="logout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />

    <!-- Main Content -->
    <main class="flex-1">
    <!-- Hero Section -->
      <section class="max-w-7xl mx-auto w-full px-4 py-8">
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
          <!-- Welcome Card -->
          <div class="lg:col-span-2">
            <WelcomeCard
              :user="userProfile"
              :all-courses="allCourses"
              @continue-learning="handleContinueLearning"
              @search="handleSearch"
              @suggestion-select="handleSuggestionSelect"
              @quick-action="handleWelcomeQuickAction"
              @navigate-to="handleNavigateTo"
            />
            <!-- Slider under Welcome Card -->
            <div v-if="slides.length" class="mt-6 bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg border border-white/20 overflow-hidden">
              <div class="flex items-center justify-between px-4 py-3 border-b border-gray-100">
                <h3 class="text-base font-semibold text-gray-800">Khám phá nhanh</h3>
                <div class="flex items-center gap-2">
                  <button @click="prevSlide" class="p-1.5 rounded-md hover:bg-gray-100" aria-label="Prev">
                    <svg class="w-4 h-4 text-gray-600" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M15 19l-7-7 7-7"/></svg>
                  </button>
                  <button @click="nextSlide" class="p-1.5 rounded-md hover:bg-gray-100" aria-label="Next">
                    <svg class="w-4 h-4 text-gray-600" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M9 5l7 7-7 7"/></svg>
                  </button>
                </div>
              </div>
                <div class="relative">
                 <div class="overflow-hidden h-72 md:h-80 lg:h-96">
                  <div class="flex transition-transform duration-500 ease-out"
                       :style="{ transform: `translateX(-${currentSlide * 100}%)` }">
                    <div v-for="(slide, i) in slides" :key="`slide-${i}`" class="min-w-full h-full">
                      <div class="h-full grid grid-cols-5 gap-4 px-4 py-3">
                        <div class="col-span-2">
                          <img :src="slide.image" :alt="slide.title" class="w-full h-full object-cover rounded-xl border border-gray-200" />
                        </div>
                        <div class="col-span-3 flex flex-col">
                          <div class="text-sm text-purple-600 font-medium mb-1">{{ slide.type || 'Khóa học' }}</div>
                          <div class="text-base font-semibold text-gray-800 line-clamp-2">{{ slide.title }}</div>
                          <div class="text-xs text-gray-500 mt-2 line-clamp-2">{{ slide.description }}</div>
                          <div class="mt-auto flex items-center gap-2 text-xs text-gray-500">
                            <span v-if="slide.difficulty">Cấp độ: {{ slide.difficulty }}</span>
                            <span v-if="slide.duration">• {{ slide.duration }}</span>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
                <div class="absolute bottom-3 left-0 right-0 flex items-center justify-center gap-1.5">
                  <button v-for="(_, i) in slides" :key="`dot-${i}`" @click="goSlide(i)"
                          :class="['w-2 h-2 rounded-full', currentSlide === i ? 'bg-purple-600' : 'bg-gray-300']"></button>
                </div>
              </div>
            </div>
        </div>
        
        <!-- Quick Actions Sidebar -->
        <div class="space-y-6">
          <!-- Learning Streak Card -->
          <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20">
            <div class="text-center">
              <div class="w-16 h-16 mx-auto mb-4 rounded-full bg-gradient-to-r from-orange-400 to-red-500 flex items-center justify-center">
                <svg class="w-8 h-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 18.657A8 8 0 016.343 7.343S7 9 9 10c0-2 .5-5 2.986-7C14 5 16.09 5.777 17.656 7.343A7.975 7.975 0 0120 13a7.975 7.975 0 01-2.343 5.657z" />
                </svg>
              </div>
              <h3 class="text-2xl font-bold text-gray-800 mb-1">{{ learningStreak || 0 }}</h3>
              <p class="text-sm text-gray-600 mb-3">Ngày học liên tiếp</p>
              <div class="text-xs text-gray-500">Tiếp tục để duy trì streak!</div>
            </div>
          </div>

          <!-- Calendar Card -->
          <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20">
            <div class="flex items-center justify-between mb-4">
              <h3 class="text-lg font-semibold text-gray-800">Lịch học tập</h3>
              <div class="flex items-center space-x-2">
                <button 
                  @click="previousMonth"
                  class="p-1 rounded-lg hover:bg-gray-100 transition-colors"
                >
                  <svg class="w-4 h-4 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
                  </svg>
                </button>
                <button 
                  @click="nextMonth"
                  class="p-1 rounded-lg hover:bg-gray-100 transition-colors"
                >
                  <svg class="w-4 h-4 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                  </svg>
                </button>
              </div>
            </div>
            
            <!-- Month/Year Display -->
            <div class="text-center mb-4">
              <h4 class="text-sm font-semibold text-gray-700">
                {{ currentMonth.toLocaleDateString('vi-VN', { month: 'long', year: 'numeric' }) }}
              </h4>
            </div>
            
            <!-- Calendar Grid -->
            <div class="grid grid-cols-7 gap-1 mb-2">
              <!-- Weekday headers -->
              <div class="text-center text-xs font-medium text-gray-500 py-1">T2</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">T3</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">T4</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">T5</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">T6</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">T7</div>
              <div class="text-center text-xs font-medium text-gray-500 py-1">CN</div>
            </div>
            
            <!-- Calendar Days -->
            <div class="grid grid-cols-7 gap-1">
              <div 
                v-for="day in calendarDays" 
                :key="day.key"
                class="relative"
              >
                <button
                  v-if="day.day"
                  @click="selectDate(day.date)"
                  :class="[
                    'w-full h-8 text-xs rounded-lg transition-all flex items-center justify-center relative',
                    day.isToday ? 'bg-blue-500 text-white font-semibold' : '',
                    day.isSelected ? 'bg-purple-100 text-purple-700 font-semibold' : '',
                    day.hasActivity ? 'bg-green-50 text-green-700 hover:bg-green-100' : 'hover:bg-gray-100',
                    !day.isCurrentMonth ? 'text-gray-400' : 'text-gray-700'
                  ]"
                >
                  {{ day.day }}
                  <!-- Activity indicator -->
                  <div 
                    v-if="day.hasActivity && !day.isToday"
                    class="absolute bottom-0.5 left-1/2 transform -translate-x-1/2 w-1 h-1 rounded-full bg-green-500"
                  ></div>
                </button>
              </div>
            </div>
            
            <!-- Legend -->
            <div class="mt-4 pt-3 border-t border-gray-200">
              <div class="flex items-center justify-between text-xs text-gray-500">
                <div class="flex items-center">
                  <div class="w-2 h-2 rounded-full bg-green-500 mr-2"></div>
                  <span>Có hoạt động</span>
                </div>
                <div class="flex items-center">
                  <div class="w-2 h-2 rounded-full bg-blue-500 mr-2"></div>
                  <span>Hôm nay</span>
                </div>
              </div>
            </div>
          </div>

          <!-- Quick Access Card -->
          <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-8 border border-white/20">
            <h3 class="text-xl font-semibold text-gray-800 mb-5">Truy cập nhanh</h3>
            <div class="space-y-4">
              <button 
                @click="router.push('/ai-learning')"
                class="w-full flex items-center p-4 rounded-2xl bg-gradient-to-r from-purple-50 to-blue-50 hover:from-purple-100 hover:to-blue-100 transition-all group"
              >
                <div class="w-12 h-12 rounded-xl bg-gradient-to-r from-purple-500 to-blue-500 flex items-center justify-center mr-4">
                  <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
                  </svg>
                </div>
                <div class="text-left">
                  <div class="text-base font-semibold text-gray-800 group-hover:text-purple-700">AI Learning</div>
                  <div class="text-sm text-gray-500">Luyện tập với AI</div>
                </div>
              </button>
              
              <button 
                @click="router.push('/courses')"
                class="w-full flex items-center p-4 rounded-2xl bg-gradient-to-r from-green-50 to-teal-50 hover:from-green-100 hover:to-teal-100 transition-all group"
              >
                <div class="w-12 h-12 rounded-xl bg-gradient-to-r from-green-500 to-teal-500 flex items-center justify-center mr-4">
                  <svg class="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                  </svg>
                </div>
                <div class="text-left">
                  <div class="text-base font-semibold text-gray-800 group-hover:text-green-700">Khóa học</div>
                  <div class="text-sm text-gray-500">Học bài học mới</div>
                </div>
              </button>
            </div>
          </div>
        </div>
      </div>
    </section>

    <!-- AI Chat Box (opens via + button) -->
    <transition name="fade">
      <div 
        v-if="showAiChat && !isChatMinimized"
        class="fixed bottom-0 right-[5.5rem] w-[360px] h-[420px] max-w-[92vw] bg-white shadow-xl rounded-lg border border-gray-200 flex flex-col overflow-hidden z-50"
      >
        <!-- Header -->
        <div class="px-4 py-3 bg-white text-gray-800 flex items-center justify-between border-b border-gray-200">
          <div class="flex items-center space-x-3">
            <div class="w-8 h-8 rounded-full bg-gradient-to-r from-indigo-500 to-purple-500 text-white flex items-center justify-center text-xs font-semibold">AI</div>
            <div>
              <div class="text-sm font-semibold">Trợ lý AI</div>
              <div class="text-xs text-green-600 flex items-center">
                <span class="w-2 h-2 rounded-full bg-green-500 mr-1"></span>
                Trực tuyến
              </div>
            </div>
          </div>
          <div class="flex items-center space-x-1">
            <!-- Minimize -->
            <button @click="minimizeChat" class="p-1 rounded hover:bg-gray-100" title="Ẩn">
              <svg class="w-5 h-5 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18h12" />
              </svg>
            </button>
            <!-- Close -->
            <button @click="closeChat" class="p-1 rounded hover:bg-gray-100" title="Tắt">
              <svg class="w-5 h-5 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
        </div>

        <!-- Messages -->
        <div ref="messagesContainer" class="px-4 py-3 space-y-3 flex-1 overflow-y-auto">
          <div v-if="chatMessages.length === 0" class="text-sm text-gray-500 text-center py-6">
            Hãy đặt câu hỏi hoặc nói "Xin chào" để bắt đầu.
          </div>
          <div v-for="(msg, idx) in chatMessages" :key="idx" class="flex" :class="msg.role === 'user' ? 'justify-end' : 'justify-start'">
            <div class="max-w-[85%] flex flex-col">
              <!-- Image bubble -->
              <div v-if="msg.imageUrl" class="mb-2">
                <div class="relative group">
                  <img 
                    :src="msg.imageUrl" 
                    alt="Uploaded image" 
                    :class="[
                      'rounded-lg border border-gray-200 max-w-full object-cover cursor-pointer hover:opacity-90 transition-opacity',
                      msg.role === 'user' ? 'max-h-32' : 'max-h-48'
                    ]"
                    @click="openImageModal(msg.imageUrl)"
                    @error="handleImageError"
                    @load="handleImageLoad"
                  />
                  <!-- Image overlay on hover -->
                  <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 rounded-lg transition-all duration-200 flex items-center justify-center">
                    <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0zM10 7v3m0 0v3m0-3h3m-3 0H7" />
                    </svg>
                  </div>
                  <!-- Fallback for failed image -->
                  <div class="absolute inset-0 bg-gray-100 rounded-lg border border-gray-200 items-center justify-center" style="display: none;">
                    <div class="text-center text-gray-500">
                      <svg class="w-8 h-8 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V8a2 2 0 00-2-2h-7l-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                      </svg>
                      <div class="text-xs">Ảnh không thể hiển thị</div>
                    </div>
                  </div>
                </div>
                <!-- Image caption (show if there's meaningful content) -->
                <div v-if="msg.content && msg.content !== '[Ảnh]' && msg.content.trim()" 
                     :class="[
                       'mt-1 px-1',
                       msg.role === 'user' ? 'text-base text-black' : 'text-base text-gray-500'
                     ]">
                  {{ msg.content }}
                </div>
              </div>
              <!-- Text bubble (only show if no image) -->
              <div 
                v-if="msg.content && !msg.imageUrl && msg.content.trim()"
                :class="[
                  'px-3 py-2 rounded-2xl',
                  msg.role === 'user' ? 'text-base bg-indigo-600 text-white rounded-br-md' : 'text-sm bg-gray-100 text-gray-800 rounded-bl-md'
                ]"
              >
                {{ msg.content }}
              </div>
            </div>
          </div>
        </div>

        <!-- Input -->
        <div class="p-3 border-t border-gray-200 bg-gray-50">
          <form @submit.prevent="sendAiMessage" class="flex items-center space-x-2">
            <!-- Attach image -->
            <div class="relative">
              <input ref="imageInput" type="file" accept="image/*" class="hidden" @change="onImageSelected" />
              <button type="button" @click="triggerImagePicker" class="p-2 rounded-lg border border-gray-300 bg-white hover:bg-gray-100">
                <svg class="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V8a2 2 0 00-2-2h-7l-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                </svg>
              </button>
            </div>

            <input 
              v-model="chatInput"
              type="text"
              placeholder="Nhập tin nhắn..."
              class="flex-1 px-3 py-2 rounded-lg border border-gray-300 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm"
            />

            <button 
              type="submit"
              :disabled="isSending || (!chatInput.trim() && !selectedImage)"
              class="px-3 py-2 rounded-lg bg-indigo-600 text-white text-sm font-medium disabled:opacity-50 disabled:cursor-not-allowed hover:bg-indigo-700 inline-flex items-center justify-center"
            >
              <span v-if="isSending" class="inline-flex items-center">
                <svg class="animate-spin -ml-1 mr-1 h-4 w-4 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4z"></path>
                </svg>
              </span>
              <span v-else>Gửi</span>
            </button>
          </form>

          <!-- Image preview chip -->
          <div v-if="imagePreviewUrl" class="mt-2 flex items-center space-x-3 bg-white border border-gray-200 rounded-lg p-3 shadow-sm">
            <div class="relative">
              <img :src="imagePreviewUrl" alt="preview" class="w-12 h-12 object-cover rounded-lg border border-gray-200" />
              <div class="absolute -top-1 -right-1 w-4 h-4 bg-green-500 rounded-full flex items-center justify-center">
                <svg class="w-2.5 h-2.5 text-white" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                </svg>
              </div>
            </div>
            <div class="flex-1 min-w-0">
              <div class="text-sm font-medium text-gray-800">Ảnh đã chọn</div>
              <div class="text-xs text-gray-500">Sẵn sàng gửi</div>
            </div>
            <button @click="removeSelectedImage" class="p-1.5 rounded-lg hover:bg-gray-100 transition-colors" title="Xóa ảnh">
              <svg class="w-4 h-4 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </transition>

    <!-- Minimized Chat Pill -->
    <transition name="fade">
      <button
        v-if="showAiChat && isChatMinimized"
        @click="restoreChat"
        class="fixed bottom-6 right-[5.5rem] max-w-[92vw] bg-white shadow-xl border border-gray-200 rounded-full px-3 py-2 flex items-center space-x-2 z-50 hover:shadow-2xl"
      >
        <div class="w-6 h-6 rounded-full bg-gradient-to-r from-indigo-500 to-purple-500 text-white flex items-center justify-center text-xs font-semibold">
          AI
        </div>
        <span class="text-sm text-gray-800">Trợ lý AI</span>
        <span v-if="unreadCount > 0" class="ml-1 inline-flex items-center justify-center min-w-[20px] h-5 px-1 rounded-full text-xs font-semibold bg-red-500 text-white">
          {{ unreadCount }}
        </span>
      </button>
    </transition>

    <!-- Image Modal -->
    <transition name="fade">
      <div 
        v-if="showImageModal"
        class="fixed inset-0 bg-black bg-opacity-75 flex items-center justify-center z-[60]"
        @click="closeImageModal"
      >
        <div class="relative max-w-4xl max-h-[90vh] mx-4">
          <!-- Close button -->
          <button 
            @click="closeImageModal"
            class="absolute -top-10 right-0 text-white hover:text-gray-300 transition-colors"
          >
            <svg class="w-8 h-8" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
          
          <!-- Image -->
          <img 
            :src="modalImageUrl" 
            alt="Full size image"
            class="max-w-full max-h-[90vh] object-contain rounded-lg shadow-2xl"
            @click.stop
          />
        </div>
      </div>
    </transition>

        <!-- Continue Learning Section -->
        <section v-if="isLoadingCourses || ongoingCourses.length > 0" class="max-w-7xl mx-auto w-full px-4 py-6">
        <div class="flex items-center justify-between mb-6">
          <h2 class="text-2xl font-bold text-gray-800">Tiếp tục học</h2>
          <router-link :to="{ path: '/courses-all', query: { section: 'inprogress' } }" class="text-purple-600 hover:text-purple-700 font-medium text-sm">
            Xem tất cả khóa học →
          </router-link>
          </div>
        
        <!-- Loading State -->
        <div v-if="isLoadingCourses" class="flex justify-center items-center py-12">
          <div class="flex items-center space-x-3">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-purple-600"></div>
            <span class="text-gray-600">Đang tải khóa học...</span>
          </div>
        </div>
        
        <!-- Courses Grid -->
        <div v-else-if="ongoingCourses.length > 0" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <CourseCard
            v-for="course in ongoingCourses"
            :key="course.id"
            :course="course"
            @resume="handleCourseResume"
          />
      </div>
        
        <!-- Empty State -->
        
    </section>

      <!-- Quick Practice and Recommendations -->
    <section class="max-w-7xl mx-auto w-full px-4 py-6">
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <!-- Quick Practice Card -->
          <QuickPracticeCard
            :practices="quickPractices"
            @practice-click="handlePracticeClick"
            @view-all="handleViewAllPractices"
          />

          <!-- AI Recommendations Card (right column) -->
          <template v-if="aiRecommendations.length > 0">
            <RecommendationsCard
              :recommendations="aiRecommendations"
              @recommendation-click="handleRecommendationClick"
              @start="handleRecommendationStart"
            />
          </template>
      </div>
    </section>

      

      
    </main>

    <!-- Footer -->
    <AppFooter/>
    
    <!-- Floating Action Button -->
    <FloatingActionButton
      :open-chat-on-primary="true"
      @action-click="handleFloatingAction"
    />
    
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
import { ref, computed, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import { removeToken } from '../stores/localStorage'
import { enrollCourse, validateEnrollCourse, getAllCourses, getInProgressCourses, getSuggestCourses } from '../services/courseService'
import { getMyEnrolledCourses } from '../services/userService'
import { chatWithAI, chatWithAIWithImage, ConversationManager } from '../services/aiAssistantService'

// Dashboard Components
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import WelcomeCard from '../components/dashboard/WelcomeCard.vue'
import CourseCard from '../components/courses/CourseCard.vue'
import QuickPracticeCard from '../components/dashboard/QuickPracticeCard.vue'
import RecommendationsCard from '../components/dashboard/RecommendationsCard.vue'
 
 
import FloatingActionButton from '../components/dashboard/FloatingActionButton.vue'

// Router and Stores
const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()
const notificationsIntervalId = ref(null)

// User profile data - no mock values; fallback to minimal and no avatar (initials shown)
const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || '',
      level: userStore.userLevel || '',
      xp: userStore.userProgress || 0,
      nextLevelXp: 3500,
      weeklyMinutes: userStore.user.totalLearningHours || 0,
      accuracy: userStore.user.accuracy || 0,
      avatar: userStore.userAvatar || null,
      lastStudyDate: new Date()
    }
  }
  return {
    name: '',
    level: '',
    xp: 0,
    nextLevelXp: 3500,
    weeklyMinutes: 0,
    accuracy: 0,
    avatar: null,
    lastStudyDate: new Date()
  }
})

// Learning streak - no mock fallback
const learningStreak = computed(() => userStore.userStreak || 0)

// Calendar system
const currentMonth = ref(new Date())
const selectedDate = ref(new Date())

// Generate activity dates based on learning streak
const generateActivityDates = () => {
  const today = new Date()
  const activities = []
  const streak = learningStreak.value || 0
  
  // Add activities for the streak days (from today going backwards)
  for (let i = 0; i < streak; i++) {
    const date = new Date(today)
    date.setDate(today.getDate() - i)
    activities.push(date)
  }
  
  return activities
}

const activityDates = ref(generateActivityDates())

// Watch for changes in learning streak and update activity dates
watch(learningStreak, () => {
  activityDates.value = generateActivityDates()
}, { immediate: true })

// Calendar days computation
const calendarDays = computed(() => {
  const year = currentMonth.value.getFullYear()
  const month = currentMonth.value.getMonth()
  
  // First day of the month
  const firstDay = new Date(year, month, 1)
  // Last day of the month
  const lastDay = new Date(year, month + 1, 0)
  // First day of the calendar grid (might be from previous month)
  const startDate = new Date(firstDay)
  startDate.setDate(startDate.getDate() - firstDay.getDay())
  
  const days = []
  const today = new Date()
  
  // Generate 42 days (6 weeks)
  for (let i = 0; i < 42; i++) {
    const date = new Date(startDate)
    date.setDate(startDate.getDate() + i)
    
    const isCurrentMonth = date.getMonth() === month
    const isToday = date.toDateString() === today.toDateString()
    const isSelected = date.toDateString() === selectedDate.value.toDateString()
    const hasActivity = activityDates.value.some(activityDate => 
      activityDate.toDateString() === date.toDateString()
    )
    
    days.push({
      key: `${year}-${month}-${i}`,
      day: date.getDate(),
      date: date,
      isCurrentMonth,
      isToday,
      isSelected,
      hasActivity
    })
  }
  
  return days
})

// Calendar navigation functions
const previousMonth = () => {
  currentMonth.value = new Date(currentMonth.value.getFullYear(), currentMonth.value.getMonth() - 1, 1)
}

const nextMonth = () => {
  currentMonth.value = new Date(currentMonth.value.getFullYear(), currentMonth.value.getMonth() + 1, 1)
}

const selectDate = (date) => {
  selectedDate.value = date
  // Here you could add logic to show activities for the selected date
  console.log('Selected date:', date.toLocaleDateString('vi-VN'))
}

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})


// Real data from API
const ongoingCourses = ref([])
const allCourses = ref([])
const isLoadingCourses = ref(false)

// Quick practices
const quickPractices = ref([
  { 
    id: 1, 
    title: 'Luyện phát âm',
    description: 'Cải thiện phát âm với AI',
    duration: '5 phút',
    iconBg: 'bg-red-500',
    iconPath: 'M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z',
    type: 'pronunciation'
  },
  { 
    id: 2, 
    title: 'Luyện viết',
    description: 'Viết và được AI đánh giá',
    duration: '15 phút',
    iconBg: 'bg-blue-500',
    iconPath: 'M15.232 5.232l3.536 3.536m-2.036-5.036a2.5 2.5 0 113.536 3.536L6.5 21.036H3v-3.572L16.732 3.732z',
    type: 'writing'
  },
  { 
    id: 3, 
    title: 'Luyện nói',
    description: 'Trò chuyện với AI',
    duration: '10 phút',
    iconBg: 'bg-orange-500',
    iconPath: 'M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z',
    type: 'speaking'
  },
  {
    id: 4,
    title: 'Học bài học',
    description: 'Khóa học và bài học',
    duration: '20 phút',
    iconBg: 'bg-green-500',
    iconPath: 'M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253',
    type: 'courses'
  }
])

// AI recommendations (from API)
const aiRecommendations = ref([])

// Simple slider under Welcome Card
const currentSlide = ref(0)
const slides = computed(() => {
  const list = aiRecommendations.value
  if (list && list.length > 0) return list.slice(0, 6)
  return []
})
function nextSlide() {
  if (!slides.value.length) return
  currentSlide.value = (currentSlide.value + 1) % slides.value.length
}
function prevSlide() {
  if (!slides.value.length) return
  currentSlide.value = (currentSlide.value - 1 + slides.value.length) % slides.value.length
}
function goSlide(i) {
  if (!slides.value.length) return
  currentSlide.value = i % slides.value.length
}

 

 

// Methods
const sendAIMessage = (message) => {
  console.log('Sending AI message:', message)
  showSuccessNotification('Message sent!', 'Your AI tutor will respond shortly.')
}

const checkEnrollmentStatusForHomeCourses = async () => {
  try {
    // Check enrollment status for ongoing courses
    for (const course of ongoingCourses.value) {
      try {
        const enrolled = await validateEnrollCourse(course.id)
        course.enrolled = enrolled
      } catch (error) {
        console.error(`Error checking enrollment for course ${course.id}:`, error)
        course.enrolled = false
      }
    }
  } catch (error) {
    console.error('Error checking enrollment status for home courses:', error)
  }
}

const handleQuickAction = (action) => {
  console.log('Quick action:', action)
  showSuccessNotification(`${action.label}`, 'Feature coming soon!')
}

// Load real data from API
const loadCourses = async () => {
  isLoadingCourses.value = true
  try {
  // Load in-progress courses for "Tiếp tục học"
  const inProgressResp = await getInProgressCourses()
  const inProgressList = inProgressResp?.result?.content || inProgressResp?.data?.content || inProgressResp?.result || inProgressResp?.data || []
  ongoingCourses.value = (Array.isArray(inProgressList) ? inProgressList : []).map((c, idx) => ({
    id: c.id || `inprog-${idx}`,
    title: c.title || c.theme || 'Untitled',
    description: c.description || '',
    image: c.imageUrl || 'https://images.unsplash.com/photo-1503676382389-4809596d5290?auto=format&fit=crop&w=400&q=80',
    level: c.level || 'Beginner',
    tags: [c.theme, c.level, c.language].filter(Boolean),
    language: c.language || '',
    createdAt: c.createdAt || new Date().toISOString(),
    // fields below are optional for CourseCard but kept for compatibility
    progress: c.progress || 0,
    lessonsCompleted: c.lessonsCompleted || 1,
    totalLessons: c.totalLessons || 1,
    lastStudied: c.lastStudied || ''
  }))
  
  // Load all courses for search suggestions
    const allCoursesResponse = await getAllCourses()
    console.log('All courses response:', allCoursesResponse)
    
    // If API returns empty, keep existing or fallback later
    
    // Process all courses for search
    if (allCoursesResponse && allCoursesResponse.data) {
      allCourses.value = allCoursesResponse.data.map(course => ({
        id: course.id,
        title: course.title || course.name,
        description: course.description,
        category: course.category || 'General',
        type: 'Khóa học',
        route: '/courses',
        difficulty: course.difficulty || 'Beginner',
        duration: course.duration || 'N/A'
      }))
    }
    
  } catch (error) {
    console.error('Error loading courses:', error)
    showErrorNotification('Lỗi', 'Không thể tải danh sách khóa học')
    // No mock fallback; keep empty
    ongoingCourses.value = []
  } finally {
    isLoadingCourses.value = false
  }
}

const handleContinueLearning = async () => {
  console.log('Continue learning clicked')
  try {
    // Find the most recent ongoing course (with at least 1 lesson completed)
    const ongoingCourse = ongoingCourses.value.find(course => course.lessonsCompleted > 0)
    
    if (ongoingCourse) {
      // Navigate to the course learning page
      router.push({
        name: 'CourseLearning',
        params: { courseId: ongoingCourse.id }
      })
      showSuccessNotification('Tiếp tục học', `Đang mở khóa học ${ongoingCourse.title}`)
    } else {
      // No ongoing course, redirect to courses page
      router.push('/courses')
      showSuccessNotification('Chọn khóa học', 'Hãy chọn khóa học để bắt đầu học')
    }
  } catch (error) {
    console.error('Error continuing learning:', error)
    showErrorNotification('Lỗi', 'Không thể tiếp tục học')
  }
}

const handleCourseResume = async (course) => {
  try {
    console.log('Resuming course:', course.title)
    
    // For ongoing courses (with at least 1 lesson completed), directly navigate to course learning
    if (course.lessonsCompleted > 0) {
      showSuccessNotification('Tiếp tục học', `Đang mở khóa học ${course.title}`)
      router.push({
        name: 'CourseLearning',
        params: { courseId: course.id }
      })
      return
    }
    
    // For courses with no progress, check enrollment status
    showSuccessNotification('Đang kiểm tra...', `Đang kiểm tra trạng thái khóa học ${course.title}...`)
    
    const isEnrolled = await validateEnrollCourse(course.id)
    console.log('Is enrolled:', isEnrolled)
    
    if (isEnrolled) {
      // Already enrolled, navigate to course
      router.push({
        name: 'CourseLearning',
        params: { courseId: course.id }
      })
      showSuccessNotification('Thành công', `Đang mở khóa học ${course.title}`)
    } else {
      // Not enrolled, enroll first
    await enrollCourse(course.id)
      showSuccessNotification('Thành công', `Đã đăng ký khóa học ${course.title}`)
      
      // Reload courses to update the list
      await loadCourses()
      
      // Then navigate to course
      router.push({
        name: 'CourseLearning',
        params: { courseId: course.id }
      })
    }
  } catch (error) {
    console.error('Error resuming course:', error)
    showErrorNotification('Lỗi', 'Không thể tiếp tục khóa học')
  }
}

const handlePracticeClick = async (practice) => {
  console.log('Practice clicked:', practice.title)
  
  try {
    // Navigate to appropriate page based on practice type
    switch (practice.type) {
      case 'pronunciation':
        showSuccessNotification('Luyện phát âm', 'Đang mở bài luyện phát âm đầu tiên...')
        // Navigate to first pronounce task detail
        await navigateToFirstPronounceTask()
        break
      case 'writing':
        showSuccessNotification('Luyện viết', 'Đang mở bài luyện viết đầu tiên...')
        // Navigate to first writing task detail
        await navigateToFirstWritingTask()
        break
      case 'speaking':
        showSuccessNotification('Luyện nói', 'Đang mở bài luyện nói đầu tiên...')
        // Navigate to first speaking task detail
        await navigateToFirstSpeakingTask()
        break
      case 'courses':
        showSuccessNotification('Học bài học', 'Đang mở trang khóa học...')
        // Navigate to courses page
        router.push('/courses')
        break
      default:
        showSuccessNotification('Luyện tập', `Bắt đầu ${practice.title}...`)
    }
  } catch (error) {
    console.error('Error navigating to practice:', error)
    showErrorNotification('Lỗi', 'Không thể mở bài luyện tập. Vui lòng thử lại.')
  }
}

const handleViewAllPractices = () => {
  console.log('View all practices')
  showSuccessNotification('Tất cả bài luyện tập', 'Đang mở trang AI Learning...')
  router.push('/ai-learning') // Navigate to AI Learning page
}

// Navigation functions for first tasks
const navigateToFirstPronounceTask = async () => {
  try {
    // Import the service to get first pronounce task
    const { getAllPronounce } = await import('../services/pronounceService')
    const response = await getAllPronounce()
    const tasks = response?.result || response?.data || []
    
    if (tasks.length > 0) {
      const firstTask = tasks[0]
      router.push({ name: 'PronounceDetail', params: { id: firstTask.id } })
    } else {
      // If no tasks, go to AI Learning page
      router.push('/ai-learning')
    }
  } catch (error) {
    console.error('Error getting pronounce tasks:', error)
    router.push('/ai-learning')
  }
}

const navigateToFirstWritingTask = async () => {
  try {
    // Import the service to get first writing task
    const { getAllWritingTasks } = await import('../services/aiService')
    const response = await getAllWritingTasks()
    const tasks = response?.result || response?.data || []
    
    if (tasks.length > 0) {
      const firstTask = tasks[0]
      router.push({ name: 'WritingDetail', params: { id: firstTask.id } })
    } else {
      // If no tasks, go to AI Learning page
      router.push('/ai-learning')
    }
  } catch (error) {
    console.error('Error getting writing tasks:', error)
    router.push('/ai-learning')
  }
}

const navigateToFirstSpeakingTask = async () => {
  try {
    // Import the service to get first speaking task
    const { getAllSpeakingUser } = await import('../services/speakingService')
    const response = await getAllSpeakingUser()
    const tasks = response?.result || response?.data || []
    
    if (tasks.length > 0) {
      const firstTask = tasks[0]
      router.push({ name: 'SpeakingDetail', params: { id: firstTask.id } })
    } else {
      // If no tasks, go to AI Learning page
      router.push('/ai-learning')
    }
  } catch (error) {
    console.error('Error getting speaking tasks:', error)
    router.push('/ai-learning')
  }
}

const handleRecommendationClick = (recommendation) => {
  console.log('Recommendation clicked:', recommendation.title)
}

const handleRecommendationStart = (recommendation) => {
  console.log('Starting recommendation:', recommendation.title)
  showSuccessNotification(`Bắt đầu ${recommendation.title}`, 'Đang tải nội dung cá nhân hóa...')
}

 


const handleSearch = (query) => {
  console.log('Search query:', query)
  showSuccessNotification('Tìm kiếm', `Đang tìm kiếm: "${query}"`)
  // TODO: Implement actual search functionality
  // Could navigate to courses page with search params
  // router.push({ name: 'Courses', query: { search: query } })
}

const handleSuggestionSelect = (suggestion) => {
  console.log('Suggestion selected:', suggestion)
  showSuccessNotification('Đã chọn', `Bạn đã chọn: ${suggestion.title}`)
  // TODO: Navigate to the selected item
  // Could navigate to specific course, lesson, or vocabulary page
}

const handleWelcomeQuickAction = (action) => {
  console.log('Welcome quick action:', action)
  try {
    if (action === 'ai-learning') {
      router.push('/ai-learning')
    } else if (action === 'courses') {
      router.push('/courses')
    }
  } catch (error) {
    console.error('Navigation error:', error)
    showErrorNotification('Lỗi', 'Không thể chuyển trang')
  }
}

const handleNavigateTo = (route) => {
  console.log('Navigate to:', route)
  try {
    router.push(route)
  } catch (error) {
    console.error('Navigation error:', error)
    showErrorNotification('Lỗi', 'Không thể chuyển trang')
  }
}

const handleFloatingAction = (action) => {
  console.log('Floating action:', action)
  if (action && action.id === 'ai-chat') {
    // Toggle chat visibility on each + click
    if (showAiChat.value) {
      // If already open (or minimized), close fully
      closeChat()
    } else {
      showAiChat.value = true
      isChatMinimized.value = false
    }
    return
  }
  showSuccessNotification(`${action?.label || 'Hành động'}`, 'Đang mở tính năng...')
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  notificationStore.markAsRead(notification.id)
  showSuccessNotification(notification.title, notification.message)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read')
  notificationStore.markAllAsRead()
  showSuccessNotification('Đã đánh dấu tất cả thông báo', 'Bạn đã cập nhật tất cả!')
}

const handleViewAllNotifications = () => {
  showSuccessNotification('Xem tất cả thông báo', 'Đang mở trang thông báo...')
  router.push('/notifications')
}

const toggleNotifications = () => {
  console.log('Toggle notifications')
  showSuccessNotification('Thông báo', 'Bảng thông báo sắp ra mắt!')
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

// AI Chat state and handlers
const showAiChat = ref(false)
const chatMessages = ref([])
const chatInput = ref('')
const isSending = ref(false)
const isChatMinimized = ref(false)
const unreadCount = ref(0)
const messagesContainer = ref(null)
const imageInput = ref(null)
const selectedImage = ref(null)
const imagePreviewUrl = ref('')
const showImageModal = ref(false)
const modalImageUrl = ref('')

const sendAiMessage = async () => {
  console.log('🚀 sendAiMessage called')
  const text = chatInput.value.trim()
  console.log('📝 Text input:', text)
  console.log('🖼️ Selected image:', !!selectedImage.value)
  
  if (!text && !selectedImage.value) {
    console.log('❌ No text or image, returning early')
    return
  }
  
  // Add user message to chat (single message with both text and image if available)
  const userMessage = {
    role: 'user',
    content: text || (selectedImage.value ? '[Ảnh]' : ''),
    imageUrl: selectedImage.value ? imagePreviewUrl.value : null
  }
  console.log('📤 Adding user message to chat:', userMessage)
  chatMessages.value.push(userMessage)
  
  // Clear input and image
  const messageText = text || 'Xem ảnh này'
  const imageFile = selectedImage.value
  chatInput.value = ''
  removeSelectedImage()
  
  isSending.value = true
  await nextTick()
  if (messagesContainer.value) {
    messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
  }
  
  try {
    // Get or create conversation ID for general chat
    const conversationId = ConversationManager.getOrCreate('general')
    console.log('💬 Sending message with conversationId:', conversationId)
    
    let aiResponse
    
    if (imageFile) {
      // Chat with image
      console.log('📸 Sending message with image')
      aiResponse = await chatWithAIWithImage({
        conversationId,
        context: 'General AI Assistant Chat',
        message: messageText,
        imageFile: imageFile
      })
    } else {
      // Chat with text only
      console.log('💬 Sending text-only message')
      console.log('📝 Request payload:', {
        conversationId,
        context: 'General AI Assistant Chat',
        message: messageText
      })
      aiResponse = await chatWithAI({
        conversationId,
        context: 'General AI Assistant Chat',
        message: messageText
      })
    }
    
    // aiResponse is the message string from ChatResponse
    console.log('🤖 AI Response received:', aiResponse)
    const assistantMessage = { role: 'assistant', content: aiResponse }
    console.log('📥 Adding assistant message to chat:', assistantMessage)
    chatMessages.value.push(assistantMessage)
    
    await nextTick()
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  } catch (error) {
    console.error('Error sending AI message:', error)
    chatMessages.value.push({ 
      role: 'assistant', 
      content: 'Xin lỗi, tôi gặp lỗi khi xử lý tin nhắn của bạn. Vui lòng thử lại.' 
    })
    await nextTick()
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  } finally {
    isSending.value = false
  }
}

const triggerImagePicker = () => {
  if (imageInput.value) imageInput.value.click()
}

const onImageSelected = (e) => {
  const file = e?.target?.files?.[0]
  if (!file) return
  selectedImage.value = file
  if (imagePreviewUrl.value) URL.revokeObjectURL(imagePreviewUrl.value)
  imagePreviewUrl.value = URL.createObjectURL(file)
}

const removeSelectedImage = () => {
  selectedImage.value = null
  // Don't revoke URL immediately as it might be used in chat history
  // URL.revokeObjectURL(imagePreviewUrl.value)
  imagePreviewUrl.value = ''
  if (imageInput.value) imageInput.value.value = ''
}

const minimizeChat = () => {
  isChatMinimized.value = true
}

const restoreChat = () => {
  isChatMinimized.value = false
}

const closeChat = () => {
  showAiChat.value = false
  isChatMinimized.value = false
  unreadCount.value = 0
}

const openImageModal = (imageUrl) => {
  modalImageUrl.value = imageUrl
  showImageModal.value = true
}

const closeImageModal = () => {
  showImageModal.value = false
  modalImageUrl.value = ''
}

const handleImageError = (event) => {
  console.error('❌ Image failed to load:', event.target.src)
  // Hide the broken image and show fallback
  event.target.style.display = 'none'
  const fallback = event.target.nextElementSibling
  if (fallback) {
    fallback.style.display = 'flex'
  }
}

const handleImageLoad = (event) => {
  console.log('✅ Image loaded successfully:', event.target.src)
}

const logout = () => {
  removeToken()
  userStore.clearUser()
  // Redirect to login page
}

// Lifecycle
onMounted(async () => {
  console.log('Home page mounted with modular components')
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    try { await userStore.initializeUser() } catch (e) { /* silent */ }
  }
  // Load user notifications and auto-refresh every 30s
  try { await notificationStore.loadUserNotifications(0, 10) } catch (e) { /* silent */ }
  if (notificationsIntervalId.value) {
    clearInterval(notificationsIntervalId.value)
    notificationsIntervalId.value = null
  }
  notificationsIntervalId.value = setInterval(async () => {
    try { await notificationStore.loadUserNotifications(0, 10) } catch (e) { /* silent */ }
  }, 30000)
  
  // Update activity dates after user data is loaded
  activityDates.value = generateActivityDates()
  
  // Load real course data from API
  try { await loadCourses() } catch (e) { /* silent */ }
  // Load suggested courses for recommendations
  try {
    const suggestResp = await getSuggestCourses()
    const list = suggestResp?.result?.content || suggestResp?.data?.content || suggestResp?.result || suggestResp?.data || []
    aiRecommendations.value = (Array.isArray(list) ? list : []).map((c, idx) => ({
      id: c.id || `sug-${idx}`,
      title: c.title || c.theme || '',
      description: c.description || '',
      image: c.imageUrl || '',
      type: c.theme || 'Course',
      duration: c.duration || '',
      difficulty: c.level || '',
      accuracy: c.accuracy || 0
    }))
  } catch (e) {
    // silent fallback, keep empty recommendations
  }
  
  // Check enrollment status for courses
  try { await checkEnrollmentStatusForHomeCourses() } catch (e) { /* silent */ }
})

// Cleanup URLs when component unmounts
onUnmounted(() => {
  if (notificationsIntervalId.value) {
    clearInterval(notificationsIntervalId.value)
    notificationsIntervalId.value = null
  }
  // Cleanup all blob URLs in chat messages
  chatMessages.value.forEach(msg => {
    if (msg.imageUrl && msg.imageUrl.startsWith('blob:')) {
      URL.revokeObjectURL(msg.imageUrl)
    }
  })
  
  // Cleanup current image preview URL
  if (imagePreviewUrl.value && imagePreviewUrl.value.startsWith('blob:')) {
    URL.revokeObjectURL(imagePreviewUrl.value)
  }
  
  // Cleanup modal image URL
  if (modalImageUrl.value && modalImageUrl.value.startsWith('blob:')) {
    URL.revokeObjectURL(modalImageUrl.value)
  }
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
@keyframes slide-up {
  from { opacity: 0; transform: translateY(40px); }
  to { opacity: 1; transform: translateY(0); }
}
.animate-slide-up {
  animation: slide-up 0.7s cubic-bezier(0.4,0,0.2,1);
}

/* Glass morphism effect */
.backdrop-blur-sm {
  backdrop-filter: blur(8px);
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
