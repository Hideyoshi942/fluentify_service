<template>
  <div class="h-screen bg-gray-50 flex flex-col">
    <!-- Header -->
    <AdminHeader @toggleMobileMenu="adminStore.toggleMobileMenu" />

    <div class="flex flex-1 overflow-hidden">
      <!-- Sidebar -->
      <AdminSidebar 
        :activeTab="adminStore.activeTab" 
        :tabs="adminStore.tabs" 
        @tabNavigate="adminStore.navigateToTab" 
      />

      <!-- Mobile Sidebar -->
      <AdminMobileSidebar 
        :showMobileMenu="adminStore.showMobileMenu"
        :activeTab="adminStore.activeTab"
        :tabs="adminStore.tabs"
        @closeMobileMenu="adminStore.closeMobileMenu"
        @tabNavigate="adminStore.navigateToTab"
      />

      <!-- Main Content -->
      <main class="flex-1 overflow-y-auto p-4 md:p-8">
        <!-- Breadcrumb -->
        <div class="mb-6">
          <nav class="flex" aria-label="Breadcrumb">
            <ol class="inline-flex items-center space-x-1 md:space-x-3">
              <li class="inline-flex items-center">
                <router-link to="/admin" class="inline-flex items-center text-sm font-medium text-gray-700 hover:text-teal-600">
                  <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M10.707 2.293a1 1 0 00-1.414 0l-7 7a1 1 0 001.414 1.414L4 10.414V17a1 1 0 001 1h2a1 1 0 001-1v-2a1 1 0 011-1h2a1 1 0 011 1v2a1 1 0 001 1h2a1 1 0 001-1v-6.586l.293.293a1 1 0 001.414-1.414l-7-7z"></path>
                  </svg>
                  Admin
                </router-link>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link to="/admin/courses" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">Quản lý khóa học</router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link :to="`/admin/courses/${courseId}/edit`" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">{{ course?.title || 'Khóa học' }}</router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link :to="`/admin/courses/${courseId}/sections/${sectionId}`" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">{{ section?.title || 'Chương học' }}</router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">{{ lesson?.title || 'Bài học' }}</span>
                </div>
              </li>
            </ol>
          </nav>
        </div>

        <!-- Loading State -->
        <div v-if="isLoading" class="flex justify-center items-center py-12">
          <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <span class="ml-2 text-gray-600">Đang tải thông tin bài học...</span>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
          <svg class="mx-auto h-12 w-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.34 16.5c-.77.833.192 2.5 1.732 2.5z" />
          </svg>
          <h3 class="mt-2 text-sm font-medium text-red-800">Lỗi khi tải dữ liệu</h3>
          <p class="mt-1 text-sm text-red-700">{{ error }}</p>
          <button @click="fetchLesson" class="mt-4 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg text-sm font-medium">
            Thử lại
          </button>
        </div>

        <!-- Content -->
        <div v-else-if="lesson" class="space-y-6">
          <!-- Lesson Header Card -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <div class="p-6">
              <div class="flex items-start justify-between mb-4">
                <div class="flex items-start space-x-4">
                  <div class="flex-shrink-0">
                    <div class="w-16 h-16 bg-gradient-to-br from-blue-500 to-blue-600 rounded-lg flex items-center justify-center shadow-md">
                      <span class="text-white font-bold text-xl">{{ lesson.orderIndex }}</span>
                    </div>
                  </div>
                  <div class="flex-1 min-w-0">
                    <h1 class="text-3xl font-bold text-gray-900 mb-2">{{ lesson.title }}</h1>
                    <div class="flex items-center space-x-4 text-sm text-gray-500 mb-3">
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                        <span>{{ formatDuration(lesson.durationSec) }}</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                        </svg>
                        <span>{{ exercises?.length || 0 }} bài tập</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8.228 9c.549-1.165 2.03-2 3.772-2 2.21 0 4 1.343 4 3 0 1.4-1.278 2.575-3.006 2.907-.542.104-.994.54-.994 1.093m0 3h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                        <span>{{ totalQuestions }} câu hỏi</span>
                      </div>
                    </div>
                  </div>
                </div>

                <!-- Action Buttons -->
                <div class="flex items-center space-x-3">
                  <button 
                    @click="openEditModal"
                    class="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 transition-colors"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                    Chỉnh sửa
                  </button>
                  
                  <button 
                    @click="confirmDeleteLesson"
                    class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 transition-colors"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                    </svg>
                    Xóa
                  </button>
                </div>
              </div>
            </div>
          </div>

          <!-- Media Content -->
          <div v-if="lesson.mediaUrl" class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <div class="p-6">
              <h2 class="text-xl font-semibold text-gray-900 mb-4">Nội dung đa phương tiện</h2>
              
              <!-- Image Preview -->
              <div v-if="getMediaType(lesson.mediaUrl) === 'IMAGE'" class="flex flex-col items-center">
                <div class="relative w-full max-w-4xl">
                  <img :src="lesson.mediaUrl" :alt="lesson.title" class="w-full h-auto rounded-lg shadow-md" />
                  <div class="absolute top-4 left-4 bg-black bg-opacity-50 text-white px-3 py-1 rounded-full text-sm font-medium">
                    Hình ảnh
                  </div>
                </div>
              </div>

              <!-- Video Preview -->
              <div v-else-if="getMediaType(lesson.mediaUrl) === 'VIDEO'" class="flex flex-col items-center">
                <div class="relative w-full max-w-4xl">
                  <div class="aspect-video bg-gray-900 rounded-lg flex items-center justify-center shadow-md">
                    <a :href="lesson.mediaUrl" target="_blank" class="group flex flex-col items-center text-white hover:text-teal-300 transition-colors">
                      <div class="w-20 h-20 bg-white bg-opacity-20 rounded-full flex items-center justify-center mb-4 group-hover:bg-opacity-30 transition-all">
                        <svg class="w-8 h-8 ml-1" fill="currentColor" viewBox="0 0 24 24">
                          <path d="M8 5v14l11-7z"/>
                        </svg>
                      </div>
                      <span class="text-lg font-medium">Xem video</span>
                      <span class="text-sm opacity-75">Nhấp để phát</span>
                    </a>
                  </div>
                  <div class="absolute top-4 left-4 bg-black bg-opacity-50 text-white px-3 py-1 rounded-full text-sm font-medium">
                    Video
                  </div>
                </div>
              </div>

              <!-- Audio Preview -->
              <div v-else-if="getMediaType(lesson.mediaUrl) === 'AUDIO'" class="flex flex-col items-center">
                <div class="w-full max-w-2xl">
                  <div class="bg-gray-50 rounded-lg p-6 shadow-md">
                    <div class="flex items-center space-x-4 mb-4">
                      <div class="w-12 h-12 bg-teal-100 rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                        </svg>
                      </div>
                      <div>
                        <h4 class="font-medium text-gray-900">Audio</h4>
                        <p class="text-sm text-gray-500">Tệp âm thanh</p>
                      </div>
                    </div>
                    <audio controls class="w-full">
                      <source :src="lesson.mediaUrl" type="audio/mpeg">
                      Trình duyệt không hỗ trợ audio.
                    </audio>
                  </div>
                </div>
              </div>

              <!-- Fallback for unknown media type -->
              <div v-else class="flex flex-col items-center">
                <div class="w-full max-w-2xl">
                  <div class="bg-gray-50 rounded-lg p-6 shadow-md text-center">
                    <div class="w-16 h-16 bg-gray-200 rounded-lg flex items-center justify-center mx-auto mb-4">
                      <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                      </svg>
                    </div>
                    <h4 class="font-medium text-gray-900 mb-2">Tệp đa phương tiện</h4>
                    <p class="text-sm text-gray-500 mb-4">Tệp không được hỗ trợ hiển thị trực tiếp</p>
                    <a :href="lesson.mediaUrl" target="_blank" class="inline-flex items-center px-4 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 transition-colors">
                      <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                      </svg>
                      Tải xuống tệp
                    </a>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Lesson Content -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <div class="p-6">
              <h2 class="text-xl font-semibold text-gray-900 mb-4">Nội dung bài học</h2>
              <div class="prose prose-gray max-w-none">
                <MarkdownViewer
                  :content="lesson.content"
                >
                  <template #empty>
                    <div class="text-center py-8 text-gray-500">
                      <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                      </svg>
                      <p class="mt-2">Chưa có nội dung bài học</p>
                    </div>
                  </template>
                </MarkdownViewer>
              </div>
            </div>
          </div>

          <!-- Exercises List -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200">
            <div class="px-6 py-4 border-b border-gray-200">
              <div class="flex items-center justify-between">
                <h2 class="text-lg font-medium text-gray-900">Danh sách bài tập</h2>
                <button 
                  @click="openCreateExerciseModal"
                  class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                >
                  <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm bài tập
                </button>
              </div>
            </div>

            <!-- Loading State for Exercises -->
            <div v-if="isLoadingExercises" class="flex justify-center items-center py-12">
              <svg class="animate-spin h-6 w-6 text-teal-600" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              <span class="ml-2 text-gray-600">Đang tải danh sách bài tập...</span>
            </div>

            <!-- Error State for Exercises -->
            <div v-else-if="exercisesError" class="px-6 py-4 text-center">
              <div class="text-red-600 mb-2">{{ exercisesError }}</div>
              <button @click="fetchExercises" class="text-sm text-teal-600 hover:text-teal-800">
                Thử lại
              </button>
            </div>

            <!-- Exercises List -->
            <div v-else-if="exercises && exercises.length > 0" class="divide-y divide-gray-200">
              <div 
                v-for="(exercise, index) in exercises" 
                :key="exercise.id"
                class="p-6 hover:bg-gray-50 transition-colors"
              >
                <div class="flex items-center justify-between">
                  <div class="flex items-center space-x-4">
                    <div class="flex-shrink-0">
                      <div class="w-10 h-10 bg-green-100 rounded-lg flex items-center justify-center">
                        <span class="text-green-600 font-semibold text-sm">{{ index + 1 }}</span>
                      </div>
                    </div>
                    <div class="flex-1 min-w-0">
                      <h3 class="text-lg font-medium text-gray-900">{{ exercise.title }}</h3>
                      <p class="text-sm text-gray-500 mt-1">{{ exercise.description || 'Không có mô tả' }}</p>
                      <div class="flex items-center space-x-4 mt-2 text-xs text-gray-500">
                        <span>Thứ tự: {{ exercise.orderIndex }}</span>
                        <span>{{ exercise.questions?.length || 0 }} câu hỏi</span>
                      </div>
                    </div>
                  </div>
                  
                  <div class="flex items-center space-x-2">
                    <button 
                      @click="openEditExerciseModal(exercise)"
                      class="inline-flex items-center px-2 py-1 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                      title="Chỉnh sửa bài tập"
                    >
                      <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                      </svg>
                    </button>
                    <button 
                      @click="confirmDeleteExercise(exercise)"
                      class="inline-flex items-center px-2 py-1 border border-red-300 shadow-sm text-xs font-medium rounded text-red-700 bg-white hover:bg-red-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                      title="Xóa bài tập"
                    >
                      <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                      </svg>
                    </button>
                    <button 
                      @click="navigateToExerciseDetail(exercise.id)"
                      class="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                    >
                      <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                      </svg>
                      Xem chi tiết
                    </button>
                  </div>
                </div>
              </div>
            </div>

            <!-- Empty State -->
            <div v-else class="px-6 py-12 text-center">
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có bài tập</h3>
              <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm bài tập đầu tiên.</p>
              <div class="mt-6">
                <button 
                  @click="openCreateExerciseModal"
                  class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                >
                  <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm bài tập
                </button>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>

    <!-- Notification Toast -->
    <NotificationToast 
      :show="showNotification"
      :type="notificationData.type"
      :title="notificationData.title"
      :message="notificationData.message"
      @close="closeNotification"
    />

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa bài học</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa bài học 
            <span class="font-semibold text-gray-900">"{{ lesson?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này sẽ xóa tất cả bài tập trong bài học. Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="cancelDelete" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteLesson" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeleting ? 'Đang xóa...' : 'Xóa bài học' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Edit Lesson Modal -->
    <div v-if="showEditModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa bài học</h3>
          <button @click="closeEditModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveLessonChanges" class="p-6 space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Tên bài học *</label>
              <input
                v-model="editForm.title"
                type="text"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập tên bài học..."
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
              <input
                v-model.number="editForm.orderIndex"
                type="number"
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung bài học</label>
            <MarkdownEditor
              ref="editMarkdownEditorRef"
              v-model="editForm.content"
              height="200px"
              placeholder="Nhập nội dung bài học với Markdown..."
              help-text="Sử dụng Markdown để định dạng nội dung. Hỗ trợ: # Tiêu đề, **Bold**, *Italic*, - Danh sách, [Link](url), ![Image](url)"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian học (giây) *</label>
            <input
              v-model.number="editForm.durationSec"
              @input="validateDurationSec"
              type="number"
              min="1"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập thời gian học (tối thiểu 1 giây)..."
            />
            <p class="text-xs text-gray-500 mt-1">Thời gian học phải lớn hơn hoặc bằng 1 giây</p>
          </div>

          <!-- Media Upload -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tệp đa phương tiện (Tùy chọn)</label>
            
            <!-- Media Display Area -->
            <div class="space-y-4">
              <!-- Current Media Display -->
              <div v-if="editForm.currentMediaUrl" class="p-4 bg-gray-50 rounded-lg border border-gray-200">
                <div class="mb-3">
                  <span class="text-sm font-medium text-gray-700">Media hiện tại:</span>
                </div>
                
                <!-- Clickable Media Preview -->
                <div 
                  @click.prevent="triggerEditMediaUpload"
                  class="cursor-pointer group hover:bg-gray-100 transition-colors rounded-lg p-2"
                >
                  <!-- Current Image -->
                  <div v-if="editForm.mediaType === 'IMAGE'" class="flex items-center space-x-4">
                    <div class="relative">
                      <img 
                        :src="editForm.currentMediaUrl" 
                        alt="Current media"
                        class="w-20 h-20 object-cover rounded-lg border border-gray-200 group-hover:border-teal-300 transition-colors"
                      />
                      <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 transition-all rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Hình ảnh hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi hình ảnh</p>
                      <a :href="editForm.currentMediaUrl" target="_blank" @click.stop class="text-xs text-teal-600 hover:text-teal-800 mt-1 inline-block">
                        Xem hình ảnh gốc
                      </a>
                    </div>
                  </div>

                  <!-- Current Video -->
                  <div v-else-if="editForm.mediaType === 'VIDEO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                        </svg>
                      </div>
                      <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 transition-all rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Video hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi video</p>
                      <a :href="editForm.currentMediaUrl" target="_blank" @click.stop class="text-xs text-teal-600 hover:text-teal-800 mt-1 inline-block">
                        Xem video gốc
                      </a>
                    </div>
                  </div>

                  <!-- Current Audio -->
                  <div v-else-if="editForm.mediaType === 'AUDIO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                        </svg>
                      </div>
                      <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 transition-all rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Audio hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi audio</p>
                      <a :href="editForm.currentMediaUrl" target="_blank" @click.stop class="text-xs text-teal-600 hover:text-teal-800 mt-1 inline-block">
                        Nghe audio gốc
                      </a>
                    </div>
                  </div>
                </div>
              </div>

              <!-- New Media Preview (when new file is selected) -->
              <div v-if="editForm.mediaFile" class="p-4 bg-teal-50 rounded-lg border border-teal-200">
                <div class="flex items-center justify-between mb-3">
                  <span class="text-sm font-medium text-teal-700">Media mới được chọn:</span>
                  <button
                    type="button"
                    @click="removeEditMedia"
                    class="text-red-600 hover:text-red-800 text-sm font-medium"
                  >
                    Hủy chọn
                  </button>
                </div>
                
                <div class="flex items-center space-x-4">
                  <div class="relative">
                    <!-- New Image Preview -->
                    <img 
                      v-if="editForm.mediaType === 'IMAGE'" 
                      :src="editForm.mediaPreview" 
                      alt="New preview"
                      class="w-20 h-20 object-cover rounded-lg border border-teal-300"
                    />
                    <!-- New Video/Audio Preview -->
                    <div v-else class="w-20 h-20 bg-teal-100 rounded-lg flex items-center justify-center">
                      <svg v-if="editForm.mediaType === 'VIDEO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      </svg>
                      <svg v-else-if="editForm.mediaType === 'AUDIO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                      </svg>
                    </div>
                  </div>
                  <div class="flex-1">
                    <p class="text-sm font-medium text-teal-900">{{ editForm.mediaFile.name }}</p>
                    <p class="text-xs text-teal-600 mt-1">
                      {{ editForm.mediaType === 'IMAGE' ? 'Hình ảnh mới' : editForm.mediaType === 'VIDEO' ? 'Video mới' : 'Audio mới' }}
                    </p>
                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium mt-2"
                          :class="{
                            'bg-green-100 text-green-800': editForm.mediaType === 'IMAGE',
                            'bg-blue-100 text-blue-800': editForm.mediaType === 'VIDEO',
                            'bg-purple-100 text-purple-800': editForm.mediaType === 'AUDIO'
                          }">
                      {{ editForm.mediaType === 'IMAGE' ? 'Hình ảnh' : editForm.mediaType === 'VIDEO' ? 'Video' : 'Audio' }}
                    </span>
                  </div>
                </div>
              </div>

              <!-- No Media State -->
              <div v-if="!editForm.currentMediaUrl && !editForm.mediaFile" class="p-4 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300 text-center">
                <div class="flex flex-col items-center">
                  <svg class="w-12 h-12 text-gray-400 mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12" />
                  </svg>
                  <p class="text-sm text-gray-600 mb-2">Chưa có media nào</p>
                  <button
                    type="button"
                    @click="triggerEditMediaUpload"
                    class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-teal-700 bg-teal-100 hover:bg-teal-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    Chọn media
                  </button>
                </div>
              </div>
            </div>

            <!-- Hidden file input -->
            <input 
              ref="editMediaInputRef"
              type="file" 
              accept="image/*,video/*,audio/*"
              @change="handleEditMediaUpload"
              class="hidden"
            />

            <!-- File format info -->
            <div class="mt-3 p-3 bg-blue-50 rounded-lg">
              <p class="text-xs text-blue-700">
                <strong>Định dạng hỗ trợ:</strong><br>
                • Hình ảnh: JPG, PNG, GIF (tối đa 10MB)<br>
                • Video: MP4, AVI, MOV (tối đa 100MB)<br>
                • Audio: MP3, WAV, OGG (tối đa 50MB)
              </p>
            </div>
          </div>

          <div class="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              @click="closeEditModal"
              :disabled="isSaving"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 disabled:opacity-50"
            >
              Hủy
            </button>
            <button
              type="submit"
              :disabled="isSaving"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isSaving" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isSaving ? 'Đang lưu...' : 'Lưu thay đổi' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Create Exercise Modal -->
    <div v-if="showCreateExerciseModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Thêm bài tập mới</h3>
          <button @click="closeCreateExerciseModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveNewExercise" class="p-6 space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tên bài tập *</label>
            <input
              v-model="newExercise.title"
              type="text"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập tên bài tập..."
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <textarea
              v-model="newExercise.description"
              rows="3"
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập mô tả bài tập..."
            ></textarea>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Độ khó *</label>
              <div class="relative">
                <select
                  v-model="newExercise.difficulty"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10"
                >
                  <option value="EASY">Dễ</option>
                  <option value="MEDIUM">Trung bình</option>
                  <option value="HARD">Khó</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                  <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
              <input
                v-model.number="newExercise.orderIndex"
                type="number"
                min="1"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập thứ tự (ví dụ: 1, 2, 3...)"
              />
            </div>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Điểm tối đa *</label>
              <input
                v-model.number="newExercise.maxScore"
                type="number"
                min="1"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="10"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian giới hạn (giây)</label>
              <input
                v-model.number="newExercise.timeLimitSec"
                @input="validateTimeLimitSec"
                type="number"
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Không giới hạn"
              />
              <p class="text-xs text-gray-500 mt-1">Để trống nếu không giới hạn thời gian. Tối thiểu 1 giây nếu có nhập.</p>
            </div>
          </div>

          <div class="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              @click="closeCreateExerciseModal"
              :disabled="isCreatingExercise"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 disabled:opacity-50"
            >
              Hủy
            </button>
            <button
              type="submit"
              :disabled="isCreatingExercise"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isCreatingExercise" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isCreatingExercise ? 'Đang tạo...' : 'Tạo bài tập' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Edit Exercise Modal -->
    <div v-if="showEditExerciseModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa bài tập</h3>
          <button @click="closeEditExerciseModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveExerciseChanges" class="p-6 space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tên bài tập *</label>
            <input
              v-model="editExerciseForm.title"
              type="text"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập tên bài tập..."
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <textarea
              v-model="editExerciseForm.description"
              rows="3"
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập mô tả bài tập..."
            ></textarea>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Độ khó *</label>
              <div class="relative">
                <select
                  v-model="editExerciseForm.difficulty"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10"
                >
                  <option value="EASY">Dễ</option>
                  <option value="MEDIUM">Trung bình</option>
                  <option value="HARD">Khó</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                  <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
              <input
                v-model.number="editExerciseForm.orderIndex"
                type="number"
                min="1"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập thứ tự (ví dụ: 1, 2, 3...)"
              />
            </div>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Điểm tối đa *</label>
              <input
                v-model.number="editExerciseForm.maxScore"
                type="number"
                min="1"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="10"
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian giới hạn (giây)</label>
              <input
                v-model.number="editExerciseForm.timeLimitSec"
                @input="validateEditTimeLimitSec"
                type="number"
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Không giới hạn"
              />
              <p class="text-xs text-gray-500 mt-1">Để trống nếu không giới hạn thời gian. Tối thiểu 1 giây nếu có nhập.</p>
            </div>
          </div>

          <div class="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              @click="closeEditExerciseModal"
              :disabled="isEditingExercise"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 disabled:opacity-50"
            >
              Hủy
            </button>
            <button
              type="submit"
              :disabled="isEditingExercise"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isEditingExercise" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isEditingExercise ? 'Đang lưu...' : 'Lưu thay đổi' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete Exercise Confirmation Modal -->
    <div v-if="showDeleteExerciseModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa bài tập</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa bài tập 
            <span class="font-semibold text-gray-900">"{{ deletingExercise?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này sẽ xóa tất cả câu hỏi và câu trả lời trong bài tập. Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="cancelDeleteExercise" 
            :disabled="isDeletingExercise"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteExercise(deletingExercise.id)" 
            :disabled="isDeletingExercise"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeletingExercise" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeletingExercise ? 'Đang xóa...' : 'Xóa bài tập' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'
import NotificationToast from '../../components/NotificationToast.vue'
import MarkdownViewer from '../../components/MarkdownViewer.vue'
import MarkdownEditor from '../../components/MarkdownEditor.vue'
import { getCourseById, getCourseSectionsByCourseId, getLessonsBySectionId, getLessonById, getExercisesByLessonId, deleteLesson, updateLesson, createExercise, updateExercise, deleteExercise } from '../../services/courseService'
import { CourseSectionListResponse, LessonListResponse } from '../../dto/responses/course/courseResponse'

const route = useRoute()
const router = useRouter()
const adminStore = useAdminStore()

// Update active tab based on current route
const updateActiveTabFromRoute = () => {
  const currentPath = route.path
  const activeTab = adminStore.getActiveTabFromRoute(currentPath)
  adminStore.setActiveTab(activeTab)
}

// Watch for route changes
watch(() => route.path, updateActiveTabFromRoute, { immediate: true })

// Route params
const courseId = computed(() => route.params.courseId)
const sectionId = computed(() => route.params.sectionId)
const lessonId = computed(() => route.params.lessonId)

// Data state
const course = ref(null)
const section = ref(null)
const lesson = ref(null)
const exercises = ref([])
const isLoading = ref(false)
const isLoadingExercises = ref(false)
const error = ref(null)
const exercisesError = ref(null)

// Delete confirmation state
const showDeleteModal = ref(false)
const isDeleting = ref(false)

// Edit lesson modal state
const showEditModal = ref(false)
const isSaving = ref(false)
const editForm = ref({
  title: '',
  content: '',
  orderIndex: 0,
  durationSec: 1,
  mediaFile: null,
  mediaType: null,
  mediaPreview: null,
  currentMediaUrl: null
})

// File input refs
const editMediaInputRef = ref(null)

// Markdown editor ref
const editMarkdownEditorRef = ref(null)

// Create exercise modal state
const showCreateExerciseModal = ref(false)
const isCreatingExercise = ref(false)
const newExercise = ref({
  title: '',
  description: '',
  difficulty: 'EASY',
  maxScore: 10,
  timeLimitSec: null,
  orderIndex: 1
})

// Edit exercise modal state
const showEditExerciseModal = ref(false)
const isEditingExercise = ref(false)
const editingExercise = ref(null)
const editExerciseForm = ref({
  title: '',
  description: '',
  difficulty: 'EASY',
  maxScore: 10,
  timeLimitSec: null,
  orderIndex: 1
})

// Delete exercise confirmation state
const showDeleteExerciseModal = ref(false)
const isDeletingExercise = ref(false)
const deletingExercise = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Computed properties
const totalQuestions = computed(() => {
  if (!exercises.value || !Array.isArray(exercises.value)) {
    return 0
  }
  return exercises.value.reduce((total, exercise) => {
    return total + (exercise.questions?.length || 0)
  }, 0)
})

// Helper method to determine media type from URL
const getMediaType = (url) => {
  if (!url) return null
  
  const clean = String(url).split('?')[0].split('#')[0]
  const extension = clean.split('.').pop().toLowerCase()
  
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
  
  return null
}

// Helper method to format duration in seconds to human readable format
const formatDuration = (seconds) => {
  if (!seconds || seconds < 1) return 'Không xác định'
  
  const hours = Math.floor(seconds / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  const secs = seconds % 60
  
  if (hours > 0) {
    return `${hours}h ${minutes}m ${secs}s`
  } else if (minutes > 0) {
    return `${minutes}m ${secs}s`
  } else {
    return `${secs}s`
  }
}

// Methods
const fetchCourse = async () => {
  try {
    const response = await getCourseById(courseId.value)
    
    if (response.code === 0 && response.result) {
      course.value = response.result
      console.log('Course loaded:', course.value)
    } else {
      throw new Error(response.message || 'Không thể tải thông tin khóa học')
    }
  } catch (err) {
    console.error('Error fetching course:', err)
    // Don't set error here as it's not critical for lesson detail
  }
}

const fetchSection = async () => {
  try {
    if (!courseId.value || !sectionId.value) {
      throw new Error('Course ID and Section ID are required')
    }
    
    const response = await getCourseSectionsByCourseId(courseId.value)
    
    if (response.code === 0 && response.result) {
      const sectionList = new CourseSectionListResponse(response.result)
      const foundSection = sectionList.sections.find(s => s.id === sectionId.value)
      
      if (foundSection) {
        section.value = foundSection
        console.log('Section loaded:', section.value)
      } else {
        throw new Error('Không tìm thấy chương học')
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin chương học')
    }
  } catch (err) {
    console.error('Error fetching section:', err)
    // Don't set error here as it's not critical for lesson detail
  }
}

const fetchLesson = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    if (!lessonId.value) {
      throw new Error('Lesson ID is required')
    }
    
    const response = await getLessonById(lessonId.value)
    
    if (response.code === 0 && response.result) {
      lesson.value = response.result
      console.log('Lesson loaded:', lesson.value)
      
      // Fetch exercises for this lesson
      await fetchExercises()
    } else {
      throw new Error(response.message || 'Không thể tải thông tin bài học')
    }
  } catch (err) {
    console.error('Error fetching lesson:', err)
    error.value = err.message || 'Có lỗi xảy ra khi tải thông tin bài học'
  } finally {
    isLoading.value = false
  }
}

const fetchExercises = async () => {
  if (!lessonId.value) return
  
  try {
    isLoadingExercises.value = true
    exercisesError.value = null
    
    const response = await getExercisesByLessonId(lessonId.value)
    
    if (response.code === 0) {
      exercises.value = response.result || []
      console.log('Exercises loaded:', exercises.value)
    } else {
      throw new Error(response.message || 'Không thể tải danh sách bài tập')
    }
  } catch (err) {
    console.error('Error fetching exercises:', err)
    exercisesError.value = err.message || 'Có lỗi xảy ra khi tải danh sách bài tập'
    exercises.value = []
  } finally {
    isLoadingExercises.value = false
  }
}

const openEditModal = () => {
  if (!lesson.value) return
  
  console.log('Opening edit modal for lesson:', lesson.value)
  console.log('Lesson durationSec from BE:', lesson.value.durationSec, 'Type:', typeof lesson.value.durationSec)
  
  // Xử lý durationSec: nếu là 0 hoặc null/undefined thì set về 1, ngược lại giữ nguyên
  const durationSec = (lesson.value.durationSec && lesson.value.durationSec > 0) ? lesson.value.durationSec : 1
  
  // Xử lý media hiện tại
  let currentMediaType = null
  let currentMediaPreview = null
  
  if (lesson.value.mediaUrl) {
    currentMediaType = getMediaType(lesson.value.mediaUrl)
    // Nếu là hình ảnh, sử dụng mediaUrl làm preview
    if (currentMediaType === 'IMAGE') {
      currentMediaPreview = lesson.value.mediaUrl
    }
  }
  
  editForm.value = {
    title: lesson.value.title,
    content: lesson.value.content || '',
    orderIndex: lesson.value.orderIndex,
    durationSec: durationSec,
    mediaFile: null, // File mới được chọn (nếu có)
    mediaType: currentMediaType, // Loại media hiện tại
    mediaPreview: currentMediaPreview, // Preview của media hiện tại
    currentMediaUrl: lesson.value.mediaUrl // URL của media hiện tại
  }
  
  console.log('Edit form durationSec:', editForm.value.durationSec)
  console.log('Edit form media info:', {
    mediaType: editForm.value.mediaType,
    mediaPreview: editForm.value.mediaPreview,
    currentMediaUrl: editForm.value.currentMediaUrl
  })
  showEditModal.value = true
}

const confirmDeleteLesson = () => {
  showDeleteModal.value = true
}

const handleDeleteLesson = async () => {
  if (!lesson.value) return
  
  try {
    isDeleting.value = true
    
    const response = await deleteLesson(lesson.value.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa bài học thành công', `Bài học "${lesson.value.title}" đã được xóa.`)
      
      // Redirect to section detail page
      setTimeout(() => {
        router.push(`/admin/courses/${courseId.value}/sections/${sectionId.value}`)
      }, 1500)
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa bài học')
    }
  } catch (err) {
    console.error('Error deleting lesson:', err)
    showErrorNotification('Lỗi xóa bài học', err.message || 'Có lỗi xảy ra khi xóa bài học')
  } finally {
    isDeleting.value = false
  }
}

const cancelDelete = () => {
  showDeleteModal.value = false
}

const closeEditModal = () => {
  showEditModal.value = false
  editForm.value = {
    title: '',
    content: '',
    orderIndex: 0,
    durationSec: 1,
    mediaFile: null,
    mediaType: null,
    mediaPreview: null,
    currentMediaUrl: null
  }
  // Reset markdown editor content
  if (editMarkdownEditorRef.value) {
    editMarkdownEditorRef.value.setContent('')
  }
}

const saveLessonChanges = async () => {
  // Validation
  if (!lesson.value || !editForm.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên bài học')
    return
  }
  
  if (!editForm.value.durationSec || editForm.value.durationSec < 1) {
    showErrorNotification('Lỗi', 'Thời gian học phải lớn hơn hoặc bằng 1 giây')
    return
  }
  
  try {
    isSaving.value = true
    
    // Xử lý media: luôn gửi media và mediaType, để trống khi không chọn media mới
    let mediaToSend = null
    let mediaTypeToSend = ''
    
    if (editForm.value.mediaFile) {
      // Có file mới được chọn - gửi file và mediaType
      mediaToSend = editForm.value.mediaFile
      mediaTypeToSend = editForm.value.mediaType
      console.log('Sending new media file:', editForm.value.mediaFile.name, 'Type:', editForm.value.mediaType)
    } else {
      // Không có file mới - gửi null cho media và empty string cho mediaType
      mediaToSend = null
      mediaTypeToSend = ''
      console.log('No new media selected, sending empty mediaType')
    }
    
    // Get content with actual base64 images for database storage
    const contentWithBase64 = editMarkdownEditorRef.value?.getContentWithBase64() || editForm.value.content.trim()
    
    const response = await updateLesson(lesson.value.id, {
      title: editForm.value.title.trim(),
      content: contentWithBase64, // Store actual base64 in database
      orderIndex: editForm.value.orderIndex,
      durationSec: editForm.value.durationSec
    }, mediaToSend, mediaTypeToSend)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Thông tin bài học đã được cập nhật.')
      
      // Update local lesson data
      lesson.value = {
        ...lesson.value,
        title: editForm.value.title.trim(),
        content: editForm.value.content.trim(),
        orderIndex: editForm.value.orderIndex,
        durationSec: editForm.value.durationSec
      }
      
      closeEditModal()
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi cập nhật', response.message || 'Có lỗi xảy ra khi cập nhật bài học')
    }
  } catch (err) {
    console.error('Error updating lesson:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi cập nhật', errorData.message || 'Có lỗi xảy ra khi cập nhật bài học')
    } else {
      showErrorNotification('Lỗi cập nhật', err.message || 'Có lỗi xảy ra khi cập nhật bài học')
    }
  } finally {
    isSaving.value = false
  }
}

const openCreateExerciseModal = () => {
  newExercise.value = {
    title: '',
    description: '',
    difficulty: 'EASY',
    maxScore: 10,
    timeLimitSec: null,
    orderIndex: getNextExerciseOrderIndex()
  }
  showCreateExerciseModal.value = true
}

const closeCreateExerciseModal = () => {
  showCreateExerciseModal.value = false
  newExercise.value = {
    title: '',
    description: '',
    difficulty: 'EASY',
    maxScore: 10,
    timeLimitSec: null,
    orderIndex: 1
  }
}

const saveNewExercise = async () => {
  // Validation
  if (!newExercise.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên bài tập')
    return
  }
  
  if (!newExercise.value.difficulty) {
    showErrorNotification('Lỗi', 'Vui lòng chọn độ khó bài tập')
    return
  }
  
  if (!newExercise.value.orderIndex || newExercise.value.orderIndex < 1) {
    showErrorNotification('Lỗi', 'Thứ tự phải là số lớn hơn hoặc bằng 1')
    return
  }
  
  if (!newExercise.value.maxScore || newExercise.value.maxScore < 1) {
    showErrorNotification('Lỗi', 'Điểm tối đa phải lớn hơn hoặc bằng 1')
    return
  }
  
  // timeLimitSec is optional, but if provided should be valid
  if (newExercise.value.timeLimitSec && newExercise.value.timeLimitSec < 1) {
    showErrorNotification('Lỗi', 'Thời gian giới hạn phải lớn hơn hoặc bằng 1 giây')
    return
  }
  
  try {
    isCreatingExercise.value = true
    
    const response = await createExercise({
      title: newExercise.value.title.trim(),
      difficulty: newExercise.value.difficulty,
      description: newExercise.value.description.trim() || null,
      orderIndex: newExercise.value.orderIndex,
      maxScore: newExercise.value.maxScore,
      timeLimitSec: newExercise.value.timeLimitSec || null,
      lessonId: lessonId.value
    })
    
    if (response.code === 0) {
      showSuccessNotification('Tạo bài tập thành công', `Bài tập "${newExercise.value.title}" đã được tạo.`)
      closeCreateExerciseModal()
      await fetchExercises() // Refresh exercises list
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi tạo bài tập', response.message || 'Có lỗi xảy ra khi tạo bài tập')
    }
  } catch (err) {
    console.error('Error creating exercise:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi tạo bài tập', errorData.message || 'Có lỗi xảy ra khi tạo bài tập')
    } else {
      showErrorNotification('Lỗi tạo bài tập', err.message || 'Có lỗi xảy ra khi tạo bài tập')
    }
  } finally {
    isCreatingExercise.value = false
  }
}

const openEditExerciseModal = (exercise) => {
  editingExercise.value = exercise
  editExerciseForm.value = {
    title: exercise.title,
    description: exercise.description || '',
    difficulty: exercise.difficulty || 'EASY',
    orderIndex: exercise.orderIndex || 1,
    maxScore: exercise.maxScore || 10,
    timeLimitSec: exercise.timeLimitSec || null
  }
  showEditExerciseModal.value = true
}

const closeEditExerciseModal = () => {
  showEditExerciseModal.value = false
  editingExercise.value = null
  editExerciseForm.value = {
    title: '',
    description: '',
    difficulty: 'EASY',
    orderIndex: 1,
    maxScore: 10,
    timeLimitSec: null
  }
}

const saveExerciseChanges = async () => {
  // Validation
  if (!editingExercise.value || !editExerciseForm.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên bài tập')
    return
  }
  
  if (!editExerciseForm.value.difficulty) {
    showErrorNotification('Lỗi', 'Vui lòng chọn độ khó bài tập')
    return
  }
  
  if (!editExerciseForm.value.orderIndex || editExerciseForm.value.orderIndex < 1) {
    showErrorNotification('Lỗi', 'Thứ tự phải là số lớn hơn hoặc bằng 1')
    return
  }
  
  if (!editExerciseForm.value.maxScore || editExerciseForm.value.maxScore < 1) {
    showErrorNotification('Lỗi', 'Điểm tối đa phải lớn hơn hoặc bằng 1')
    return
  }
  
  // timeLimitSec is optional, but if provided should be valid
  if (editExerciseForm.value.timeLimitSec && editExerciseForm.value.timeLimitSec < 1) {
    showErrorNotification('Lỗi', 'Thời gian giới hạn phải lớn hơn hoặc bằng 1 giây')
    return
  }
  
  try {
    isEditingExercise.value = true
    
    const response = await updateExercise(editingExercise.value.id, {
      title: editExerciseForm.value.title.trim(),
      difficulty: editExerciseForm.value.difficulty,
      description: editExerciseForm.value.description.trim() || null,
      orderIndex: editExerciseForm.value.orderIndex,
      maxScore: editExerciseForm.value.maxScore,
      timeLimitSec: editExerciseForm.value.timeLimitSec || null
    })
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Thông tin bài tập đã được cập nhật.')
      
      // Update local exercise data
      const exerciseIndex = exercises.value.findIndex(e => e.id === editingExercise.value.id)
      if (exerciseIndex !== -1) {
        exercises.value[exerciseIndex] = {
          ...exercises.value[exerciseIndex],
          title: editExerciseForm.value.title.trim(),
          description: editExerciseForm.value.description.trim(),
          difficulty: editExerciseForm.value.difficulty,
          orderIndex: editExerciseForm.value.orderIndex,
          maxScore: editExerciseForm.value.maxScore,
          timeLimitSec: editExerciseForm.value.timeLimitSec
        }
      }
      
      closeEditExerciseModal()
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi cập nhật', response.message || 'Có lỗi xảy ra khi cập nhật bài tập')
    }
  } catch (err) {
    console.error('Error updating exercise:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi cập nhật', errorData.message || 'Có lỗi xảy ra khi cập nhật bài tập')
    } else {
      showErrorNotification('Lỗi cập nhật', err.message || 'Có lỗi xảy ra khi cập nhật bài tập')
    }
  } finally {
    isEditingExercise.value = false
  }
}

const confirmDeleteExercise = (exercise) => {
  deletingExercise.value = exercise
  showDeleteExerciseModal.value = true
}

const closeDeleteExerciseModal = () => {
  showDeleteExerciseModal.value = false
  deletingExercise.value = null
}

const cancelDeleteExercise = () => {
  closeDeleteExerciseModal()
}

const handleDeleteExercise = async (exerciseId) => {
  try {
    isDeletingExercise.value = true
    const response = await deleteExercise(exerciseId)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa bài tập thành công', 'Bài tập đã được xóa.')
      closeDeleteExerciseModal()
      await fetchExercises() // Refresh exercises list
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi xóa bài tập', response.message || 'Có lỗi xảy ra khi xóa bài tập')
    }
  } catch (err) {
    console.error('Error deleting exercise:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi xóa bài tập', errorData.message || 'Có lỗi xảy ra khi xóa bài tập')
    } else {
      showErrorNotification('Lỗi xóa bài tập', err.message || 'Có lỗi xảy ra khi xóa bài tập')
    }
  } finally {
    isDeletingExercise.value = false
  }
}

const navigateToExerciseDetail = (exerciseId) => {
  router.push(`/admin/courses/${courseId.value}/sections/${sectionId.value}/lessons/${lessonId.value}/exercises/${exerciseId}`)
}

const getNextExerciseOrderIndex = () => {
  if (!exercises.value || !Array.isArray(exercises.value) || exercises.value.length === 0) return 1
  return Math.max(...exercises.value.map(e => parseInt(e.orderIndex) || 0)) + 1
}

// Media upload methods
const triggerEditMediaUpload = () => {
  editMediaInputRef.value?.click()
}

const handleEditMediaUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    let mediaType = ''
    
    // Determine media type based on file MIME type
    if (file.type.startsWith('image/')) {
      mediaType = 'IMAGE'
      // Validate file size (10MB max for images)
      if (file.size > 10 * 1024 * 1024) {
        showErrorNotification('Lỗi', 'Kích thước hình ảnh không được vượt quá 10MB')
        return
      }
    } else if (file.type.startsWith('video/')) {
      mediaType = 'VIDEO'
      // Validate file size (100MB max for videos)
      if (file.size > 100 * 1024 * 1024) {
        showErrorNotification('Lỗi', 'Kích thước video không được vượt quá 100MB')
        return
      }
    } else if (file.type.startsWith('audio/')) {
      mediaType = 'AUDIO'
      // Validate file size (50MB max for audio)
      if (file.size > 50 * 1024 * 1024) {
        showErrorNotification('Lỗi', 'Kích thước audio không được vượt quá 50MB')
        return
      }
    } else {
      showErrorNotification('Lỗi', 'Vui lòng chọn file hình ảnh, video hoặc audio hợp lệ')
      return
    }
    
    editForm.value.mediaFile = file
    editForm.value.mediaType = mediaType
    
    // Create preview for images
    if (mediaType === 'IMAGE') {
      const reader = new FileReader()
      reader.onload = (e) => {
        editForm.value.mediaPreview = e.target.result
      }
      reader.readAsDataURL(file)
    } else {
      editForm.value.mediaPreview = null
    }
  }
  event.target.value = ''
}

const removeEditMedia = () => {
  editForm.value.mediaFile = null
  editForm.value.mediaType = null
  editForm.value.mediaPreview = null
}


// Time limit validation methods
const validateTimeLimitSec = (event) => {
  const value = parseInt(event.target.value)
  if (event.target.value !== '' && (isNaN(value) || value < 1)) {
    newExercise.value.timeLimitSec = 1
    showInfoNotification('Thông báo', 'Thời gian giới hạn đã được tự động điều chỉnh về 1 giây')
  }
}

const validateEditTimeLimitSec = (event) => {
  const value = parseInt(event.target.value)
  if (event.target.value !== '' && (isNaN(value) || value < 1)) {
    editExerciseForm.value.timeLimitSec = 1
    showInfoNotification('Thông báo', 'Thời gian giới hạn đã được tự động điều chỉnh về 1 giây')
  }
}

// Duration validation method
const validateDurationSec = (event) => {
  const value = parseInt(event.target.value)
  if (isNaN(value) || value < 1) {
    editForm.value.durationSec = 1
    showInfoNotification('Thông báo', 'Thời gian học đã được tự động điều chỉnh về 1 giây')
  }
}

// Notification methods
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

const showInfoNotification = (title, message) => {
  notificationData.value = {
    type: 'info',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Lifecycle
onMounted(async () => {
  await fetchCourse()
  await fetchSection()
  await fetchLesson()
})

onBeforeUnmount(() => {
  // Cleanup if needed
})
</script>

<style scoped>
/* Ensure proper scrolling behavior */
.overflow-y-auto {
  scrollbar-width: thin;
  scrollbar-color: #cbd5e0 #f7fafc;
}

.overflow-y-auto::-webkit-scrollbar {
  width: 6px;
}

.overflow-y-auto::-webkit-scrollbar-track {
  background: #f7fafc;
}

.overflow-y-auto::-webkit-scrollbar-thumb {
  background-color: #cbd5e0;
  border-radius: 3px;
}

.overflow-y-auto::-webkit-scrollbar-thumb:hover {
  background-color: #a0aec0;
}
</style>

