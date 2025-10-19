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
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">{{ section?.title || 'Chương học' }}</span>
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
          <span class="ml-2 text-gray-600">Đang tải thông tin chương học...</span>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
          <svg class="mx-auto h-12 w-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.34 16.5c-.77.833.192 2.5 1.732 2.5z" />
          </svg>
          <h3 class="mt-2 text-sm font-medium text-red-800">Lỗi khi tải dữ liệu</h3>
          <p class="mt-1 text-sm text-red-700">{{ error }}</p>
          <button @click="fetchSection" class="mt-4 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg text-sm font-medium">
            Thử lại
          </button>
        </div>

        <!-- Content -->
        <div v-else-if="section" class="space-y-8">
          <!-- Section Overview -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <!-- Section Header -->
            <div class="p-6 border-b border-gray-200">
              <div class="flex items-start justify-between">
                <div class="flex items-start space-x-4">
                  <div class="flex-shrink-0">
                    <div class="w-16 h-16 bg-teal-100 rounded-lg flex items-center justify-center">
                      <span class="text-teal-600 font-bold text-xl">{{ section.orderIndex }}</span>
                    </div>
                  </div>
                  <div class="flex-1 min-w-0">
                    <h1 class="text-2xl font-bold text-gray-900 mb-2">{{ section.title }}</h1>
                    <div class="flex items-center space-x-6 text-sm text-gray-500">
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                        </svg>
                        <span>{{ lessons.length }} bài học</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v10a2 2 0 002 2h8a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
                        </svg>
                        <span>{{ totalExercises }} bài tập</span>
                      </div>
                    </div>
                  </div>
                </div>

                <!-- Action Buttons -->
                <div class="flex items-center space-x-3">
                  <button 
                    @click="openEditModal"
                    class="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                    Chỉnh sửa
                  </button>
                  
                  <button 
                    @click="confirmDeleteSection"
                    class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                    </svg>
                    Xóa
                  </button>
                </div>
              </div>
            </div>

            <!-- Section Stats -->
            <div class="px-6 py-4 bg-gray-50">
              <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ lessons.length }}</div>
                  <div class="text-sm text-gray-500">Bài học</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ totalExercises }}</div>
                  <div class="text-sm text-gray-500">Bài tập</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ totalQuestions }}</div>
                  <div class="text-sm text-gray-500">Câu hỏi</div>
                </div>
              </div>
            </div>
          </div>

          <!-- Lessons List -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200">
            <div class="px-6 py-4 border-b border-gray-200">
              <div class="flex items-center justify-between">
                <h2 class="text-lg font-medium text-gray-900">Danh sách bài học</h2>
                <button 
                  @click="openCreateLessonModal"
                  class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                >
                  <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm bài học
                </button>
              </div>
            </div>

            <!-- Loading State for Lessons -->
            <div v-if="isLoadingLessons" class="flex justify-center items-center py-12">
              <svg class="animate-spin h-6 w-6 text-teal-600" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              <span class="ml-2 text-gray-600">Đang tải danh sách bài học...</span>
            </div>

            <!-- Error State for Lessons -->
            <div v-else-if="lessonsError" class="px-6 py-4 text-center">
              <div class="text-red-600 mb-2">{{ lessonsError }}</div>
              <button @click="fetchLessons" class="text-sm text-teal-600 hover:text-teal-800">
                Thử lại
              </button>
            </div>

            <!-- Lessons List -->
            <div v-else-if="lessons.length > 0" class="divide-y divide-gray-200">
              <div 
                v-for="(lesson, index) in lessons" 
                :key="lesson.id"
                class="p-6 hover:bg-gray-50 transition-colors"
              >
                <div class="flex items-center justify-between">
                  <div class="flex items-center space-x-4">
                    <div class="flex-shrink-0">
                      <div class="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center">
                        <span class="text-blue-600 font-semibold text-sm">{{ index + 1 }}</span>
                      </div>
                    </div>
                    <div class="flex-1 min-w-0 w-96">
                      <h3 class="text-lg font-medium text-gray-900 truncate" :title="lesson.title">{{ lesson.title }}</h3>
                      <p class="text-sm text-gray-500 mt-1 line-clamp-2" :title="lesson.content">
                        {{ lesson.content ? lesson.content.substring(0, 80) + (lesson.content.length > 80 ? '...' : '') : 'Không có nội dung' }}
                      </p>
                      <div class="flex items-center space-x-4 mt-2 text-xs text-gray-500">
                        <span>Thứ tự: {{ lesson.orderIndex }}</span>
                        <span v-if="lesson.videoUrl" class="flex items-center">
                          <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                          </svg>
                          Video
                        </span>
                        <span v-if="lesson.imageUrl" class="flex items-center">
                          <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                          </svg>
                          Hình ảnh
                        </span>
                        <span v-if="lesson.audioUrl" class="flex items-center">
                          <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                          </svg>
                          Audio
                        </span>
                      </div>
                    </div>
                  </div>
                  
                  <div class="flex items-center space-x-3">
                    <div class="text-sm text-gray-500">
                      {{ getLessonStats(lesson) }}
                    </div>
                    <div class="flex items-center space-x-2">
                      <button 
                        @click="openEditLessonModal(lesson)"
                        class="inline-flex items-center px-2 py-1 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                        title="Chỉnh sửa bài học"
                      >
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                        </svg>
                      </button>
                      <button 
                        @click="confirmDeleteLesson(lesson)"
                        class="inline-flex items-center px-2 py-1 border border-red-300 shadow-sm text-xs font-medium rounded text-red-700 bg-white hover:bg-red-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                        title="Xóa bài học"
                      >
                        <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                        </svg>
                      </button>
                      <button 
                        @click="navigateToLessonDetail(lesson.id)"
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
            </div>

            <!-- Empty State -->
            <div v-else class="px-6 py-12 text-center">
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có bài học</h3>
              <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm bài học đầu tiên.</p>
              <div class="mt-6">
                <button 
                  @click="openCreateLessonModal"
                  class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                >
                  <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm bài học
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
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa chương học</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa chương học 
            <span class="font-semibold text-gray-900">"{{ section?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này sẽ xóa tất cả bài học và bài tập trong chương. Hành động này không thể hoàn tác.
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
            @click="handleDeleteSection" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeleting ? 'Đang xóa...' : 'Xóa chương học' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Edit Section Modal -->
    <div v-if="showEditModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-2xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa chương học</h3>
          <button @click="closeEditModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveSectionChanges" class="p-6 space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tên chương học *</label>
            <input
              v-model="editForm.title"
              type="text"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập tên chương học..."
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

    <!-- Create Lesson Modal -->
    <div v-if="showCreateLessonModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Thêm bài học mới</h3>
          <button @click="closeCreateLessonModal" class="p-1 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveNewLesson" class="p-6 space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Tên bài học *</label>
              <input
                v-model="newLesson.title"
                type="text"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập tên bài học..."
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
              <input
                v-model.number="newLesson.orderIndex"
                type="number"
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung bài học</label>
            <MarkdownEditor
              ref="newLessonMarkdownEditorRef"
              v-model="newLesson.content"
              height="200px"
              placeholder="Nhập nội dung bài học với Markdown..."
              help-text="Sử dụng Markdown để định dạng nội dung. Hỗ trợ: # Tiêu đề, **Bold**, *Italic*, - Danh sách, [Link](url), ![Image](url)"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian học (giây) *</label>
            <input
              v-model.number="newLesson.durationSec"
              @input="validateDurationSec"
              type="number"
              min="1"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập thời gian học (tối thiểu 1 giây)..."
            />
            <p class="text-xs text-gray-500 mt-1">Thời gian học phải lớn hơn hoặc bằng 1 giây</p>
          </div>

          <!-- Media File Upload -->
            <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tệp đa phương tiện (Tùy chọn)</label>
              <div class="flex items-center space-x-4">
                <div class="relative w-32 h-20">
                <!-- Image Preview -->
                <img 
                  v-if="newLesson.mediaFile && newLesson.mediaType === 'IMAGE'" 
                  :src="newLesson.mediaPreview" 
                  alt="Preview"
                  class="w-full h-full object-cover rounded-lg border border-gray-200"
                />
                <!-- Video/Audio Preview -->
                <div v-else-if="newLesson.mediaFile" class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center">
                  <div class="text-center">
                    <svg v-if="newLesson.mediaType === 'VIDEO'" class="w-6 h-6 mx-auto text-gray-400 mb-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                    </svg>
                    <svg v-else-if="newLesson.mediaType === 'AUDIO'" class="w-6 h-6 mx-auto text-gray-400 mb-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                    </svg>
                    <p class="text-xs text-gray-500">{{ newLesson.mediaType }}</p>
                  </div>
                </div>
                <!-- Empty State -->
                <div v-else class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center cursor-pointer hover:bg-gray-50 transition-colors" @click="triggerMediaUpload">
                    <svg class="w-6 h-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                  </div>
                  <input 
                  ref="mediaInputRef"
                    type="file" 
                  accept="image/*,video/*,audio/*"
                  @change="handleMediaUpload"
                    class="hidden"
                  />
                  <button
                  v-if="newLesson.mediaFile"
                  @click.stop="removeMedia"
                    class="absolute -top-2 -right-2 w-5 h-5 bg-red-500 text-white rounded-full flex items-center justify-center hover:bg-red-600"
                  >
                    <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                  </button>
                </div>
                <div class="flex-1">
                <p class="text-sm text-gray-500">
                  {{ newLesson.mediaFile ? newLesson.mediaFile.name : 'Click để chọn tệp đa phương tiện (tùy chọn)' }}
                </p>
                <p class="text-xs text-gray-400 mt-1">
                  Hỗ trợ: JPG, PNG, GIF (≤10MB) | MP4, AVI, MOV (≤100MB) | MP3, WAV, OGG (≤50MB)
                </p>
                <div v-if="newLesson.mediaType" class="mt-2">
                  <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-teal-100 text-teal-800">
                    <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path v-if="newLesson.mediaType === 'IMAGE'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                      <path v-else-if="newLesson.mediaType === 'VIDEO'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      <path v-else-if="newLesson.mediaType === 'AUDIO'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                    </svg>
                    {{ newLesson.mediaType === 'IMAGE' ? 'Hình ảnh' : newLesson.mediaType === 'VIDEO' ? 'Video' : 'Audio' }}
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div class="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              @click="closeCreateLessonModal"
              :disabled="isCreatingLesson"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 disabled:opacity-50"
            >
              Hủy
            </button>
            <button
              type="submit"
              :disabled="isCreatingLesson"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isCreatingLesson" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isCreatingLesson ? 'Đang tạo...' : 'Tạo bài học' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Edit Lesson Modal -->
    <div v-if="showEditLessonModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa bài học</h3>
          <button @click="closeEditLessonModal" class="p-1 text-gray-400 hover:text-gray-600">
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
                v-model="editLessonForm.title"
                type="text"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập tên bài học..."
              />
            </div>

            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
              <input
                v-model.number="editLessonForm.orderIndex"
                type="number"
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung bài học</label>
            <MarkdownEditor
              ref="editLessonMarkdownEditorRef"
              v-model="editLessonForm.content"
              height="200px"
              placeholder="Nhập nội dung bài học với Markdown..."
              help-text="Sử dụng Markdown để định dạng nội dung. Hỗ trợ: # Tiêu đề, **Bold**, *Italic*, - Danh sách, [Link](url), ![Image](url)"
            />
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian học (giây) *</label>
            <input
              v-model.number="editLessonForm.durationSec"
              @input="validateEditDurationSec"
              type="number"
              min="1"
              required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập thời gian học (tối thiểu 1 giây)..."
            />
            <p class="text-xs text-gray-500 mt-1">Thời gian học phải lớn hơn hoặc bằng 1 giây</p>
          </div>

          <!-- Media File Upload -->
            <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tệp đa phương tiện (Tùy chọn)</label>
              <div class="flex items-center space-x-4">
                <div class="relative w-32 h-20">
                <!-- Image Preview -->
                <img 
                  v-if="editLessonForm.mediaFile && editLessonForm.mediaType === 'IMAGE'" 
                  :src="editLessonForm.mediaPreview" 
                  alt="Preview"
                  class="w-full h-full object-cover rounded-lg border border-gray-200"
                />
                <!-- Video/Audio Preview -->
                <div v-else-if="editLessonForm.mediaFile" class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center">
                  <div class="text-center">
                    <svg v-if="editLessonForm.mediaType === 'VIDEO'" class="w-6 h-6 mx-auto text-gray-400 mb-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                    </svg>
                    <svg v-else-if="editLessonForm.mediaType === 'AUDIO'" class="w-6 h-6 mx-auto text-gray-400 mb-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                    </svg>
                    <p class="text-xs text-gray-500">{{ editLessonForm.mediaType }}</p>
                  </div>
                </div>
                <!-- Empty State -->
                <div v-else class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center cursor-pointer hover:bg-gray-50 transition-colors" @click="triggerEditMediaUpload">
                    <svg class="w-6 h-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                  </div>
                  <input 
                  ref="editMediaInputRef"
                    type="file" 
                  accept="image/*,video/*,audio/*"
                  @change="handleEditMediaUpload"
                    class="hidden"
                  />
                  <button
                  v-if="editLessonForm.mediaFile"
                  @click.stop="removeEditMedia"
                    class="absolute -top-2 -right-2 w-5 h-5 bg-red-500 text-white rounded-full flex items-center justify-center hover:bg-red-600"
                  >
                    <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                    </svg>
                  </button>
                </div>
                <div class="flex-1">
                <p class="text-sm text-gray-500">
                  {{ editLessonForm.mediaFile ? editLessonForm.mediaFile.name : 'Click để chọn tệp đa phương tiện (tùy chọn)' }}
                </p>
                <p class="text-xs text-gray-400 mt-1">
                  Hỗ trợ: JPG, PNG, GIF (≤10MB) | MP4, AVI, MOV (≤100MB) | MP3, WAV, OGG (≤50MB)
                </p>
                <div v-if="editLessonForm.mediaType" class="mt-2">
                  <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-teal-100 text-teal-800">
                    <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path v-if="editLessonForm.mediaType === 'IMAGE'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                      <path v-else-if="editLessonForm.mediaType === 'VIDEO'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      <path v-else-if="editLessonForm.mediaType === 'AUDIO'" stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                    </svg>
                    {{ editLessonForm.mediaType === 'IMAGE' ? 'Hình ảnh' : editLessonForm.mediaType === 'VIDEO' ? 'Video' : 'Audio' }}
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div class="flex justify-end space-x-3 pt-4">
            <button
              type="button"
              @click="closeEditLessonModal"
              :disabled="isEditingLesson"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 disabled:opacity-50"
            >
              Hủy
            </button>
            <button
              type="submit"
              :disabled="isEditingLesson"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isEditingLesson" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isEditingLesson ? 'Đang lưu...' : 'Lưu thay đổi' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete Lesson Confirmation Modal -->
    <div v-if="showDeleteLessonModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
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
            <span class="font-semibold text-gray-900">"{{ deletingLesson?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này sẽ xóa tất cả bài tập và câu hỏi trong bài học. Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="cancelDeleteLesson" 
            :disabled="isDeletingLesson"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteLesson(deletingLesson.id)" 
            :disabled="isDeletingLesson"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeletingLesson" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeletingLesson ? 'Đang xóa...' : 'Xóa bài học' }}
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
import MarkdownEditor from '../../components/MarkdownEditor.vue'
import { getCourseById, getCourseSectionsByCourseId, getLessonsBySectionId, getExercisesByLessonId, deleteCourseSection, updateCourseSection, createLesson, updateLesson, deleteLesson } from '../../services/courseService'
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

// Data state
const course = ref(null)
const section = ref(null)
const lessons = ref([])
const isLoading = ref(false)
const isLoadingLessons = ref(false)
const error = ref(null)
const lessonsError = ref(null)

// Delete confirmation state
const showDeleteModal = ref(false)
const isDeleting = ref(false)

// Delete lesson confirmation state
const showDeleteLessonModal = ref(false)
const isDeletingLesson = ref(false)
const deletingLesson = ref(null)

// Edit section modal state
const showEditModal = ref(false)
const isSaving = ref(false)
const editForm = ref({
  title: '',
  orderIndex: 0
})

// Create lesson modal state
const showCreateLessonModal = ref(false)
const isCreatingLesson = ref(false)
const newLesson = ref({
  title: '',
  content: '',
  orderIndex: 0,
  durationSec: 1,
  mediaFile: null,
  mediaType: null,
  mediaPreview: null
})

// File input refs
const mediaInputRef = ref(null)

// Markdown editor refs
const newLessonMarkdownEditorRef = ref(null)
const editLessonMarkdownEditorRef = ref(null)

// Edit lesson modal state
const showEditLessonModal = ref(false)
const isEditingLesson = ref(false)
const editingLesson = ref(null)
const editLessonForm = ref({
  title: '',
  content: '',
  orderIndex: 0,
  durationSec: 1,
  mediaFile: null,
  mediaType: null,
  mediaPreview: null
})

// Edit file input refs
const editMediaInputRef = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Computed properties
const totalExercises = computed(() => {
  return lessons.value.reduce((total, lesson) => {
    return total + (lesson.exercises?.length || 0)
  }, 0)
})

const totalQuestions = computed(() => {
  return lessons.value.reduce((total, lesson) => {
    const lessonQuestions = lesson.exercises?.reduce((exerciseTotal, exercise) => {
      return exerciseTotal + (exercise.questions?.length || 0)
    }, 0) || 0
    return total + lessonQuestions
  }, 0)
})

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
    // Don't set error here as it's not critical for section detail
  }
}

const fetchSection = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    if (!courseId.value || !sectionId.value) {
      throw new Error('Course ID and Section ID are required')
    }
    
    // First fetch course sections to get the specific section
    const response = await getCourseSectionsByCourseId(courseId.value)
    
    if (response.code === 0 && response.result) {
      const sectionList = new CourseSectionListResponse(response.result)
      const foundSection = sectionList.sections.find(s => s.id === sectionId.value)
      
      if (foundSection) {
        section.value = foundSection
        console.log('Section loaded:', section.value)
        
        // Fetch lessons for this section
        await fetchLessons()
      } else {
        throw new Error('Không tìm thấy chương học')
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin chương học')
    }
  } catch (err) {
    console.error('Error fetching section:', err)
    error.value = err.message || 'Có lỗi xảy ra khi tải thông tin chương học'
  } finally {
    isLoading.value = false
  }
}

const fetchLessons = async () => {
  if (!sectionId.value) return
  
  try {
    isLoadingLessons.value = true
    lessonsError.value = null
    
    const response = await getLessonsBySectionId(sectionId.value)
    console.log('Raw response from getLessonsBySectionId:', response)
    
    if (response.code === 0 && response.result) {
      const lessonList = new LessonListResponse(response.result)
      lessons.value = lessonList.lessons
      console.log('Lessons loaded:', lessons.value)
      
      // Log durationSec for each lesson
      lessons.value.forEach((lesson, index) => {
        console.log(`Lesson ${index + 1} (${lesson.title}): durationSec = ${lesson.durationSec}, type = ${typeof lesson.durationSec}`)
      })
      
      // Fetch exercises for each lesson to get accurate exercise count
      await fetchExercisesForAllLessons()
    } else {
      throw new Error(response.message || 'Không thể tải danh sách bài học')
    }
  } catch (err) {
    console.error('Error fetching lessons:', err)
    lessonsError.value = err.message || 'Có lỗi xảy ra khi tải danh sách bài học'
    lessons.value = []
  } finally {
    isLoadingLessons.value = false
  }
}

const fetchExercisesForAllLessons = async () => {
  if (!lessons.value || lessons.value.length === 0) return
  
  try {
    console.log('Fetching exercises for all lessons...')
    
    // Fetch exercises for each lesson in parallel
    const exercisePromises = lessons.value.map(async (lesson) => {
      try {
        const response = await getExercisesByLessonId(lesson.id)
        if (response.code === 0 && response.result) {
          lesson.exercises = response.result
          console.log(`Lesson "${lesson.title}" has ${response.result.length} exercises`)
        } else {
          lesson.exercises = []
          console.log(`Lesson "${lesson.title}" has no exercises`)
        }
      } catch (error) {
        console.error(`Error fetching exercises for lesson ${lesson.id}:`, error)
        lesson.exercises = []
      }
    })
    
    await Promise.all(exercisePromises)
    console.log('All exercises fetched successfully')
  } catch (error) {
    console.error('Error fetching exercises for all lessons:', error)
  }
}

const openEditModal = () => {
  if (!section.value) return
  
  editForm.value = {
    title: section.value.title,
    orderIndex: section.value.orderIndex
  }
  showEditModal.value = true
}

const closeEditModal = () => {
  showEditModal.value = false
  editForm.value = {
    title: '',
    orderIndex: 0
  }
}

const saveSectionChanges = async () => {
  if (!section.value || !editForm.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên chương học')
    return
  }
  
  try {
    isSaving.value = true
    
    const response = await updateCourseSection(section.value.id, {
      title: editForm.value.title.trim(),
      orderIndex: editForm.value.orderIndex,
      courseId: courseId.value
    })
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Thông tin chương học đã được cập nhật.')
      
      // Update local section data
      section.value.title = editForm.value.title.trim()
      section.value.orderIndex = editForm.value.orderIndex
      
      closeEditModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật chương học')
    }
  } catch (err) {
    console.error('Error updating section:', err)
    showErrorNotification('Lỗi cập nhật', err.message || 'Có lỗi xảy ra khi cập nhật chương học')
  } finally {
    isSaving.value = false
  }
}

const confirmDeleteSection = () => {
  showDeleteModal.value = true
}

const handleDeleteSection = async () => {
  if (!section.value) return
  
  try {
    isDeleting.value = true
    
    const response = await deleteCourseSection(section.value.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa chương học thành công', `Chương học "${section.value.title}" đã được xóa.`)
      
      // Redirect to course edit page
      setTimeout(() => {
        router.push(`/admin/courses/${courseId.value}/edit`)
      }, 1500)
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa chương học')
    }
  } catch (err) {
    console.error('Error deleting section:', err)
    showErrorNotification('Lỗi xóa chương học', err.message || 'Có lỗi xảy ra khi xóa chương học')
  } finally {
    isDeleting.value = false
  }
}

const cancelDelete = () => {
  showDeleteModal.value = false
}

const closeDeleteLessonModal = () => {
  showDeleteLessonModal.value = false
  deletingLesson.value = null
}

const cancelDeleteLesson = () => {
  closeDeleteLessonModal()
}

const openCreateLessonModal = () => {
  newLesson.value = {
    title: '',
    content: '',
    orderIndex: getNextLessonOrderIndex(),
    durationSec: 1,
    mediaFile: null,
    mediaType: null,
    mediaPreview: null
  }
  showCreateLessonModal.value = true
}

const closeCreateLessonModal = () => {
  showCreateLessonModal.value = false
  newLesson.value = {
    title: '',
    content: '',
    orderIndex: 0,
    durationSec: 1,
    mediaFile: null,
    mediaType: null,
    mediaPreview: null
  }
  // Reset markdown editor content
  if (newLessonMarkdownEditorRef.value) {
    newLessonMarkdownEditorRef.value.setContent('')
  }
}

const saveNewLesson = async () => {
  // Validation
  if (!newLesson.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên bài học')
    return
  }
  
  if (!newLesson.value.durationSec || newLesson.value.durationSec < 1) {
    showErrorNotification('Lỗi', 'Thời gian học phải lớn hơn hoặc bằng 1 giây')
    return
  }
  
  try {
    isCreatingLesson.value = true
    
    // Call createLesson without media fields when not provided
    const hasMedia = !!newLesson.value.mediaFile
    const response = await createLesson({
      title: newLesson.value.title.trim(),
      content: newLesson.value.content.trim(),
      orderIndex: newLesson.value.orderIndex,
      durationSec: newLesson.value.durationSec,
      courseSectionId: sectionId.value
    }, hasMedia ? newLesson.value.mediaFile : null, hasMedia ? newLesson.value.mediaType : null)
    
    if (response.code === 0) {
      showSuccessNotification('Tạo bài học thành công', `Bài học "${newLesson.value.title}" đã được tạo.`)
      closeCreateLessonModal()
      await fetchLessons() // Refresh lessons list
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi tạo bài học', response.message || 'Có lỗi xảy ra khi tạo bài học')
    }
  } catch (err) {
    console.error('Error creating lesson:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi tạo bài học', errorData.message || 'Có lỗi xảy ra khi tạo bài học')
    } else {
      showErrorNotification('Lỗi tạo bài học', err.message || 'Có lỗi xảy ra khi tạo bài học')
    }
  } finally {
    isCreatingLesson.value = false
  }
}

const openEditLessonModal = (lesson) => {
  editingLesson.value = lesson
  console.log('Opening edit modal for lesson:', lesson)
  console.log('Lesson durationSec from BE:', lesson.durationSec, 'Type:', typeof lesson.durationSec)
  
  // Xử lý durationSec: nếu là 0 hoặc null/undefined thì set về 1, ngược lại giữ nguyên
  const durationSec = (lesson.durationSec && lesson.durationSec > 0) ? lesson.durationSec : 1
  
  editLessonForm.value = {
    title: lesson.title,
    content: lesson.content || '',
    orderIndex: lesson.orderIndex,
    durationSec: durationSec,
    mediaFile: null,
    mediaType: null,
    mediaPreview: null
  }
  
  console.log('Edit form durationSec:', editLessonForm.value.durationSec)
  showEditLessonModal.value = true
}

const closeEditLessonModal = () => {
  showEditLessonModal.value = false
  editingLesson.value = null
  editLessonForm.value = {
    title: '',
    content: '',
    orderIndex: 0,
    durationSec: 1,
    mediaFile: null,
    mediaType: null,
    mediaPreview: null
  }
  // Reset markdown editor content
  if (editLessonMarkdownEditorRef.value) {
    editLessonMarkdownEditorRef.value.setContent('')
  }
}

const saveLessonChanges = async () => {
  // Validation
  if (!editingLesson.value || !editLessonForm.value.title.trim()) {
    showErrorNotification('Lỗi', 'Vui lòng nhập tên bài học')
    return
  }
  
  if (!editLessonForm.value.durationSec || editLessonForm.value.durationSec < 1) {
    showErrorNotification('Lỗi', 'Thời gian học phải lớn hơn hoặc bằng 1 giây')
    return
  }
  
  try {
    isEditingLesson.value = true
    
    const response = await updateLesson(editingLesson.value.id, {
      title: editLessonForm.value.title.trim(),
      content: editLessonForm.value.content.trim(),
      orderIndex: editLessonForm.value.orderIndex,
      durationSec: editLessonForm.value.durationSec,
      courseSectionId: sectionId.value
    }, editLessonForm.value.mediaFile, editLessonForm.value.mediaType)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Thông tin bài học đã được cập nhật.')
      
      // Update local lesson data
      const lessonIndex = lessons.value.findIndex(l => l.id === editingLesson.value.id)
      if (lessonIndex !== -1) {
        lessons.value[lessonIndex] = {
          ...lessons.value[lessonIndex],
          title: editLessonForm.value.title.trim(),
          content: editLessonForm.value.content.trim(),
          orderIndex: editLessonForm.value.orderIndex,
          durationSec: editLessonForm.value.durationSec
        }
      }
      
      closeEditLessonModal()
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
    isEditingLesson.value = false
  }
}

const confirmDeleteLesson = (lesson) => {
  deletingLesson.value = lesson
  showDeleteLessonModal.value = true
}

const handleDeleteLesson = async (lessonId) => {
  try {
    isDeletingLesson.value = true
    const response = await deleteLesson(lessonId)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa bài học thành công', 'Bài học đã được xóa.')
      closeDeleteLessonModal()
      await fetchLessons() // Refresh lessons list
    } else {
      // Hiển thị lỗi từ response BE
      showErrorNotification('Lỗi xóa bài học', response.message || 'Có lỗi xảy ra khi xóa bài học')
    }
  } catch (err) {
    console.error('Error deleting lesson:', err)
    
    // Kiểm tra nếu có response từ BE
    if (err.response && err.response.data) {
      const errorData = err.response.data
      showErrorNotification('Lỗi xóa bài học', errorData.message || 'Có lỗi xảy ra khi xóa bài học')
    } else {
      showErrorNotification('Lỗi xóa bài học', err.message || 'Có lỗi xảy ra khi xóa bài học')
    }
  } finally {
    isDeletingLesson.value = false
  }
}

const navigateToLessonDetail = (lessonId) => {
  router.push(`/admin/courses/${courseId.value}/sections/${sectionId.value}/lessons/${lessonId}`)
}

const getNextLessonOrderIndex = () => {
  if (lessons.value.length === 0) return 1
  return Math.max(...lessons.value.map(l => l.orderIndex)) + 1
}

const getLessonStats = (lesson) => {
  const exercisesCount = lesson.exercises?.length || 0
  const questionsCount = lesson.exercises?.reduce((total, exercise) => {
    return total + (exercise.questions?.length || 0)
  }, 0) || 0
  
  return `${exercisesCount} bài tập, ${questionsCount} câu hỏi`
}

// Media upload methods
const triggerMediaUpload = () => {
  mediaInputRef.value?.click()
}

const handleMediaUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    // Determine media type
    let mediaType = null
    let maxSize = 0
    let errorMessage = ''
    
    if (file.type.startsWith('image/')) {
      mediaType = 'IMAGE'
      maxSize = 10 * 1024 * 1024 // 10MB
      errorMessage = 'Kích thước hình ảnh không được vượt quá 10MB'
    } else if (file.type.startsWith('video/')) {
      mediaType = 'VIDEO'
      maxSize = 100 * 1024 * 1024 // 100MB
      errorMessage = 'Kích thước video không được vượt quá 100MB'
    } else if (file.type.startsWith('audio/')) {
      mediaType = 'AUDIO'
      maxSize = 50 * 1024 * 1024 // 50MB
      errorMessage = 'Kích thước audio không được vượt quá 50MB'
    } else {
      showErrorNotification('Lỗi', 'Vui lòng chọn file hình ảnh, video hoặc audio hợp lệ')
      return
    }
    
    // Validate file size
    if (file.size > maxSize) {
      showErrorNotification('Lỗi', errorMessage)
      return
    }
    
    // Set media file and type
    newLesson.value.mediaFile = file
    newLesson.value.mediaType = mediaType
    
    // Create preview for images
    if (mediaType === 'IMAGE') {
      const reader = new FileReader()
      reader.onload = (e) => {
        newLesson.value.mediaPreview = e.target.result
      }
      reader.readAsDataURL(file)
    } else {
      newLesson.value.mediaPreview = null
    }
  }
  event.target.value = ''
}

const removeMedia = () => {
  newLesson.value.mediaFile = null
  newLesson.value.mediaType = null
  newLesson.value.mediaPreview = null
}

// Edit lesson media upload methods
const triggerEditMediaUpload = () => {
  editMediaInputRef.value?.click()
}

const handleEditMediaUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    // Determine media type
    let mediaType = null
    let maxSize = 0
    let errorMessage = ''
    
    if (file.type.startsWith('image/')) {
      mediaType = 'IMAGE'
      maxSize = 10 * 1024 * 1024 // 10MB
      errorMessage = 'Kích thước hình ảnh không được vượt quá 10MB'
    } else if (file.type.startsWith('video/')) {
      mediaType = 'VIDEO'
      maxSize = 100 * 1024 * 1024 // 100MB
      errorMessage = 'Kích thước video không được vượt quá 100MB'
    } else if (file.type.startsWith('audio/')) {
      mediaType = 'AUDIO'
      maxSize = 50 * 1024 * 1024 // 50MB
      errorMessage = 'Kích thước audio không được vượt quá 50MB'
    } else {
      showErrorNotification('Lỗi', 'Vui lòng chọn file hình ảnh, video hoặc audio hợp lệ')
      return
    }
    
    // Validate file size
    if (file.size > maxSize) {
      showErrorNotification('Lỗi', errorMessage)
      return
    }
    
    // Set media file and type
    editLessonForm.value.mediaFile = file
    editLessonForm.value.mediaType = mediaType
    
    // Create preview for images
    if (mediaType === 'IMAGE') {
      const reader = new FileReader()
      reader.onload = (e) => {
        editLessonForm.value.mediaPreview = e.target.result
      }
      reader.readAsDataURL(file)
    } else {
      editLessonForm.value.mediaPreview = null
    }
  }
  event.target.value = ''
}

const removeEditMedia = () => {
  editLessonForm.value.mediaFile = null
  editLessonForm.value.mediaType = null
  editLessonForm.value.mediaPreview = null
}

// Duration validation methods
const validateDurationSec = (event) => {
  const value = parseInt(event.target.value)
  if (isNaN(value) || value < 1) {
    newLesson.value.durationSec = 1
    showInfoNotification('Thông báo', 'Thời gian học đã được tự động điều chỉnh về 1 giây')
  }
}

const validateEditDurationSec = (event) => {
  const value = parseInt(event.target.value)
  if (isNaN(value) || value < 1) {
    editLessonForm.value.durationSec = 1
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

/* Line clamp utility for text truncation */
.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

/* Truncate utility for single line */
.truncate {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
</style>
