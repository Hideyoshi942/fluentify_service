<template>
  <div class="h-screen bg-gray-50 flex flex-col">
    <!-- Header -->
    <AdminHeader @toggleMobileMenu="adminStore.toggleMobileMenu" />

    <div class="flex flex-1 overflow-hidden">
      <!-- Sidebar -->
      <AdminSidebar :activeTab="adminStore.activeTab" :tabs="adminStore.tabs" @tabNavigate="adminStore.navigateToTab" />

      <!-- Mobile Sidebar -->
      <AdminMobileSidebar :showMobileMenu="adminStore.showMobileMenu" :activeTab="adminStore.activeTab"
        :tabs="adminStore.tabs" @closeMobileMenu="adminStore.closeMobileMenu" @tabNavigate="adminStore.navigateToTab" />

      <!-- Main Content -->
      <main class="flex-1 overflow-y-auto p-4 md:p-8">
        <!-- Breadcrumb -->
        <div class="mb-6">
          <nav class="flex" aria-label="Breadcrumb">
            <ol class="inline-flex items-center space-x-1 md:space-x-3">
              <li class="inline-flex items-center">
                <router-link to="/admin"
                  class="inline-flex items-center text-sm font-medium text-gray-700 hover:text-teal-600">
                  <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                    <path
                      d="M10.707 2.293a1 1 0 00-1.414 0l-7 7a1 1 0 001.414 1.414L4 10.414V17a1 1 0 001 1h2a1 1 0 001-1v-2a1 1 0 011-1h2a1 1 0 011 1v2a1 1 0 001 1h2a1 1 0 001-1v-6.586l.293.293a1 1 0 001.414-1.414l-7-7z">
                    </path>
                  </svg>
                  Admin
                </router-link>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd"
                      d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"
                      clip-rule="evenodd"></path>
                  </svg>
                  <router-link to="/admin/courses"
                    class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">Quản lý khóa
                    học</router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd"
                      d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"
                      clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">Chỉnh sửa khóa học</span>
                </div>
              </li>
            </ol>
          </nav>
        </div>

        <!-- Loading State -->
        <div v-if="isLoading" class="flex justify-center items-center py-12">
          <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor"
              d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
            </path>
          </svg>
          <span class="ml-2 text-gray-600">Đang tải thông tin khóa học...</span>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
          <svg class="mx-auto h-12 w-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
              d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.34 16.5c-.77.833.192 2.5 1.732 2.5z" />
          </svg>
          <h3 class="mt-2 text-sm font-medium text-red-800">Lỗi khi tải dữ liệu</h3>
          <p class="mt-1 text-sm text-red-700">{{ error }}</p>
          <button @click="fetchCourse"
            class="mt-4 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg text-sm font-medium">
            Thử lại
          </button>
        </div>

        <!-- Content -->
        <div v-else-if="course" class="space-y-8">
          <!-- Course Overview Section -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <!-- Course Header -->
            <div class="p-6 border-b border-gray-200">
              <div class="flex items-start justify-between">
                <div class="flex items-start space-x-4">
                  <!-- Course Image -->
                  <div class="flex-shrink-0">
                    <div class="w-20 h-20 bg-gray-100 rounded-lg overflow-hidden">
                      <img v-if="course.imageUrl" :src="course.imageUrl" :alt="course.title"
                        class="w-full h-full object-cover" @error="handleImageError" />
                      <div v-else
                        class="w-full h-full bg-gradient-to-br from-teal-100 to-blue-100 flex items-center justify-center">
                        <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                  </div>

                  <!-- Course Info -->
                  <div class="flex-1 min-w-0">
                    <div class="flex items-center space-x-3 mb-2">
                      <h1 class="text-2xl font-bold text-gray-900 truncate">{{ course.title }}</h1>
                      <span :class="[
                        'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium',
                        course.published
                          ? 'bg-green-100 text-green-800'
                          : 'bg-yellow-100 text-yellow-800'
                      ]">
                        {{ course.published ? 'Đang hoạt động' : 'Không hoạt động' }}
                      </span>
                    </div>

                    <div class="text-gray-600 mb-3">
                      <MarkdownViewer 
                        :content="course.description"
                      >
                        <template #empty>
                          Không có mô tả
                        </template>
                      </MarkdownViewer>
                    </div>

                    <div class="flex items-center space-x-6 text-sm text-gray-500">
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M7 7h.01M7 3h5c.512 0 1.024.195 1.414.586l7 7a2 2 0 010 2.828l-7 7a2 2 0 01-2.828 0l-7-7A1.994 1.994 0 013 12V7a4 4 0 014-4z" />
                        </svg>
                        <span>{{ course.theme || 'Chưa phân loại' }}</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
                        </svg>
                        <span>{{ course.level || 'Chưa xác định' }}</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                            d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
                        </svg>
                        <span>{{ course.language || 'Chưa xác định' }}</span>
                      </div>
                    </div>
                  </div>
                </div>

                <!-- Action Buttons -->
                <div class="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-2">
                  <!-- Status Toggle -->
                  <div class="flex items-center space-x-2">
                    <button @click="toggleCourseStatus" :disabled="isUpdatingStatus"
                      class="relative inline-flex h-7 w-12 items-center rounded-full transition-colors focus:outline-none focus:ring-2 focus:ring-teal-500 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed"
                      :class="course.published ? 'bg-teal-600' : 'bg-gray-200'">
                      <span class="inline-block h-5 w-5 transform rounded-full bg-white transition-transform"
                        :class="course.published ? 'translate-x-6' : 'translate-x-1'"></span>
                    </button>
                    <span class="text-sm text-gray-600 whitespace-nowrap">
                      {{ course.published ? 'Hoạt động' : 'Không hoạt động' }}
                    </span>
                  </div>

                  <!-- Action Buttons -->
                  <div class="flex flex-col sm:flex-row gap-2">
                    <button @click="openEditModal"
                      class="inline-flex items-center justify-center px-3 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 min-w-[100px]">
                      <svg class="w-4 h-4 mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                      </svg>
                      Chỉnh sửa
                    </button>

                    <button @click="confirmDeleteCourse"
                      class="inline-flex items-center justify-center px-3 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 min-w-[80px]">
                      <svg class="w-4 h-4 mr-1.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                      </svg>
                      Xóa
                    </button>
                  </div>
                </div>
              </div>
            </div>

            <!-- Course Stats -->
            <div class="px-6 py-4 bg-gray-50">
              <div class="grid grid-cols-1 md:grid-cols-5 gap-4">
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ courseSections.length }}</div>
                  <div class="text-sm text-gray-500">Chương học</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ totalLessons }}</div>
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
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ formatDate(course.createdAt) }}</div>
                  <div class="text-sm text-gray-500">Ngày tạo</div>
                </div>
              </div>
            </div>
          </div>

          <!-- Course Sections -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200">
            <div class="px-6 py-4 border-b border-gray-200">
              <div class="flex items-center justify-between">
                <h2 class="text-lg font-medium text-gray-900">Danh sách chương học</h2>
                <button @click="openCreateSectionModal"
                  class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500">
                  <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                      d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm chương
                </button>
              </div>
            </div>

            <!-- Loading State for Sections -->
            <div v-if="isLoadingSections" class="flex justify-center items-center py-12">
              <svg class="animate-spin h-6 w-6 text-teal-600" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor"
                  d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
                </path>
              </svg>
              <span class="ml-2 text-gray-600">Đang tải danh sách chương học...</span>
            </div>

            <!-- Error State for Sections -->
            <div v-else-if="sectionsError" class="px-6 py-4 text-center">
              <div class="text-red-600 mb-2">{{ sectionsError }}</div>
              <button @click="fetchCourseSections" class="text-sm text-teal-600 hover:text-teal-800">
                Thử lại
              </button>
            </div>

            <!-- Sections List -->
            <div v-else-if="courseSections.length > 0" class="divide-y divide-gray-200">
              <div v-for="(section, index) in courseSections" :key="section.id"
                class="p-6 hover:bg-gray-50 transition-colors">
                <div class="flex items-center justify-between">
                  <div class="flex items-center space-x-4">
                    <div class="flex-shrink-0">
                      <div class="w-10 h-10 bg-teal-100 rounded-lg flex items-center justify-center">
                        <span class="text-teal-600 font-semibold text-sm">{{ index + 1 }}</span>
                      </div>
                    </div>
                    <div class="flex-1 min-w-0">
                      <h3 class="text-lg font-medium text-gray-900">{{ section.title }}</h3>
                      <p class="text-sm text-gray-500">Thứ tự: {{ section.orderIndex }}</p>
                    </div>
                  </div>

                  <div class="flex items-center space-x-3">
                    <div class="text-sm text-gray-500">
                      {{ getSectionStats(section) }}
                    </div>
                    <button @click="navigateToSectionDetail(section.id)"
                      class="inline-flex items-center px-3 py-2 border border-gray-300 shadow-sm text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500">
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
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                  d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có chương học</h3>
              <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm chương học đầu tiên.</p>
              <div class="mt-6">
                <button @click="openCreateSectionModal"
                  class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500">
                  <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                      d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm chương học
                </button>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>

    <!-- Notification Toast -->
    <NotificationToast :show="showNotification" :type="notificationData.type" :title="notificationData.title"
      :message="notificationData.message" @close="closeNotification" />

    <!-- Edit Course Modal -->
    <div v-if="showEditModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-4xl w-full max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa khóa học</h3>
          <button @click="closeEditModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <!-- Tab Navigation -->
        <div class="border-b border-gray-200">
          <nav class="flex space-x-8 px-6" aria-label="Tabs">
            <button @click="editModalTab = 'edit'" 
              :class="[
                'py-4 px-1 border-b-2 font-medium text-sm transition-colors',
                editModalTab === 'edit' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
              </svg>
              Chỉnh sửa
            </button>
            <button @click="editModalTab = 'preview'" 
              :class="[
                'py-4 px-1 border-b-2 font-medium text-sm transition-colors',
                editModalTab === 'preview' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
              </svg>
              Xem trước
            </button>
          </nav>
        </div>

        <!-- Tab Content -->
        <div class="p-6">
          <!-- Edit Tab -->
          <div v-if="editModalTab === 'edit'">
            <form @submit.prevent="saveCourseChanges" class="space-y-4">
              <!-- Course Image -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Hình ảnh khóa học</label>
                <div class="flex items-center space-x-4">
                  <div class="relative w-32 h-24">
                    <img v-if="editForm.imageUrl" :src="editForm.imageUrl" :alt="editForm.title"
                      class="w-full h-full object-cover rounded-lg border border-gray-200" />
                    <div v-else
                      class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center">
                      <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z">
                        </path>
                      </svg>
                    </div>
                  </div>
                  <div>
                    <input type="file" accept="image/*" @change="handleImageChange"
                      class="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-teal-50 file:text-teal-700 hover:file:bg-teal-100" />
                    <p class="text-xs text-gray-500 mt-1">Chọn hình ảnh mới (JPG, PNG)</p>
                  </div>
                </div>
              </div>

          <!-- Title -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề *</label>
            <input v-model="editForm.title" type="text" required
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500" />
          </div>

          <!-- Theme -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Chủ đề *</label>
            <div class="relative">
              <select v-model="editForm.theme" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn chủ đề</option>
                <option value="Grammar">Grammar</option>
                <option value="Vocabulary">Vocabulary</option>
                <option value="Speaking">Speaking</option>
                <option value="Listening">Listening</option>
                <option value="Reading">Reading</option>
                <option value="Writing">Writing</option>
                <option value="Conversation">Conversation</option>
                <option value="Pronunciation">Pronunciation</option>
                <option value="Culture">Culture</option>
                <option value="Other">Other</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Description -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả *</label>
            <MarkdownEditor
              ref="descriptionEditor"
              v-model="editForm.description"
              height="300px"
              help-text="Hỗ trợ Markdown. Bạn có thể chuyển đổi giữa chế độ WYSIWYG và Markdown."
              placeholder="Nhập mô tả khóa học..."
            />
          </div>

          <!-- Language -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ *</label>
            <div class="relative">
              <select v-model="editForm.language" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn ngôn ngữ</option>
                <option value="English">English</option>
                <option value="Japanese">日本語</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Level -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ *</label>
            <div class="relative">
              <select v-model="editForm.level" required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Chọn cấp độ</option>
                <option value="Beginner">Cơ bản</option>
                <option value="A1">A1</option>
                <option value="A2">A2</option>
                <option value="B1">B1</option>
                <option value="B2">B2</option>
                <option value="C1">C1</option>
                <option value="C2">C2</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <!-- Published Status -->
          <div>
            <label class="flex items-center">
              <input v-model="editForm.published" type="checkbox"
                class="rounded border-gray-300 text-teal-600 shadow-sm focus:border-teal-300 focus:ring focus:ring-teal-200 focus:ring-opacity-50" />
              <span class="ml-2 text-sm text-gray-700">Xuất bản khóa học</span>
            </label>
          </div>

              <!-- Action Buttons -->
              <div class="flex justify-end space-x-3 pt-4 border-t border-gray-200">
                <button type="button" @click="closeEditModal"
                  class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
                  Hủy
                </button>
                <button type="submit" :disabled="isSaving"
                  class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center">
                  <svg v-if="isSaving" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor"
                      d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
                    </path>
                  </svg>
                  {{ isSaving ? 'Đang lưu...' : 'Lưu thay đổi' }}
                </button>
              </div>
            </form>
          </div>

          <!-- Preview Tab -->
          <div v-else-if="editModalTab === 'preview'" class="space-y-6">
            <!-- Course Preview Header -->
            <div class="bg-gray-50 rounded-lg p-6">
              <div class="flex items-start space-x-4">
                <!-- Course Image Preview -->
                <div class="flex-shrink-0">
                  <div class="w-20 h-20 bg-gray-100 rounded-lg overflow-hidden">
                    <img v-if="editForm.imageUrl" :src="editForm.imageUrl" :alt="editForm.title"
                      class="w-full h-full object-cover" />
                    <div v-else
                      class="w-full h-full bg-gradient-to-br from-teal-100 to-blue-100 flex items-center justify-center">
                      <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                      </svg>
                    </div>
                  </div>
                </div>

                <!-- Course Info Preview -->
                <div class="flex-1 min-w-0">
                  <div class="flex items-center space-x-3 mb-2">
                    <h2 class="text-2xl font-bold text-gray-900">{{ editForm.title || 'Tiêu đề khóa học' }}</h2>
                    <span :class="[
                      'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium',
                      editForm.published
                        ? 'bg-green-100 text-green-800'
                        : 'bg-yellow-100 text-yellow-800'
                    ]">
                      {{ editForm.published ? 'Đang hoạt động' : 'Không hoạt động' }}
                    </span>
                  </div>

                  <div class="text-gray-600 mb-3">
                    <MarkdownViewer 
                      :content="editForm.description"
                    >
                      <template #empty>
                        Không có mô tả
                      </template>
                    </MarkdownViewer>
                  </div>

                  <div class="flex items-center space-x-6 text-sm text-gray-500">
                    <div class="flex items-center">
                      <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M7 7h.01M7 3h5c.512 0 1.024.195 1.414.586l7 7a2 2 0 010 2.828l-7 7a2 2 0 01-2.828 0l-7-7A1.994 1.994 0 013 12V7a4 4 0 014-4z" />
                      </svg>
                      <span>{{ editForm.theme || 'Chưa phân loại' }}</span>
                    </div>
                    <div class="flex items-center">
                      <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
                      </svg>
                      <span>{{ editForm.level || 'Chưa xác định' }}</span>
                    </div>
                    <div class="flex items-center">
                      <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                          d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
                      </svg>
                      <span>{{ editForm.language || 'Chưa xác định' }}</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <!-- Preview Action Buttons -->
            <div class="flex justify-end space-x-3 pt-4 border-t border-gray-200">
              <button type="button" @click="editModalTab = 'edit'"
                class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
                <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                </svg>
                Quay lại chỉnh sửa
              </button>
              <button type="button" @click="closeEditModal"
                class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
                Đóng
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Create Section Modal -->
    <div v-if="showCreateSectionModal"
      class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-lg w-full">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">Thêm chương học mới</h3>
          <button @click="closeCreateSectionModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>

        <form @submit.prevent="saveNewSection" class="p-6 space-y-4">
          <!-- Section Title -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề chương *</label>
            <input v-model="newSection.title" type="text" required placeholder="Nhập tiêu đề chương học"
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500" />
          </div>

          <!-- Order Index -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
            <input v-model.number="newSection.orderIndex" type="number" required min="1"
              :placeholder="`Thứ tự tiếp theo: ${getNextOrderIndex()}`"
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500" />
          </div>

          <!-- Action Buttons -->
          <div class="flex justify-end space-x-3 pt-4 border-t border-gray-200">
            <button type="button" @click="closeCreateSectionModal"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
              Hủy
            </button>
            <button type="submit" :disabled="isCreatingSection"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center">
              <svg v-if="isCreatingSection" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none"
                viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor"
                  d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
                </path>
              </svg>
              {{ isCreatingSection ? 'Đang tạo...' : 'Tạo chương' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa khóa học</h3>
          </div>
        </div>

        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa khóa học
            <span class="font-semibold text-gray-900">"{{ course?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này không thể hoàn tác. Tất cả dữ liệu liên quan đến khóa học sẽ bị xóa vĩnh viễn.
          </p>
        </div>

        <div class="flex justify-end space-x-3">
          <button @click="cancelDelete" :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50">
            Hủy
          </button>
          <button @click="handleDeleteCourse" :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center">
            <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor"
                d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z">
              </path>
            </svg>
            {{ isDeleting ? 'Đang xóa...' : 'Xóa khóa học' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, nextTick, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'
import NotificationToast from '../../components/NotificationToast.vue'
import { getCourseById, getCourseSectionsByCourseId, getLessonsBySectionId, getExercisesByLessonId, deleteCourse, publishCourse, unpublishCourse, updateCourse, createCourseSection } from '../../services/courseService'
import { CourseSectionListResponse, LessonListResponse } from '../../dto/responses/course/courseResponse'
import MarkdownEditor from '../../components/MarkdownEditor.vue'
import MarkdownViewer from '../../components/MarkdownViewer.vue'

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

// Data state
const course = ref(null)
const courseSections = ref([])
const isLoading = ref(false)
const isLoadingSections = ref(false)
const error = ref(null)
const sectionsError = ref(null)
const isUpdatingStatus = ref(false)

// Delete confirmation state
const showDeleteModal = ref(false)
const isDeleting = ref(false)

// Edit course modal state
const showEditModal = ref(false)
const isSaving = ref(false)
const editModalTab = ref('edit') // 'edit' or 'preview'
const editForm = ref({
  title: '',
  theme: '',
  description: '',
  language: '',
  level: '',
  published: false,
  imageUrl: '',
  newImageFile: null
})

// Create section modal state
const showCreateSectionModal = ref(false)
const isCreatingSection = ref(false)
const newSection = ref({
  title: '',
  orderIndex: 1,
  courseId: ''
})

// Markdown editor ref
const descriptionEditor = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Computed properties
const totalLessons = computed(() => {
  return courseSections.value.reduce((total, section) => {
    return total + (section.lessons?.length || 0)
  }, 0)
})

const totalExercises = computed(() => {
  return courseSections.value.reduce((total, section) => {
    const sectionExercises = section.lessons?.reduce((lessonTotal, lesson) => {
      return lessonTotal + (lesson.exercises?.length || 0)
    }, 0) || 0
    return total + sectionExercises
  }, 0)
})

const totalQuestions = computed(() => {
  return courseSections.value.reduce((total, section) => {
    const sectionQuestions = section.lessons?.reduce((lessonTotal, lesson) => {
      const lessonQuestions = lesson.exercises?.reduce((exerciseTotal, exercise) => {
        return exerciseTotal + (exercise.questions?.length || 0)
      }, 0) || 0
      return lessonTotal + lessonQuestions
    }, 0) || 0
    return total + sectionQuestions
  }, 0)
})

// Methods
const fetchCourse = async () => {
  try {
    isLoading.value = true
    error.value = null

    const courseId = route.params.id
    if (!courseId) {
      throw new Error('Course ID is required')
    }

    const response = await getCourseById(courseId)

    if (response.code === 0 && response.result) {
      course.value = response.result
      console.log('Course loaded:', course.value)

      // Fetch course sections after course is loaded
      await fetchCourseSections()
    } else {
      throw new Error(response.message || 'Không thể tải thông tin khóa học')
    }
  } catch (err) {
    console.error('Error fetching course:', err)
    error.value = err.message || 'Có lỗi xảy ra khi tải thông tin khóa học'
  } finally {
    isLoading.value = false
  }
}

const fetchCourseSections = async () => {
  if (!course.value?.id) return

  try {
    isLoadingSections.value = true
    sectionsError.value = null

    const response = await getCourseSectionsByCourseId(course.value.id)

    if (response.code === 0 && response.result) {
      const sectionList = new CourseSectionListResponse(response.result)
      // Sort sections by orderIndex ascending (numeric)
      courseSections.value = (sectionList.sections || []).slice().sort((a, b) => {
        const aIdx = parseInt(a?.orderIndex) || 0
        const bIdx = parseInt(b?.orderIndex) || 0
        return aIdx - bIdx
      })
      console.log('Course sections loaded (sorted by orderIndex):', courseSections.value)
      
      // Fetch lessons and exercises for all sections to get accurate counts
      await fetchLessonsAndExercisesForAllSections()
    } else {
      throw new Error(response.message || 'Không thể tải danh sách chương học')
    }
  } catch (err) {
    console.error('Error fetching course sections:', err)
    sectionsError.value = err.message || 'Có lỗi xảy ra khi tải danh sách chương học'
    courseSections.value = []
  } finally {
    isLoadingSections.value = false
  }
}

const fetchLessonsAndExercisesForAllSections = async () => {
  if (!courseSections.value || courseSections.value.length === 0) return
  
  try {
    console.log('Fetching lessons and exercises for all sections...')
    
    // Fetch lessons for each section first
    const sectionPromises = courseSections.value.map(async (section) => {
      try {
        const lessonsResponse = await getLessonsBySectionId(section.id)
        if (lessonsResponse.code === 0 && lessonsResponse.result) {
          const lessonList = new LessonListResponse(lessonsResponse.result)
          section.lessons = lessonList.lessons
          console.log(`Section "${section.title}" has ${lessonList.lessons.length} lessons`)
          
          // Then fetch exercises for each lesson in this section
          if (section.lessons && section.lessons.length > 0) {
            const exercisePromises = section.lessons.map(async (lesson) => {
              try {
                const exercisesResponse = await getExercisesByLessonId(lesson.id)
                if (exercisesResponse.code === 0 && exercisesResponse.result) {
                  lesson.exercises = exercisesResponse.result
                  console.log(`Lesson "${lesson.title}" has ${exercisesResponse.result.length} exercises`)
                } else {
                  lesson.exercises = []
                }
              } catch (error) {
                console.error(`Error fetching exercises for lesson ${lesson.id}:`, error)
                lesson.exercises = []
              }
            })
            
            await Promise.all(exercisePromises)
          }
        } else {
          section.lessons = []
          console.log(`Section "${section.title}" has no lessons`)
        }
      } catch (error) {
        console.error(`Error fetching lessons for section ${section.id}:`, error)
        section.lessons = []
      }
    })
    
    await Promise.all(sectionPromises)
    console.log('All lessons and exercises fetched successfully')
  } catch (error) {
    console.error('Error fetching lessons and exercises for all sections:', error)
  }
}

const toggleCourseStatus = async () => {
  if (isUpdatingStatus.value || !course.value) return

  try {
    isUpdatingStatus.value = true

    let response
    if (course.value.published) {
      response = await unpublishCourse(course.value.id)
    } else {
      response = await publishCourse(course.value.id)
    }

    if (response.code === 0) {
      course.value.published = !course.value.published

      showSuccessNotification(
        course.value.published ? 'Xuất bản thành công' : 'Tạm dừng thành công',
        course.value.published
          ? `Khóa học "${course.value.title}" đã được xuất bản.`
          : `Khóa học "${course.value.title}" đã được tạm dừng.`
      )
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật trạng thái khóa học')
    }
  } catch (error) {
    console.error('Error toggling course status:', error)
    showErrorNotification('Lỗi cập nhật trạng thái', error.message || 'Có lỗi xảy ra khi cập nhật trạng thái khóa học.')
  } finally {
    isUpdatingStatus.value = false
  }
}

const openEditModal = () => {
  if (!course.value) return

  // Populate edit form with current course data
  editForm.value = {
    title: course.value.title || '',
    theme: course.value.theme || '',
    description: course.value.description || '',
    language: course.value.language || '',
    level: course.value.level || '',
    published: course.value.published || false,
    imageUrl: course.value.imageUrl || '',
    newImageFile: null
  }

  showEditModal.value = true
  
  // Initialize editor with current description after modal is shown
  nextTick(() => {
    if (descriptionEditor.value) {
      descriptionEditor.value.setContent(editForm.value.description)
    }
  })
}

const closeEditModal = () => {
  showEditModal.value = false
  editModalTab.value = 'edit' // Reset to edit tab
  editForm.value = {
    title: '',
    theme: '',
    description: '',
    language: '',
    level: '',
    published: false,
    imageUrl: '',
    newImageFile: null
  }
}

const handleImageChange = (event) => {
  const file = event.target.files[0]
  if (file) {
    editForm.value.newImageFile = file
    const reader = new FileReader()
    reader.onload = (e) => {
      editForm.value.imageUrl = e.target.result
    }
    reader.readAsDataURL(file)
  }
}

const onDescriptionChange = (markdown) => {
  editForm.value.description = markdown
}

const saveCourseChanges = async () => {
  if (!course.value) return

  try {
    isSaving.value = true

    // Get description from editor
    let description = editForm.value.description
    if (descriptionEditor.value) {
      description = descriptionEditor.value.getContent()
    }

    // Prepare course data for update – align with CourseUpdateRequest DTO
    const courseData = {
      title: editForm.value.title,
      description: description,
      language: editForm.value.language,
      imageUrl: editForm.value.imageUrl || '',
      level: editForm.value.level,
      isPublished: !!editForm.value.published
    }

    console.log('Updating course:', course.value.id, courseData)

    // Call update API
    const response = await updateCourse(course.value.id, courseData, editForm.value.newImageFile)

    if (response.code === 0) {
      // Update local course data
      Object.assign(course.value, {
        title: editForm.value.title,
        theme: editForm.value.theme,
        description: editForm.value.description,
        language: editForm.value.language,
        level: editForm.value.level,
        published: editForm.value.published,
        imageUrl: editForm.value.imageUrl
      })

      showSuccessNotification('Cập nhật thành công', 'Thông tin khóa học đã được cập nhật.')
      closeEditModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật khóa học')
    }
  } catch (error) {
    console.error('Error updating course:', error)
    showErrorNotification('Lỗi cập nhật', error.message || 'Có lỗi xảy ra khi cập nhật khóa học')
  } finally {
    isSaving.value = false
  }
}

const confirmDeleteCourse = () => {
  showDeleteModal.value = true
}

const handleDeleteCourse = async () => {
  if (!course.value) return

  try {
    isDeleting.value = true

    const response = await deleteCourse(course.value.id)

    if (response.code === 0) {
      showSuccessNotification('Xóa khóa học thành công', `Khóa học "${course.value.title}" đã được xóa.`)

      // Redirect to admin courses page
      setTimeout(() => {
        router.push('/admin')
      }, 1500)
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa khóa học')
    }
  } catch (err) {
    console.error('Error deleting course:', err)
    showErrorNotification('Lỗi xóa khóa học', err.message || 'Có lỗi xảy ra khi xóa khóa học')
  } finally {
    isDeleting.value = false
  }
}

const cancelDelete = () => {
  showDeleteModal.value = false
}

const openCreateSectionModal = () => {
  if (!course.value) return

  // Initialize new section form
  newSection.value = {
    title: '',
    description: '',
    orderIndex: getNextOrderIndex(),
    courseId: course.value.id
  }

  showCreateSectionModal.value = true
}

const closeCreateSectionModal = () => {
  showCreateSectionModal.value = false
  newSection.value = {
    title: '',
    description: '',
    orderIndex: 1,
    courseId: ''
  }
}

const saveNewSection = async () => {
  if (!course.value) return

  try {
    isCreatingSection.value = true

    // Prepare section data
    const sectionData = {
      title: newSection.value.title,
      description: newSection.value.description,
      orderIndex: newSection.value.orderIndex,
      courseId: course.value.id
    }

    console.log('Creating new section:', sectionData)

    // Call create API
    const response = await createCourseSection(sectionData)

    if (response.code === 0) {
      showSuccessNotification('Tạo chương thành công', `Chương "${newSection.value.title}" đã được tạo thành công.`)

      // Refresh sections list
      await fetchCourseSections()

      closeCreateSectionModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi tạo chương học')
    }
  } catch (error) {
    console.error('Error creating section:', error)
    showErrorNotification('Lỗi tạo chương', error.message || 'Có lỗi xảy ra khi tạo chương học')
  } finally {
    isCreatingSection.value = false
  }
}

const getNextOrderIndex = () => {
  if (courseSections.value.length === 0) {
    return 1
  }

  // Find the highest orderIndex and add 1
  const maxOrderIndex = Math.max(
    ...courseSections.value.map(s => parseInt(s.orderIndex) || 0)
  )

  return maxOrderIndex + 1
}

const navigateToSectionDetail = (sectionId) => {
  router.push(`/admin/courses/${course.value.id}/sections/${sectionId}`)
}

const getSectionStats = (section) => {
  const lessonsCount = section.lessons?.length || 0
  const exercisesCount = section.lessons?.reduce((total, lesson) => {
    return total + (lesson.exercises?.length || 0)
  }, 0) || 0

  return `${lessonsCount} bài học, ${exercisesCount} bài tập`
}

const handleImageError = (event) => {
  event.target.style.display = 'none'
  const placeholder = event.target.parentElement.querySelector('.image-placeholder')
  if (placeholder) {
    placeholder.style.display = 'flex'
  }
}

const formatDate = (dateString) => {
  if (!dateString) return 'N/A'
  try {
    const date = new Date(dateString)
    return date.toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit'
    })
  } catch (error) {
    return dateString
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
  
  // Check if we should auto-open edit modal
  if (route.query.edit === '1') {
    // Wait for course to be loaded, then open edit modal
    if (course.value) {
      openEditModal()
    } else {
      // If course is not loaded yet, wait for it
      const unwatch = watch(course, (newCourse) => {
        if (newCourse) {
          openEditModal()
          unwatch() // Stop watching
        }
      })
    }
    
    // Clean query to avoid reopening on refresh
    router.replace({ path: route.path, query: { ...route.query, edit: undefined } })
  }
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