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
                  <router-link to="/admin/placement-test"
                    class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">
                    Quản lý bài kiểm tra
                  </router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd"
                      d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"
                      clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">
                    {{ placementTest?.title || 'Chi tiết bài kiểm tra' }}
                  </span>
                </div>
              </li>
            </ol>
          </nav>
        </div>

        <!-- Loading State -->
        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-teal-600"></div>
          <span class="ml-2 text-gray-600">Đang tải...</span>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-4">
          <div class="flex">
            <svg class="w-5 h-5 text-red-400" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd"
                d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z"
                clip-rule="evenodd"></path>
            </svg>
            <div class="ml-3">
              <h3 class="text-sm font-medium text-red-800">Lỗi tải dữ liệu</h3>
              <p class="mt-1 text-sm text-red-700">{{ error }}</p>
            </div>
          </div>
        </div>

        <!-- Content -->
        <div v-else-if="placementTest" class="space-y-6">
          <!-- Header Section -->
          <div class="bg-white rounded-lg shadow-sm p-6">
            <div class="flex items-start justify-between">
              <div class="flex-1">
                <h1 class="text-2xl font-bold text-gray-900 mb-2">{{ placementTest.title }}</h1>
                <p v-if="placementTest.description" class="text-gray-600 mb-4">{{ placementTest.description }}</p>
                
                <!-- Tags -->
                <div class="flex flex-wrap gap-2">
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                    {{ placementTest.language }}
                  </span>
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                    {{ placementTest.placementType }}
                  </span>
                  <span v-if="placementTest.levelTag && placementTest.levelTag !== 'NONE'" 
                    class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-purple-100 text-purple-800">
                    {{ placementTest.levelTag }}
                  </span>
                </div>
              </div>
              
              <!-- Actions -->
              <div class="flex items-center space-x-3">
                <button @click="goBack" 
                  class="px-4 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50 transition-colors">
                  <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18" />
                  </svg>
                  Quay lại
                </button>
                <button @click="editPlacementTest" 
                  class="px-4 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 transition-colors">
                  <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                  </svg>
                  Chỉnh sửa
                </button>
                <button @click="confirmDelete" 
                  class="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors">
                  <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                  </svg>
                  Xóa
                </button>
              </div>
            </div>
          </div>

          <!-- Details Grid -->
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <!-- Duration -->
            <div class="bg-white rounded-lg shadow-sm p-6">
              <div class="flex items-center">
                <div class="p-3 rounded-full bg-blue-100">
                  <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                </div>
                <div class="ml-4">
                  <p class="text-sm font-medium text-gray-600">Thời lượng</p>
                  <p class="text-2xl font-bold text-gray-900">{{ placementTest.duration }} phút</p>
                </div>
              </div>
            </div>

            <!-- Created Date -->
            <div class="bg-white rounded-lg shadow-sm p-6">
              <div class="flex items-center">
                <div class="p-3 rounded-full bg-green-100">
                  <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                </div>
                <div class="ml-4">
                  <p class="text-sm font-medium text-gray-600">Ngày tạo</p>
                  <p class="text-lg font-semibold text-gray-900">{{ formatDate(placementTest.createdAt) }}</p>
                </div>
              </div>
            </div>

            <!-- Last Updated -->
            <div class="bg-white rounded-lg shadow-sm p-6">
              <div class="flex items-center">
                <div class="p-3 rounded-full bg-yellow-100">
                  <svg class="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
                  </svg>
                </div>
                <div class="ml-4">
                  <p class="text-sm font-medium text-gray-600">Cập nhật lần cuối</p>
                  <p class="text-lg font-semibold text-gray-900">{{ formatDate(placementTest.updatedAt) }}</p>
                </div>
              </div>
            </div>
          </div>

          <!-- Additional Information -->
          <div class="bg-white rounded-lg shadow-sm p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-4">Thông tin chi tiết</h3>
            <dl class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <dt class="text-sm font-medium text-gray-500">ID</dt>
                <dd class="mt-1 text-sm text-gray-900 font-mono">{{ placementTest.id }}</dd>
              </div>
              <div>
                <dt class="text-sm font-medium text-gray-500">Trạng thái</dt>
                <dd class="mt-1">
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                    Hoạt động
                  </span>
                </dd>
              </div>
            </dl>
          </div>

          <!-- Questions Section -->
          <div class="bg-white rounded-lg shadow-sm p-6">
            <div class="flex items-center justify-between mb-4">
              <h3 class="text-lg font-semibold text-gray-900">Danh sách câu hỏi</h3>
              <div class="flex items-center space-x-2">
                <span class="text-sm text-gray-500">Tổng cộng: {{ placementTest.questions?.length || 0 }} câu hỏi</span>
                <button @click="openCreateQuestionModal" class="px-3 py-1 text-sm bg-teal-600 text-white rounded-md hover:bg-teal-700 transition-colors">
                  <svg class="w-4 h-4 inline mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm câu hỏi
                </button>
              </div>
            </div>

            <!-- Questions Table -->
            <div v-if="placementTest.questions && placementTest.questions.length > 0" class="overflow-x-auto">
              <table class="min-w-full divide-y divide-gray-200">
                <thead class="bg-gray-50">
                  <tr>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      STT
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Nội dung câu hỏi
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Loại câu hỏi
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Kỹ năng
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Độ khó
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Ngày tạo
                    </th>
                    <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                      Thao tác
                    </th>
                  </tr>
                </thead>
                <tbody class="bg-white divide-y divide-gray-200">
                  <tr v-for="(question, index) in placementTest.questions" :key="question.id" 
                    @click="viewQuestionDetail(question)"
                    class="hover:bg-gray-50 cursor-pointer">
                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                      {{ index + 1 }}
                    </td>
                    <td class="px-6 py-4 text-sm text-gray-900">
                      <div class="max-w-xs">
                        <p class="truncate" :title="question.stem">{{ question.stem || 'Chưa có nội dung' }}</p>
                      </div>
                    </td>
                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                        :class="getQuestionTypeClass(question.type)">
                        {{ getQuestionTypeLabel(question.type) }}
                      </span>
                    </td>
                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                        {{ getSkillLabel(question.skill) }}
                      </span>
                    </td>
                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                        :class="getDifficultyClass(question.difficulty)">
                        {{ getDifficultyLabel(question.difficulty) }}
                      </span>
                    </td>
                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                      {{ formatDate(question.createdAt) }}
                    </td>
                    <td class="px-6 py-4 whitespace-nowrap text-sm font-medium" @click.stop>
                      <button @click="confirmDeleteQuestion(question)" 
                        class="text-red-600 hover:text-red-900 transition-colors">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                        </svg>
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            <!-- Empty State -->
            <div v-else class="text-center py-12">
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có câu hỏi</h3>
              <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm câu hỏi đầu tiên cho bài kiểm tra này.</p>
              <div class="mt-6">
                <button @click="openCreateQuestionModal" class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500">
                  <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                  </svg>
                  Thêm câu hỏi đầu tiên
                </button>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>

    <!-- Edit Modal -->
    <div v-if="showEditModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeEditModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Chỉnh sửa bài kiểm tra</h3>
          <button @click="closeEditModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <form @submit.prevent="handleEditSubmit" class="space-y-4">
          <!-- Title -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề</label>
            <input v-model.trim="editForm.title" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập tiêu đề" />
            <p v-if="editErrors.title" class="mt-1 text-sm text-red-600">{{ editErrors.title }}</p>
          </div>

          <!-- Description -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <textarea v-model.trim="editForm.description" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Mô tả ngắn..." />
            <p v-if="editErrors.description" class="mt-1 text-sm text-red-600">{{ editErrors.description }}</p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Duration -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thời lượng (phút)</label>
              <input v-model.number="editForm.duration" @input="normalizeEditDuration" type="number" min="1" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Ví dụ: 30" />
              <p v-if="editErrors.duration" class="mt-1 text-sm text-red-600">{{ editErrors.duration }}</p>
            </div>

            <!-- LevelTag -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ</label>
              <div class="relative">
                <select v-model="editForm.levelTag" :disabled="!editForm.language || !editForm.placementType || editForm.placementType==='FIRST_TEST'" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 disabled:bg-gray-100 disabled:text-gray-400 appearance-none pr-10">
                  <option disabled value="">{{ !editForm.language ? 'Chọn ngôn ngữ trước' : (!editForm.placementType ? 'Chọn loại kiểm tra trước' : (editForm.placementType==='FIRST_TEST' ? 'Không cần chọn với First Test' : 'Chọn cấp độ')) }}</option>
                  <option v-for="opt in editLevelTagOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editErrors.levelTag" class="mt-1 text-sm text-red-600">{{ editErrors.levelTag }}</p>
            </div>

            <!-- Language -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ</label>
              <div class="relative">
                <select v-model="editForm.language" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                  <option disabled value="">Chọn ngôn ngữ</option>
                  <option v-for="opt in languageOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editErrors.language" class="mt-1 text-sm text-red-600">{{ editErrors.language }}</p>
            </div>

            <!-- PlacementType -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Loại kiểm tra</label>
              <div class="relative">
                <select v-model="editForm.placementType" :disabled="!editForm.language" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 disabled:bg-gray-100 disabled:text-gray-400 appearance-none pr-10">
                  <option disabled value="">{{ editForm.language ? 'Chọn loại' : 'Chọn ngôn ngữ trước' }}</option>
                  <option v-for="opt in editPlacementTypeOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editErrors.placementType" class="mt-1 text-sm text-red-600">{{ editErrors.placementType }}</p>
            </div>
          </div>

          <div class="flex items-center justify-end gap-3 pt-2">
            <button type="button" @click="closeEditModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
            <button type="submit" :disabled="isUpdating" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
              <span v-if="isUpdating" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang cập nhật...
              </span>
              <span v-else>Cập nhật</span>
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Create Question Modal -->
    <div v-if="showCreateQuestionModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeCreateQuestionModal"></div>
      <div class="relative bg-white w-full max-w-4xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Tạo câu hỏi mới</h3>
          <button @click="closeCreateQuestionModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <!-- Tab Navigation -->
        <div class="border-b border-gray-200 mb-6">
          <nav class="-mb-px flex space-x-8">
            <button @click="createQuestionTab = 'single'" 
              :class="[
                'py-2 px-1 border-b-2 font-medium text-sm',
                createQuestionTab === 'single' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              Tạo câu hỏi lẻ
            </button>
            <button @click="createQuestionTab = 'batch'" 
              :class="[
                'py-2 px-1 border-b-2 font-medium text-sm',
                createQuestionTab === 'batch' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              Tạo theo lô (Import Excel)
            </button>
          </nav>
        </div>

        <!-- Single Question Form -->
        <div v-if="createQuestionTab === 'single'">
          <form @submit.prevent="handleCreateSingleQuestion" class="space-y-4">
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <!-- Skill -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Kỹ năng</label>
                <div class="relative">
                  <select v-model="singleQuestionForm.skill" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                    <option disabled value="">Chọn kỹ năng</option>
                    <option v-for="skill in skillOptions" :key="skill.value" :value="skill.value">{{ skill.label }}</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
                <p v-if="singleQuestionErrors.skill" class="mt-1 text-sm text-red-600">{{ singleQuestionErrors.skill }}</p>
              </div>

              <!-- Question Type -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Loại câu hỏi</label>
                <div class="relative">
                  <select v-model="singleQuestionForm.type" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                    <option disabled value="">Chọn loại câu hỏi</option>
                    <option v-for="type in questionTypeOptions" :key="type.value" :value="type.value">{{ type.label }}</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
                <p v-if="singleQuestionErrors.type" class="mt-1 text-sm text-red-600">{{ singleQuestionErrors.type }}</p>
              </div>

              <!-- Difficulty -->
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Độ khó</label>
                <div class="relative">
                  <select v-model="singleQuestionForm.difficulty" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                    <option disabled value="">Chọn độ khó</option>
                    <option v-for="difficulty in difficultyOptions" :key="difficulty.value" :value="difficulty.value">{{ difficulty.label }}</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
                <p v-if="singleQuestionErrors.difficulty" class="mt-1 text-sm text-red-600">{{ singleQuestionErrors.difficulty }}</p>
              </div>
            </div>

            <!-- Media File -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Media (tùy chọn)</label>
              <input type="file" @change="onMediaFileChange" :accept="mediaAccept"
                class="w-full text-sm text-gray-700 file:mr-3 file:py-2 file:px-3 file:rounded file:border-0 file:text-sm file:font-medium file:bg-teal-50 file:text-teal-700 hover:file:bg-teal-100" />
              <div class="mt-1 flex items-center gap-2">
                <p v-if="singleQuestionErrors.media" class="text-sm text-red-600">{{ singleQuestionErrors.media }}</p>
                <p v-if="selectedMediaName && detectedMediaType" class="text-xs text-gray-500">Đã chọn: {{ selectedMediaName }}
                  <span class="ml-2 inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-medium"
                    :class="detectedMediaType==='IMAGE' ? 'bg-blue-100 text-blue-700' : (detectedMediaType==='VIDEO' ? 'bg-purple-100 text-purple-700' : 'bg-amber-100 text-amber-700')">
                    {{ detectedMediaType }}
                  </span>
                </p>
              </div>
            </div>

            <!-- Stem -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung câu hỏi</label>
              <textarea v-model.trim="singleQuestionForm.stem" rows="4" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập nội dung câu hỏi..."></textarea>
              <p v-if="singleQuestionErrors.stem" class="mt-1 text-sm text-red-600">{{ singleQuestionErrors.stem }}</p>
            </div>

            <!-- Explanation -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Giải thích</label>
              <textarea v-model.trim="singleQuestionForm.explanation" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập giải thích cho câu hỏi..."></textarea>
              <p v-if="singleQuestionErrors.explanation" class="mt-1 text-sm text-red-600">{{ singleQuestionErrors.explanation }}</p>
            </div>

            <div class="flex items-center justify-end gap-3 pt-2">
              <button type="button" @click="closeCreateQuestionModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
              <button type="submit" :disabled="isCreatingQuestion" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
                <span v-if="isCreatingQuestion" class="flex items-center">
                  <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Đang tạo...
                </span>
                <span v-else>Tạo câu hỏi</span>
              </button>
            </div>
          </form>
        </div>

        <!-- Batch Import Form -->
        <div v-if="createQuestionTab === 'batch'">
          <div class="space-y-4">
            <!-- File Upload -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Chọn file Excel</label>
              <div class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md hover:border-gray-400 transition-colors">
                <div class="space-y-1 text-center">
                  <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                    <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
                  </svg>
                  <div class="flex text-sm text-gray-600">
                    <label for="file-upload" class="relative cursor-pointer bg-white rounded-md font-medium text-teal-600 hover:text-teal-500 focus-within:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-teal-500">
                      <span>Tải lên file</span>
                      <input id="file-upload" name="file-upload" type="file" class="sr-only" accept=".xlsx,.xls" @change="handleFileUpload" />
                    </label>
                    <p class="pl-1">hoặc kéo thả vào đây</p>
                  </div>
                  <p class="text-xs text-gray-500">XLSX, XLS tối đa 10MB</p>
                </div>
              </div>
              <p v-if="batchQuestionErrors.file" class="mt-1 text-sm text-red-600">{{ batchQuestionErrors.file }}</p>
            </div>

            <!-- File Info -->
            <div v-if="selectedFile" class="bg-blue-50 border border-blue-200 rounded-md p-3">
              <div class="flex items-center">
                <svg class="w-5 h-5 text-blue-400 mr-2" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M4 4a2 2 0 012-2h4.586A2 2 0 0112 2.586L15.414 6A2 2 0 0116 7.414V16a2 2 0 01-2 2H6a2 2 0 01-2-2V4zm2 6a1 1 0 011-1h6a1 1 0 110 2H7a1 1 0 01-1-1zm1 3a1 1 0 100 2h6a1 1 0 100-2H7z" clip-rule="evenodd" />
                </svg>
                <div>
                  <p class="text-sm font-medium text-blue-800">{{ selectedFile.name }}</p>
                  <p class="text-xs text-blue-600">{{ formatFileSize(selectedFile.size) }}</p>
                </div>
                <button @click="removeFile" class="ml-auto text-blue-400 hover:text-blue-600">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>
            </div>

            <!-- Template Download -->
            <div class="bg-gray-50 border border-gray-200 rounded-md p-4">
              <div class="flex items-center">
                <svg class="w-5 h-5 text-gray-400 mr-2" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M3 17a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm3.293-7.707a1 1 0 011.414 0L9 10.586V3a1 1 0 112 0v7.586l1.293-1.293a1 1 0 111.414 1.414l-3 3a1 1 0 01-1.414 0l-3-3a1 1 0 010-1.414z" clip-rule="evenodd" />
                </svg>
                <div>
                  <p class="text-sm font-medium text-gray-700">Tải template Excel</p>
                  <p class="text-xs text-gray-500">Sử dụng template này để tạo file import</p>
                </div>
                <button @click="downloadTemplate" class="ml-auto px-3 py-1 text-sm bg-gray-600 text-white rounded hover:bg-gray-700">
                  Tải xuống
                </button>
              </div>
            </div>

            <div class="flex items-center justify-end gap-3 pt-2">
              <button type="button" @click="closeCreateQuestionModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
              <button @click="handleBatchImport" :disabled="!selectedFile || isImporting" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
                <span v-if="isImporting" class="flex items-center">
                  <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Đang import...
                </span>
                <span v-else>Import câu hỏi</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeDeleteModal"></div>
      <div class="relative bg-white w-full max-w-md rounded-lg shadow-lg p-6">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0 w-10 h-10 mx-auto bg-red-100 rounded-full flex items-center justify-center">
            <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
        </div>
        
        <div class="text-center">
          <h3 class="text-lg font-medium text-gray-900 mb-2">Xác nhận xóa</h3>
          <p class="text-sm text-gray-500 mb-6">
            Bạn có chắc chắn muốn xóa bài kiểm tra 
            <span class="font-medium text-gray-900">"{{ placementTest?.title }}"</span>?
            <br>
            <span class="text-red-600">Hành động này không thể hoàn tác.</span>
          </p>
          
          <div class="flex items-center justify-center space-x-3">
            <button @click="closeDeleteModal" 
              class="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 transition-colors">
              Huỷ
            </button>
            <button @click="handleDelete" :disabled="isDeleting"
              class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors">
              <span v-if="isDeleting" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang xóa...
              </span>
              <span v-else>Xóa</span>
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Question Detail Modal -->
    <div v-if="showQuestionDetailModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeQuestionDetailModal"></div>
      <div class="relative bg-white w-full max-w-6xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Chi tiết câu hỏi</h3>
          <button @click="closeQuestionDetailModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <!-- Question Info -->
        <div v-if="selectedQuestion" class="mb-6">
          <div class="bg-gray-50 rounded-lg p-6">
            <!-- Question Content -->
            <div class="mb-4">
              <h4 class="text-xl font-semibold text-gray-900 mb-3">{{ selectedQuestion.stem }}</h4>
              
              <!-- Tags -->
              <div class="flex flex-wrap gap-2 mb-4">
                <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-blue-100 text-blue-800">
                  {{ getSkillLabel(selectedQuestion.skill) }}
                </span>
                <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium"
                  :class="getQuestionTypeClass(selectedQuestion.type)">
                  {{ getQuestionTypeLabel(selectedQuestion.type) }}
                </span>
                <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium"
                  :class="getDifficultyClass(selectedQuestion.difficulty)">
                  {{ getDifficultyLabel(selectedQuestion.difficulty) }}
                </span>
              </div>
            </div>

            <!-- Media Section -->
            <div v-if="selectedQuestion.mediaUrl" class="mb-4">
              <h5 class="text-sm font-medium text-gray-700 mb-2">Media:</h5>
              <div class="bg-white rounded-lg p-3 border">
                <!-- Audio Player -->
                <audio v-if="isAudioFile(selectedQuestion.mediaUrl)" controls class="w-full">
                  <source :src="selectedQuestion.mediaUrl" type="audio/mpeg">
                  <source :src="selectedQuestion.mediaUrl" type="audio/wav">
                  <source :src="selectedQuestion.mediaUrl" type="audio/ogg">
                  Trình duyệt của bạn không hỗ trợ phát âm thanh.
                </audio>
                
                <!-- Video Player -->
                <video v-else-if="isVideoFile(selectedQuestion.mediaUrl)" controls class="w-full max-w-md">
                  <source :src="selectedQuestion.mediaUrl" type="video/mp4">
                  <source :src="selectedQuestion.mediaUrl" type="video/webm">
                  <source :src="selectedQuestion.mediaUrl" type="video/ogg">
                  Trình duyệt của bạn không hỗ trợ phát video.
                </video>
                
                <!-- Image -->
                <img v-else-if="isImageFile(selectedQuestion.mediaUrl)" 
                  :src="selectedQuestion.mediaUrl" 
                  :alt="selectedQuestion.stem"
                  class="max-w-full h-auto rounded-lg cursor-pointer hover:opacity-90 transition-opacity"
                  @click="openImageModal(selectedQuestion.mediaUrl)">
                
                <!-- Download Link for other files -->
                <div v-else class="flex items-center space-x-2">
                  <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                  </svg>
                  <a :href="selectedQuestion.mediaUrl" 
                    target="_blank" 
                    class="text-blue-600 hover:text-blue-800 underline">
                    Tải xuống file media
                  </a>
                </div>
              </div>
            </div>

            <!-- Explanation -->
            <div v-if="selectedQuestion.explanation" class="mb-4">
              <h5 class="text-sm font-medium text-gray-700 mb-2">Giải thích:</h5>
              <div class="bg-white rounded-lg p-3 border">
                <p class="text-gray-800">{{ selectedQuestion.explanation }}</p>
              </div>
            </div>

            <!-- Metadata -->
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm text-gray-600">
              <div>
                <span class="font-medium">ID:</span>
                <span class="ml-2 font-mono text-xs">{{ selectedQuestion.id }}</span>
              </div>
              <div>
                <span class="font-medium">Placement ID:</span>
                <span class="ml-2 font-mono text-xs">{{ selectedQuestion.placementId }}</span>
              </div>
              <div>
                <span class="font-medium">Ngày tạo:</span>
                <span class="ml-2">{{ formatDate(selectedQuestion.createdAt) }}</span>
              </div>
              <div v-if="selectedQuestion.updatedAt">
                <span class="font-medium">Cập nhật lần cuối:</span>
                <span class="ml-2">{{ formatDate(selectedQuestion.updatedAt) }}</span>
              </div>
            </div>
          </div>
        </div>

        <!-- Action Buttons -->
        <div class="flex items-center justify-between mb-6">
          <div class="flex items-center space-x-3">
            <button @click="editQuestion" 
              class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors">
              <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
              </svg>
              Chỉnh sửa
            </button>
            <button @click="confirmDeleteQuestion(selectedQuestion)" 
              class="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors">
              <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
              </svg>
              Xóa
            </button>
          </div>
          <button @click="openCreateAnswerModal" 
            class="px-4 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 transition-colors">
            <svg class="w-4 h-4 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
            </svg>
            Thêm đáp án
          </button>
        </div>

        <!-- Answers Section -->
        <div class="bg-white border border-gray-200 rounded-lg">
          <div class="px-6 py-4 border-b border-gray-200">
            <h4 class="text-lg font-medium text-gray-900">Danh sách đáp án</h4>
          </div>
          
          <div v-if="selectedQuestion?.answers && selectedQuestion.answers.length > 0" class="divide-y divide-gray-200">
            <div v-for="(answer, index) in selectedQuestion.answers" :key="answer.id" 
              class="px-6 py-4 hover:bg-gray-50">
              <div class="flex items-start justify-between">
                <div class="flex-1">
                  <div class="flex items-center space-x-2 mb-2">
                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                      Đáp án {{ index + 1 }}
                    </span>
                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                      :class="getAnswerStatusClass(answer)">
                      {{ getAnswerStatusText(answer) }}
                    </span>
                  </div>
                  
                  <!-- Answer Content -->
                  <div class="text-sm text-gray-900 mb-2">
                    <p v-if="isValidAnswer(answer)" class="font-medium">{{ getAnswerText(answer) }}</p>
                    <p v-else class="text-gray-500 italic">{{ getAnswerText(answer) }}</p>
                  </div>
                  
                  <!-- Answer Metadata -->
                  <div class="flex items-center space-x-4 text-xs text-gray-500">
                    <div class="flex items-center">
                      <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                      </svg>
                      <span>Tạo: {{ formatDate(answer.createdAt) }}</span>
                    </div>
                    <div v-if="answer.updatedAt" class="flex items-center">
                      <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
                      </svg>
                      <span>Cập nhật: {{ formatDate(answer.updatedAt) }}</span>
                    </div>
                    <div class="flex items-center">
                      <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 7h.01M7 3h5c.512 0 1.024.195 1.414.586l7 7a2 2 0 010 2.828l-7 7a2 2 0 01-2.828 0l-7-7A1.994 1.994 0 013 12V7a4 4 0 014-4z" />
                      </svg>
                      <span>ID: {{ formatAnswerId(answer.id) }}</span>
                    </div>
                  </div>
                </div>
                
                <!-- Action Buttons -->
                <div class="flex items-center space-x-2 ml-4">
                  <button @click="editAnswer(answer)" 
                    class="text-blue-600 hover:text-blue-900 transition-colors p-1 rounded hover:bg-blue-50"
                    :title="'Chỉnh sửa đáp án ' + (index + 1)">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                  </button>
                  <button @click="confirmDeleteAnswer(answer)" 
                    class="text-red-600 hover:text-red-900 transition-colors p-1 rounded hover:bg-red-50"
                    :title="'Xóa đáp án ' + (index + 1)">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                    </svg>
                  </button>
                </div>
              </div>
            </div>
          </div>
          
          <div v-else class="px-6 py-12 text-center">
            <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
            </svg>
            <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có đáp án</h3>
            <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm đáp án đầu tiên cho câu hỏi này.</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Create Answer Modal -->
    <div v-if="showCreateAnswerModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeCreateAnswerModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Thêm đáp án mới</h3>
          <button @click="closeCreateAnswerModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <!-- Tab Navigation -->
        <div class="border-b border-gray-200 mb-6">
          <nav class="-mb-px flex space-x-8">
            <button @click="createAnswerTab = 'single'" 
              :class="[
                'py-2 px-1 border-b-2 font-medium text-sm',
                createAnswerTab === 'single' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              Thêm đáp án lẻ
            </button>
            <button @click="createAnswerTab = 'batch'" 
              :class="[
                'py-2 px-1 border-b-2 font-medium text-sm',
                createAnswerTab === 'batch' 
                  ? 'border-teal-500 text-teal-600' 
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              ]">
              Thêm theo lô (Import Excel)
            </button>
          </nav>
        </div>

        <!-- Single Answer Form -->
        <div v-if="createAnswerTab === 'single'">
          <form @submit.prevent="handleCreateSingleAnswer" class="space-y-4">
            <!-- Answer -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Đáp án</label>
              <input v-model.trim="singleAnswerForm.answer" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập đáp án...">
              <p v-if="singleAnswerErrors.answer" class="mt-1 text-sm text-red-600">{{ singleAnswerErrors.answer }}</p>
            </div>

            <!-- Correct -->
            <div>
              <label class="flex items-center">
                <input v-model="singleAnswerForm.correct" type="checkbox" class="rounded border-gray-300 text-teal-600 shadow-sm focus:border-teal-300 focus:ring focus:ring-teal-200 focus:ring-opacity-50">
                <span class="ml-2 text-sm text-gray-700">Đây là đáp án đúng</span>
              </label>
            </div>

            <div class="flex items-center justify-end gap-3 pt-2">
              <button type="button" @click="closeCreateAnswerModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
              <button type="submit" :disabled="isCreatingAnswer" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
                <span v-if="isCreatingAnswer" class="flex items-center">
                  <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Đang tạo...
                </span>
                <span v-else>Tạo đáp án</span>
              </button>
            </div>
          </form>
        </div>

        <!-- Batch Import Form -->
        <div v-if="createAnswerTab === 'batch'">
          <div class="space-y-4">
            <!-- File Upload -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Chọn file Excel</label>
              <div class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md hover:border-gray-400 transition-colors">
                <div class="space-y-1 text-center">
                  <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                    <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
                  </svg>
                  <div class="flex text-sm text-gray-600">
                    <label for="answer-file-upload" class="relative cursor-pointer bg-white rounded-md font-medium text-teal-600 hover:text-teal-500 focus-within:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-teal-500">
                      <span>Tải lên file</span>
                      <input id="answer-file-upload" name="answer-file-upload" type="file" class="sr-only" accept=".xlsx,.xls" @change="handleAnswerFileUpload" />
                    </label>
                    <p class="pl-1">hoặc kéo thả vào đây</p>
                  </div>
                  <p class="text-xs text-gray-500">XLSX, XLS tối đa 10MB</p>
                </div>
              </div>
              <p v-if="batchAnswerErrors.file" class="mt-1 text-sm text-red-600">{{ batchAnswerErrors.file }}</p>
            </div>

            <!-- File Info -->
            <div v-if="selectedAnswerFile" class="bg-blue-50 border border-blue-200 rounded-md p-3">
              <div class="flex items-center">
                <svg class="w-5 h-5 text-blue-400 mr-2" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M4 4a2 2 0 012-2h4.586A2 2 0 0112 2.586L15.414 6A2 2 0 0116 7.414V16a2 2 0 01-2 2H6a2 2 0 01-2-2V4zm2 6a1 1 0 011-1h6a1 1 0 110 2H7a1 1 0 01-1-1zm1 3a1 1 0 100 2h6a1 1 0 100-2H7z" clip-rule="evenodd" />
                </svg>
                <div>
                  <p class="text-sm font-medium text-blue-800">{{ selectedAnswerFile.name }}</p>
                  <p class="text-xs text-blue-600">{{ formatFileSize(selectedAnswerFile.size) }}</p>
                </div>
                <button @click="removeAnswerFile" class="ml-auto text-blue-400 hover:text-blue-600">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>
            </div>

            <div class="flex items-center justify-end gap-3 pt-2">
              <button type="button" @click="closeCreateAnswerModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
              <button @click="handleBatchImportAnswers" :disabled="!selectedAnswerFile || isImportingAnswers" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
                <span v-if="isImportingAnswers" class="flex items-center">
                  <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  Đang import...
                </span>
                <span v-else>Import đáp án</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Edit Answer Modal -->
    <div v-if="showEditAnswerModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeEditAnswerModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Chỉnh sửa đáp án</h3>
          <button @click="closeEditAnswerModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <form @submit.prevent="handleEditAnswerSubmit" class="space-y-4">
          <!-- Answer -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Đáp án</label>
            <input v-model.trim="editAnswerForm.answer" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập đáp án...">
            <p v-if="editAnswerErrors.answer" class="mt-1 text-sm text-red-600">{{ editAnswerErrors.answer }}</p>
          </div>

          <!-- Correct -->
          <div>
            <label class="flex items-center">
              <input v-model="editAnswerForm.correct" type="checkbox" class="rounded border-gray-300 text-teal-600 shadow-sm focus:border-teal-300 focus:ring focus:ring-teal-200 focus:ring-opacity-50">
              <span class="ml-2 text-sm text-gray-700">Đây là đáp án đúng</span>
            </label>
          </div>

          <div class="flex items-center justify-end gap-3 pt-2">
            <button type="button" @click="closeEditAnswerModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
            <button type="submit" :disabled="isUpdatingAnswer" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
              <span v-if="isUpdatingAnswer" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang cập nhật...
              </span>
              <span v-else>Cập nhật</span>
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Edit Question Modal -->
    <div v-if="showEditQuestionModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeEditQuestionModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Chỉnh sửa câu hỏi</h3>
          <button @click="closeEditQuestionModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <form @submit.prevent="handleEditQuestionSubmit" class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Skill -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Kỹ năng</label>
              <div class="relative">
                <select v-model="editQuestionForm.skill" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                  <option disabled value="">Chọn kỹ năng</option>
                  <option v-for="skill in skillOptions" :key="skill.value" :value="skill.value">{{ skill.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editQuestionErrors.skill" class="mt-1 text-sm text-red-600">{{ editQuestionErrors.skill }}</p>
            </div>

            <!-- Question Type -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Loại câu hỏi</label>
              <div class="relative">
                <select v-model="editQuestionForm.type" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                  <option disabled value="">Chọn loại câu hỏi</option>
                  <option v-for="type in questionTypeOptions" :key="type.value" :value="type.value">{{ type.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editQuestionErrors.type" class="mt-1 text-sm text-red-600">{{ editQuestionErrors.type }}</p>
            </div>

            <!-- Difficulty -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Độ khó</label>
              <div class="relative">
                <select v-model="editQuestionForm.difficulty" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                  <option disabled value="">Chọn độ khó</option>
                  <option v-for="difficulty in difficultyOptions" :key="difficulty.value" :value="difficulty.value">{{ difficulty.label }}</option>
                </select>
                <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                  <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
              <p v-if="editQuestionErrors.difficulty" class="mt-1 text-sm text-red-600">{{ editQuestionErrors.difficulty }}</p>
            </div>
          </div>

          <!-- Stem -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung câu hỏi</label>
            <textarea v-model.trim="editQuestionForm.stem" rows="4" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập nội dung câu hỏi..."></textarea>
            <p v-if="editQuestionErrors.stem" class="mt-1 text-sm text-red-600">{{ editQuestionErrors.stem }}</p>
          </div>

          <!-- Explanation -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Giải thích</label>
            <textarea v-model.trim="editQuestionForm.explanation" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập giải thích cho câu hỏi..."></textarea>
            <p v-if="editQuestionErrors.explanation" class="mt-1 text-sm text-red-600">{{ editQuestionErrors.explanation }}</p>
          </div>

          <!-- Media File (optional) -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Media (tùy chọn)</label>
            <input type="file" @change="onEditMediaFileChange" :accept="mediaAccept"
              class="w-full text-sm text-gray-700 file:mr-3 file:py-2 file:px-3 file:rounded file:border-0 file:text-sm file:font-medium file:bg-teal-50 file:text-teal-700 hover:file:bg-teal-100" />
            <div class="mt-1 flex items-center gap-2">
              <p v-if="editSelectedMediaName && editDetectedMediaType" class="text-xs text-gray-500">Đã chọn: {{ editSelectedMediaName }}
                <span class="ml-2 inline-flex items-center px-2 py-0.5 rounded-full text-[10px] font-medium"
                  :class="editDetectedMediaType==='IMAGE' ? 'bg-blue-100 text-blue-700' : (editDetectedMediaType==='VIDEO' ? 'bg-purple-100 text-purple-700' : 'bg-amber-100 text-amber-700')">
                  {{ editDetectedMediaType }}
                </span>
              </p>
              <button v-if="editSelectedMediaFile" type="button" @click="removeEditFile" class="text-xs text-red-600 hover:text-red-700">Xóa file</button>
            </div>
          </div>

          <div class="flex items-center justify-end gap-3 pt-2">
            <button type="button" @click="closeEditQuestionModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
            <button type="submit" :disabled="isUpdatingQuestion" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed">
              <span v-if="isUpdatingQuestion" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang cập nhật...
              </span>
              <span v-else>Cập nhật</span>
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete Answer Confirmation Modal -->
    <div v-if="showDeleteAnswerModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeDeleteAnswerModal"></div>
      <div class="relative bg-white w-full max-w-md rounded-lg shadow-lg p-6">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0 w-10 h-10 mx-auto bg-red-100 rounded-full flex items-center justify-center">
            <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
        </div>
        
        <div class="text-center">
          <h3 class="text-lg font-medium text-gray-900 mb-2">Xác nhận xóa đáp án</h3>
          <p class="text-sm text-gray-500 mb-6">
            Bạn có chắc chắn muốn xóa đáp án 
            <span class="font-medium text-gray-900">"{{ getAnswerText(answerToDelete) }}"</span>?
            <br>
            <span class="text-red-600">Hành động này không thể hoàn tác.</span>
          </p>
          
          <div class="flex items-center justify-center space-x-3">
            <button @click="closeDeleteAnswerModal" 
              class="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 transition-colors">
              Huỷ
            </button>
            <button @click="handleDeleteAnswer" :disabled="isDeletingAnswer"
              class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors">
              <span v-if="isDeletingAnswer" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang xóa...
              </span>
              <span v-else>Xóa</span>
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Delete Question Confirmation Modal -->
    <div v-if="showDeleteQuestionModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeDeleteQuestionModal"></div>
      <div class="relative bg-white w-full max-w-md rounded-lg shadow-lg p-6">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0 w-10 h-10 mx-auto bg-red-100 rounded-full flex items-center justify-center">
            <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
        </div>
        
        <div class="text-center">
          <h3 class="text-lg font-medium text-gray-900 mb-2">Xác nhận xóa câu hỏi</h3>
          <p class="text-sm text-gray-500 mb-6">
            Bạn có chắc chắn muốn xóa câu hỏi 
            <span class="font-medium text-gray-900">"{{ questionToDelete?.stem }}"</span>?
            <br>
            <span class="text-red-600">Hành động này không thể hoàn tác.</span>
          </p>
          
          <div class="flex items-center justify-center space-x-3">
            <button @click="closeDeleteQuestionModal" 
              class="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 transition-colors">
              Huỷ
            </button>
            <button @click="handleDeleteQuestion" :disabled="isDeletingQuestion"
              class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors">
              <span v-if="isDeletingQuestion" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                  <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                  <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                </svg>
                Đang xóa...
              </span>
              <span v-else>Xóa</span>
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Image Modal -->
    <div v-if="showImageModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/80" @click="closeImageModal"></div>
      <div class="relative max-w-4xl max-h-[90vh] p-4">
        <button @click="closeImageModal" 
          class="absolute top-2 right-2 z-10 p-2 bg-black/50 text-white rounded-full hover:bg-black/70 transition-colors">
          <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
          </svg>
        </button>
        <img :src="selectedImageUrl" 
          :alt="selectedQuestion?.stem"
          class="max-w-full max-h-full object-contain rounded-lg shadow-2xl">
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import { getPlacementTestById, updatePlacementTest, createPlacementQuestion, importPlacementQuestions, deletePlacementTest, updatePlacementQuestion, deletePlacementQuestion, createPlacementAnswer, updatePlacementAnswer, deletePlacementAnswer, importPlacementAnswers } from '../../services/placementService'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'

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
const placementTestId = computed(() => route.params.id)

// Data state
const placementTest = ref(null)
const isLoading = ref(false)
const error = ref(null)

// Edit modal state
const showEditModal = ref(false)
const isUpdating = ref(false)
const editForm = ref({
  title: '',
  description: '',
  duration: 30,
  levelTag: 'NONE',
  language: '',
  placementType: ''
})
const editErrors = ref({})

// Create question modal state
const showCreateQuestionModal = ref(false)
const createQuestionTab = ref('single')
const isCreatingQuestion = ref(false)
const isImporting = ref(false)
const selectedFile = ref(null)

// Single question form
const singleQuestionForm = ref({
  skill: '',
  type: '',
  difficulty: '',
  stem: '',
  explanation: ''
})
const singleQuestionErrors = ref({})

// Batch import form
const batchQuestionErrors = ref({})

// Delete modal state
const showDeleteModal = ref(false)
const isDeleting = ref(false)

// Question detail modal state
const showQuestionDetailModal = ref(false)
const selectedQuestion = ref(null)

// Edit question modal state
const showEditQuestionModal = ref(false)
const isUpdatingQuestion = ref(false)
const editQuestionForm = ref({
  skill: '',
  type: '',
  difficulty: '',
  stem: '',
  explanation: ''
})
const editQuestionErrors = ref({})

// Delete question modal state
const showDeleteQuestionModal = ref(false)
const isDeletingQuestion = ref(false)
const questionToDelete = ref(null)

// Create answer modal state
const showCreateAnswerModal = ref(false)
const createAnswerTab = ref('single')
const isCreatingAnswer = ref(false)
const isImportingAnswers = ref(false)
const selectedAnswerFile = ref(null)

// Single answer form
const singleAnswerForm = ref({
  answer: '',
  correct: false
})
const singleAnswerErrors = ref({})

// Batch answer form
const batchAnswerErrors = ref({})

// Edit answer modal state
const showEditAnswerModal = ref(false)
const isUpdatingAnswer = ref(false)
const editAnswerForm = ref({
  answer: '',
  correct: false
})
const editAnswerErrors = ref({})
const answerToEdit = ref(null)

// Delete answer modal state
const showDeleteAnswerModal = ref(false)
const isDeletingAnswer = ref(false)
const answerToDelete = ref(null)

// Options
const languageOptions = [
  { value: 'ENGLISH', label: 'Tiếng Anh' },
  { value: 'JAPANESE', label: 'Tiếng Nhật' }
]

// Question creation options
const skillOptions = [
  { value: 'GRAMMAR', label: 'Ngữ pháp' },
  { value: 'VOCAB', label: 'Từ vựng' },
  { value: 'READING', label: 'Đọc hiểu' },
  { value: 'LISTENING', label: 'Nghe hiểu' }
]

const questionTypeOptions = [
  { value: 'SINGLE_CHOICE', label: 'Một đáp án đúng' },
  { value: 'MULTI_CHOICE', label: 'Nhiều đáp án đúng' },
  { value: 'TRUE_FALSE', label: 'Đúng/Sai' },
  { value: 'FILL_IN_BLANK', label: 'Điền vào chỗ trống' },
  { value: 'SENTENCE_REORDER', label: 'Sắp xếp trật tự' },
  { value: 'OPEN_ENDED', label: 'Tự luận (viết)' },
  { value: 'LISTENING', label: 'Nghe hiểu' },
  { value: 'SPEAKING', label: 'Nói/ phát âm' }
]

const difficultyOptions = [
  { value: 'EASY', label: 'Dễ' },
  { value: 'MEDIUM', label: 'Trung bình' },
  { value: 'HARD', label: 'Khó' }
]

// Dynamic placement type options based on language
const editPlacementTypeOptions = computed(() => {
  const lang = editForm.value.language
  if (lang === 'ENGLISH') {
    return [
      { value: 'FIRST_TEST', label: 'Bài kiểm tra đầu tiên' },
      { value: 'IELTS', label: 'IELTS' },
      { value: 'TOEIC', label: 'TOEIC' }
    ]
  }
  if (lang === 'JAPANESE') {
    return [
      { value: 'FIRST_TEST', label: 'Bài kiểm tra đầu tiên' },
      { value: 'JLPT', label: 'JLPT' },
      { value: 'NAT_TEST', label: 'NAT-TEST' }
    ]
  }
  return []
})

// Dynamic level options based on language
const editLevelTagOptions = computed(() => {
  const lang = editForm.value.language
  if (lang === 'ENGLISH') {
    return [
      { value: 'BEGINNER', label: 'Người mới bắt đầu' },
      { value: 'A1', label: 'A1' },
      { value: 'A2', label: 'A2' },
      { value: 'B1', label: 'B1' },
      { value: 'B2', label: 'B2' },
      { value: 'C1', label: 'C1' },
      { value: 'C2', label: 'C2' }
    ]
  }
  if (lang === 'JAPANESE') {
    return [
      { value: 'N5', label: 'N5' },
      { value: 'N4', label: 'N4' },
      { value: 'N3', label: 'N3' },
      { value: 'N2', label: 'N2' },
      { value: 'N1', label: 'N1' }
    ]
  }
  return []
})

// Fetch placement test details
const fetchPlacementTest = async () => {
  if (!placementTestId.value) {
    error.value = 'ID bài kiểm tra không hợp lệ'
    return
  }

  isLoading.value = true
  error.value = null
  
  try {
    const response = await getPlacementTestById(placementTestId.value)
    placementTest.value = response.result || response
  } catch (err) {
    console.error('Error fetching placement test:', err)
    error.value = err.message || 'Không thể tải thông tin bài kiểm tra'
  } finally {
    isLoading.value = false
  }
}

// Navigation methods
const goBack = () => {
  router.push('/admin/placement-test')
}

const editPlacementTest = () => {
  if (!placementTest.value) return
  
  // Populate edit form with current data
  editForm.value = {
    title: placementTest.value.title || '',
    description: placementTest.value.description || '',
    duration: placementTest.value.duration || 30,
    levelTag: placementTest.value.levelTag || 'NONE',
    language: placementTest.value.language || '',
    placementType: placementTest.value.placementType || ''
  }
  
  editErrors.value = {}
  showEditModal.value = true
}

const closeEditModal = () => {
  showEditModal.value = false
  editErrors.value = {}
}

const normalizeEditDuration = () => {
  const n = Number(editForm.value.duration)
  if (Number.isNaN(n) || n < 1) {
    editForm.value.duration = 1
  } else {
    editForm.value.duration = Math.floor(n)
  }
}

const validateEditForm = () => {
  const e = {}
  if (!editForm.value.title?.trim()) e.title = 'Vui lòng nhập tiêu đề.'
  const d = Number(editForm.value.duration)
  if (!Number.isFinite(d) || d < 1) e.duration = 'Thời lượng phải là số nguyên >= 1.'
  if (!editForm.value.language) {
    e.language = 'Vui lòng chọn ngôn ngữ.'
  }
  if (!editForm.value.placementType) {
    e.placementType = 'Vui lòng chọn loại kiểm tra.'
  }
  // LevelTag defaults to 'NONE' if not selected; only validate when provided and not 'NONE'
  if (editForm.value.placementType === 'FIRST_TEST') {
    editForm.value.levelTag = 'NONE'
  } else if (editForm.value.levelTag && editForm.value.levelTag !== 'NONE' && !editLevelTagOptions.value.some(opt => opt.value === editForm.value.levelTag)) {
    e.levelTag = 'Cấp độ không hợp lệ với ngôn ngữ đã chọn.'
  }
  if (!editForm.value.placementType) {
    e.placementType = 'Vui lòng chọn loại kiểm tra.'
  } else if (!editPlacementTypeOptions.value.some(opt => opt.value === editForm.value.placementType)) {
    e.placementType = 'Loại kiểm tra không hợp lệ với ngôn ngữ đã chọn.'
  }
  editErrors.value = e
  return Object.keys(e).length === 0
}

const handleEditSubmit = async () => {
  normalizeEditDuration()
  if (!validateEditForm()) return
  
  isUpdating.value = true
  try {
    // Convert to FormData for @ModelAttribute
    const formData = new FormData()
    formData.append('title', editForm.value.title.trim())
    formData.append('description', editForm.value.description.trim())
    formData.append('duration', editForm.value.duration.toString())
    formData.append('levelTag', editForm.value.levelTag || 'NONE')
    formData.append('language', editForm.value.language)
    formData.append('placementType', editForm.value.placementType)
    
    await updatePlacementTest(placementTestId.value, formData)
    
    // Refresh data
    await fetchPlacementTest()
    
    showEditModal.value = false
  } catch (err) {
    console.error('Error updating placement test:', err)
    editErrors.value = { submit: 'Cập nhật bài kiểm tra thất bại. Vui lòng thử lại.' }
  } finally {
    isUpdating.value = false
  }
}

// Utility methods
const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('vi-VN', {
    year: 'numeric', 
    month: '2-digit', 
    day: '2-digit', 
    hour: '2-digit', 
    minute: '2-digit'
  })
}

// Question utility methods
const getQuestionTypeLabel = (type) => {
  const typeMap = {
    'SINGLE_CHOICE': 'Một đáp án đúng',
    'MULTI_CHOICE': 'Nhiều đáp án đúng',
    'TRUE_FALSE': 'Đúng/Sai',
    'FILL_IN_BLANK': 'Điền vào chỗ trống',
    'SENTENCE_REORDER': 'Sắp xếp trật tự',
    'OPEN_ENDED': 'Tự luận (viết)',
    'LISTENING': 'Nghe hiểu',
    'SPEAKING': 'Nói/ phát âm'
  }
  return typeMap[type] || type || 'Không xác định'
}

const getQuestionTypeClass = (type) => {
  const classMap = {
    'SINGLE_CHOICE': 'bg-blue-100 text-blue-800',
    'MULTI_CHOICE': 'bg-indigo-100 text-indigo-800',
    'TRUE_FALSE': 'bg-green-100 text-green-800',
    'FILL_IN_BLANK': 'bg-yellow-100 text-yellow-800',
    'SENTENCE_REORDER': 'bg-purple-100 text-purple-800',
    'OPEN_ENDED': 'bg-pink-100 text-pink-800',
    'LISTENING': 'bg-orange-100 text-orange-800',
    'SPEAKING': 'bg-red-100 text-red-800'
  }
  return classMap[type] || 'bg-gray-100 text-gray-800'
}

const getSkillLabel = (skill) => {
  const skillMap = {
    'GRAMMAR': 'Ngữ pháp',
    'VOCAB': 'Từ vựng',
    'READING': 'Đọc hiểu',
    'LISTENING': 'Nghe hiểu'
  }
  return skillMap[skill] || skill || 'Không xác định'
}

const getDifficultyLabel = (difficulty) => {
  const difficultyMap = {
    'EASY': 'Dễ',
    'MEDIUM': 'Trung bình',
    'HARD': 'Khó'
  }
  return difficultyMap[difficulty] || difficulty || 'Không xác định'
}

const getDifficultyClass = (difficulty) => {
  const classMap = {
    'EASY': 'bg-green-100 text-green-800',
    'MEDIUM': 'bg-yellow-100 text-yellow-800',
    'HARD': 'bg-red-100 text-red-800'
  }
  return classMap[difficulty] || 'bg-gray-100 text-gray-800'
}

// Media file type detection helpers
const isAudioFile = (url) => {
  if (!url) return false
  const audioExtensions = ['.mp3', '.wav', '.ogg', '.m4a', '.aac']
  return audioExtensions.some(ext => url.toLowerCase().includes(ext))
}

const isVideoFile = (url) => {
  if (!url) return false
  const videoExtensions = ['.mp4', '.webm', '.ogg', '.avi', '.mov']
  return videoExtensions.some(ext => url.toLowerCase().includes(ext))
}

const isImageFile = (url) => {
  if (!url) return false
  const imageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp']
  return imageExtensions.some(ext => url.toLowerCase().includes(ext))
}

// Image modal state
const showImageModal = ref(false)
const selectedImageUrl = ref('')

const openImageModal = (imageUrl) => {
  selectedImageUrl.value = imageUrl
  showImageModal.value = true
}

const closeImageModal = () => {
  showImageModal.value = false
  selectedImageUrl.value = ''
}

// Utility method to safely get answer text
const getAnswerText = (answer) => {
  if (!answer) return 'Không có dữ liệu'
  if (answer.answer && answer.answer.trim()) return answer.answer.trim()
  return 'Chưa có nội dung đáp án'
}

// Utility method to check if answer is valid
const isValidAnswer = (answer) => {
  return answer && answer.answer && answer.answer.trim()
}

// Utility method to get answer status text
const getAnswerStatusText = (answer) => {
  if (!answer) return 'Không xác định'
  return answer.correct ? 'Đáp án đúng' : 'Đáp án sai'
}

// Utility method to get answer status class
const getAnswerStatusClass = (answer) => {
  if (!answer) return 'bg-gray-100 text-gray-600'
  return answer.correct 
    ? 'bg-green-100 text-green-800' 
    : 'bg-gray-100 text-gray-600'
}

// Utility method to format answer ID for display
const formatAnswerId = (id) => {
  if (!id) return 'N/A'
  return id.substring(0, 8) + '...'
}

// Question action handlers
const viewQuestionDetail = (question) => {
  selectedQuestion.value = question
  showQuestionDetailModal.value = true
}

const closeQuestionDetailModal = () => {
  showQuestionDetailModal.value = false
  selectedQuestion.value = null
}

// Refresh question detail data
const refreshQuestionDetail = async () => {
  if (!selectedQuestion.value?.id) return
  
  try {
    // Fetch updated placement test data
    const response = await getPlacementTestById(placementTestId.value)
    const updatedPlacementTest = response.result || response
    
    // Find the updated question
    const updatedQuestion = updatedPlacementTest.questions?.find(q => q.id === selectedQuestion.value.id)
    if (updatedQuestion) {
      selectedQuestion.value = updatedQuestion
    }
  } catch (err) {
    console.error('Error refreshing question detail:', err)
  }
}

const editQuestion = () => {
  if (!selectedQuestion.value) return
  
  // Populate edit form with current question data
  editQuestionForm.value = {
    skill: selectedQuestion.value.skill || '',
    type: selectedQuestion.value.type || '',
    difficulty: selectedQuestion.value.difficulty || '',
    stem: selectedQuestion.value.stem || '',
    explanation: selectedQuestion.value.explanation || ''
  }
  
  editQuestionErrors.value = {}
  showEditQuestionModal.value = true
}

const closeEditQuestionModal = () => {
  showEditQuestionModal.value = false
  editQuestionErrors.value = {}
}

const validateEditQuestionForm = () => {
  const e = {}
  if (!editQuestionForm.value.skill) e.skill = 'Vui lòng chọn kỹ năng.'
  if (!editQuestionForm.value.type) e.type = 'Vui lòng chọn loại câu hỏi.'
  if (!editQuestionForm.value.difficulty) e.difficulty = 'Vui lòng chọn độ khó.'
  if (!editQuestionForm.value.stem?.trim()) e.stem = 'Vui lòng nhập nội dung câu hỏi.'
  
  editQuestionErrors.value = e
  return Object.keys(e).length === 0
}

const handleEditQuestionSubmit = async () => {
  if (!validateEditQuestionForm()) return
  
  isUpdatingQuestion.value = true
  try {
    // Prepare JSON payload for @RequestBody
    const payload = {
      skill: editQuestionForm.value.skill,
      type: editQuestionForm.value.type,
      difficulty: editQuestionForm.value.difficulty,
      stem: editQuestionForm.value.stem.trim(),
      explanation: editQuestionForm.value.explanation?.trim() || null
    }
    
    // Use FormData for multipart request with JSON(@RequestPart) and file(@RequestPart)
    const formData = new FormData()
    formData.append('placementQuestionUpdateRequest', new Blob([JSON.stringify(payload)], { type: 'application/json' }))
    // Append file (required by BE signature). If no file selected, send an empty file.
    if (editSelectedMediaFile.value) {
      formData.append('file', editSelectedMediaFile.value)
    } else {
      const emptyFile = new File([''], 'empty.txt', { type: 'text/plain' })
      formData.append('file', emptyFile)
    }
    
    await updatePlacementQuestion(selectedQuestion.value.id, formData)
    
    // Refresh data
    await fetchPlacementTest()
    
    // Update selected question data
    if (selectedQuestion.value) {
      Object.assign(selectedQuestion.value, {
        skill: editQuestionForm.value.skill,
        type: editQuestionForm.value.type,
        difficulty: editQuestionForm.value.difficulty,
        stem: editQuestionForm.value.stem.trim(),
        explanation: editQuestionForm.value.explanation.trim()
      })
    }
    
    showEditQuestionModal.value = false
  } catch (err) {
    console.error('Error updating question:', err)
    editQuestionErrors.value = { submit: 'Cập nhật câu hỏi thất bại. Vui lòng thử lại.' }
  } finally {
    isUpdatingQuestion.value = false
  }
}

const confirmDeleteQuestion = (question) => {
  questionToDelete.value = question
  showDeleteQuestionModal.value = true
}

const closeDeleteQuestionModal = () => {
  showDeleteQuestionModal.value = false
  questionToDelete.value = null
}

const handleDeleteQuestion = async () => {
  if (!questionToDelete.value) return
  
  isDeletingQuestion.value = true
  try {
    await deletePlacementQuestion(questionToDelete.value.id)
    
    // Refresh data
    await fetchPlacementTest()
    
    // Close modals
    showDeleteQuestionModal.value = false
    showQuestionDetailModal.value = false
    
    questionToDelete.value = null
    selectedQuestion.value = null
  } catch (err) {
    console.error('Error deleting question:', err)
    alert('Xóa câu hỏi thất bại. Vui lòng thử lại.')
  } finally {
    isDeletingQuestion.value = false
  }
}

// Create question modal methods
const openCreateQuestionModal = () => {
  showCreateQuestionModal.value = true
  createQuestionTab.value = 'single'
  resetSingleQuestionForm()
}

const closeCreateQuestionModal = () => {
  showCreateQuestionModal.value = false
  resetSingleQuestionForm()
  removeFile()
}

const resetSingleQuestionForm = () => {
  singleQuestionForm.value = {
    skill: '',
    type: '',
    difficulty: '',
    stem: '',
    explanation: ''
  }
  singleQuestionErrors.value = {}
  batchQuestionErrors.value = {}
  selectedMediaFile.value = null
  selectedMediaName.value = ''
  detectedMediaType.value = ''
}

// Single question methods
const validateSingleQuestionForm = () => {
  const e = {}
  if (!singleQuestionForm.value.skill) e.skill = 'Vui lòng chọn kỹ năng.'
  if (!singleQuestionForm.value.type) e.type = 'Vui lòng chọn loại câu hỏi.'
  if (!singleQuestionForm.value.difficulty) e.difficulty = 'Vui lòng chọn độ khó.'
  if (!singleQuestionForm.value.stem?.trim()) e.stem = 'Vui lòng nhập nội dung câu hỏi.'
  // Explanation is optional according to DTO
  // If file selected, ensure we can detect type
  if (selectedMediaFile.value && !detectedMediaType.value) e.media = 'File media không được hỗ trợ.'
  
  singleQuestionErrors.value = e
  return Object.keys(e).length === 0
}

const handleCreateSingleQuestion = async () => {
  if (!validateSingleQuestionForm()) return
  
  isCreatingQuestion.value = true
  try {
    // Prepare JSON payload for @RequestPart
    const payload = {
      placementId: placementTestId.value,
      skill: singleQuestionForm.value.skill,
      type: singleQuestionForm.value.type,
      difficulty: singleQuestionForm.value.difficulty,
      stem: singleQuestionForm.value.stem.trim(),
      explanation: singleQuestionForm.value.explanation?.trim() || null,
      mediaType: selectedMediaFile.value && detectedMediaType.value ? String(detectedMediaType.value) : null
    }
    
    // Use FormData for multipart request with @RequestPart
    const formData = new FormData()
    
    // Append JSON data as Blob for @RequestPart
    const jsonBlob = new Blob([JSON.stringify(payload)], { type: 'application/json' })
    formData.append('data', jsonBlob)
    
    // Append file part. BE requires @RequestPart("file") so send empty file if none selected
    if (selectedMediaFile.value) {
      formData.append('file', selectedMediaFile.value)
    } else {
      const emptyFile = new File([''], 'empty.txt', { type: 'text/plain' })
      formData.append('file', emptyFile)
    }
    
    await createPlacementQuestion(formData)
    
    // Refresh data
    await fetchPlacementTest()
    
    closeCreateQuestionModal()
  } catch (err) {
    console.error('Error creating question:', err)
    singleQuestionErrors.value = { submit: 'Tạo câu hỏi thất bại. Vui lòng thử lại.' }
  } finally {
    isCreatingQuestion.value = false
  }
}

// Media upload helpers
const selectedMediaFile = ref(null)
const selectedMediaName = ref('')
const detectedMediaType = ref('') // IMAGE | VIDEO | AUDIO
const mediaAccept = computed(() => 'image/*,video/*,audio/*')

const onMediaFileChange = (e) => {
  const file = e.target.files && e.target.files[0]
  if (file) {
    selectedMediaFile.value = file
    selectedMediaName.value = file.name
    // Detect media type from MIME
    const mime = file.type || ''
    if (mime.startsWith('image/')) detectedMediaType.value = 'IMAGE'
    else if (mime.startsWith('video/')) detectedMediaType.value = 'VIDEO'
    else if (mime.startsWith('audio/')) detectedMediaType.value = 'AUDIO'
    else detectedMediaType.value = ''
  } else {
    selectedMediaFile.value = null
    selectedMediaName.value = ''
    detectedMediaType.value = ''
  }
}

// Edit media upload helpers
const editSelectedMediaFile = ref(null)
const editSelectedMediaName = ref('')
const editDetectedMediaType = ref('') // IMAGE | VIDEO | AUDIO

const onEditMediaFileChange = (e) => {
  const file = e.target.files && e.target.files[0]
  if (file) {
    editSelectedMediaFile.value = file
    editSelectedMediaName.value = file.name
    const mime = file.type || ''
    if (mime.startsWith('image/')) editDetectedMediaType.value = 'IMAGE'
    else if (mime.startsWith('video/')) editDetectedMediaType.value = 'VIDEO'
    else if (mime.startsWith('audio/')) editDetectedMediaType.value = 'AUDIO'
    else editDetectedMediaType.value = ''
  } else {
    editSelectedMediaFile.value = null
    editSelectedMediaName.value = ''
    editDetectedMediaType.value = ''
  }
}

const removeEditFile = () => {
  editSelectedMediaFile.value = null
  editSelectedMediaName.value = ''
  editDetectedMediaType.value = ''
}

// Batch import methods
const handleFileUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    // Validate file type
    const allowedTypes = [
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', // .xlsx
      'application/vnd.ms-excel' // .xls
    ]
    
    if (!allowedTypes.includes(file.type)) {
      batchQuestionErrors.value = { file: 'Vui lòng chọn file Excel (.xlsx hoặc .xls)' }
      return
    }
    
    // Validate file size (10MB)
    const maxSize = 10 * 1024 * 1024
    if (file.size > maxSize) {
      batchQuestionErrors.value = { file: 'File quá lớn. Vui lòng chọn file nhỏ hơn 10MB.' }
      return
    }
    
    selectedFile.value = file
    batchQuestionErrors.value = {}
  }
}

const removeFile = () => {
  selectedFile.value = null
  batchQuestionErrors.value = {}
}

const formatFileSize = (bytes) => {
  if (bytes === 0) return '0 Bytes'
  const k = 1024
  const sizes = ['Bytes', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i]
}

const downloadTemplate = () => {
  // TODO: Implement template download
  console.log('Downloading template...')
}

const handleBatchImport = async () => {
  if (!selectedFile.value) {
    batchQuestionErrors.value = { file: 'Vui lòng chọn file Excel.' }
    return
  }
  
  isImporting.value = true
  try {
    const formData = new FormData()
    formData.append('file', selectedFile.value)
    formData.append('placementId', placementTestId.value)
    
    await importPlacementQuestions(formData)
    
    // Refresh data
    await fetchPlacementTest()
    
    closeCreateQuestionModal()
  } catch (err) {
    console.error('Error importing questions:', err)
    batchQuestionErrors.value = { submit: 'Import câu hỏi thất bại. Vui lòng thử lại.' }
  } finally {
    isImporting.value = false
  }
}

// Delete methods
const confirmDelete = () => {
  showDeleteModal.value = true
}

const closeDeleteModal = () => {
  showDeleteModal.value = false
}

const handleDelete = async () => {
  isDeleting.value = true
  try {
    await deletePlacementTest(placementTestId.value)
    
    // Redirect to placement test list
    router.push('/admin/placement-test')
  } catch (err) {
    console.error('Error deleting placement test:', err)
    // You could add a toast notification here
    alert('Xóa bài kiểm tra thất bại. Vui lòng thử lại.')
  } finally {
    isDeleting.value = false
  }
}

// Answer management methods
const openCreateAnswerModal = () => {
  showCreateAnswerModal.value = true
  createAnswerTab.value = 'single'
  resetSingleAnswerForm()
}

const closeCreateAnswerModal = () => {
  showCreateAnswerModal.value = false
  resetSingleAnswerForm()
  removeAnswerFile()
}

const resetSingleAnswerForm = () => {
  singleAnswerForm.value = {
    answer: '',
    correct: false
  }
  singleAnswerErrors.value = {}
  batchAnswerErrors.value = {}
}

const validateSingleAnswerForm = () => {
  const e = {}
  if (!singleAnswerForm.value.answer?.trim()) e.answer = 'Vui lòng nhập đáp án.'
  
  singleAnswerErrors.value = e
  return Object.keys(e).length === 0
}

const handleCreateSingleAnswer = async () => {
  if (!validateSingleAnswerForm()) return
  
  isCreatingAnswer.value = true
  try {
    // Prepare JSON payload for @RequestBody
    const payload = {
      questionId: selectedQuestion.value?.id,
      answer: singleAnswerForm.value.answer.trim(),
      correct: singleAnswerForm.value.correct
    }
    
    await createPlacementAnswer(payload)
    
    // Refresh main placement test data
    await fetchPlacementTest()
    
    // Refresh question detail to show new answer
    await refreshQuestionDetail()
    
    // Close create answer modal and reset form
    closeCreateAnswerModal()
  } catch (err) {
    console.error('Error creating answer:', err)
    singleAnswerErrors.value = { submit: 'Tạo đáp án thất bại. Vui lòng thử lại.' }
  } finally {
    isCreatingAnswer.value = false
  }
}

const handleAnswerFileUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    // Validate file type
    const allowedTypes = [
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', // .xlsx
      'application/vnd.ms-excel' // .xls
    ]
    
    if (!allowedTypes.includes(file.type)) {
      batchAnswerErrors.value = { file: 'Vui lòng chọn file Excel (.xlsx hoặc .xls)' }
      return
    }
    
    // Validate file size (10MB)
    const maxSize = 10 * 1024 * 1024
    if (file.size > maxSize) {
      batchAnswerErrors.value = { file: 'File quá lớn. Vui lòng chọn file nhỏ hơn 10MB.' }
      return
    }
    
    selectedAnswerFile.value = file
    batchAnswerErrors.value = {}
  }
}

const removeAnswerFile = () => {
  selectedAnswerFile.value = null
  batchAnswerErrors.value = {}
}

const handleBatchImportAnswers = async () => {
  if (!selectedAnswerFile.value) {
    batchAnswerErrors.value = { file: 'Vui lòng chọn file Excel.' }
    return
  }
  
  isImportingAnswers.value = true
  try {
    const formData = new FormData()
    formData.append('file', selectedAnswerFile.value)
    formData.append('questionId', selectedQuestion.value?.id)
    
    await importPlacementAnswers(formData)
    
    // Refresh main placement test data
    await fetchPlacementTest()
    
    // Refresh question detail to show new answers
    await refreshQuestionDetail()
    
    // Close create answer modal and reset form
    closeCreateAnswerModal()
  } catch (err) {
    console.error('Error importing answers:', err)
    batchAnswerErrors.value = { submit: 'Import đáp án thất bại. Vui lòng thử lại.' }
  } finally {
    isImportingAnswers.value = false
  }
}

const editAnswer = (answer) => {
  answerToEdit.value = answer
  
  // Populate edit form with current answer data
  editAnswerForm.value = {
    answer: answer.answer || '',
    correct: answer.correct || false
  }
  
  editAnswerErrors.value = {}
  showEditAnswerModal.value = true
}

const closeEditAnswerModal = () => {
  showEditAnswerModal.value = false
  editAnswerErrors.value = {}
  answerToEdit.value = null
}

const validateEditAnswerForm = () => {
  const e = {}
  if (!editAnswerForm.value.answer?.trim()) e.answer = 'Vui lòng nhập đáp án.'
  
  editAnswerErrors.value = e
  return Object.keys(e).length === 0
}

const handleEditAnswerSubmit = async () => {
  if (!validateEditAnswerForm()) return
  
  isUpdatingAnswer.value = true
  try {
    // Prepare JSON payload for @RequestBody
    const payload = {
      answer: editAnswerForm.value.answer.trim(),
      correct: editAnswerForm.value.correct
    }
    
    await updatePlacementAnswer(answerToEdit.value.id, payload)
    
    // Refresh main placement test data
    await fetchPlacementTest()
    
    // Refresh question detail to show updated answer
    await refreshQuestionDetail()
    
    closeEditAnswerModal()
  } catch (err) {
    console.error('Error updating answer:', err)
    editAnswerErrors.value = { submit: 'Cập nhật đáp án thất bại. Vui lòng thử lại.' }
  } finally {
    isUpdatingAnswer.value = false
  }
}

const confirmDeleteAnswer = (answer) => {
  answerToDelete.value = answer
  showDeleteAnswerModal.value = true
}

const closeDeleteAnswerModal = () => {
  showDeleteAnswerModal.value = false
  answerToDelete.value = null
}

const handleDeleteAnswer = async () => {
  if (!answerToDelete.value) return
  
  isDeletingAnswer.value = true
  try {
    await deletePlacementAnswer(answerToDelete.value.id)
    
    // Refresh main placement test data
    await fetchPlacementTest()
    
    // Refresh question detail to show updated answers
    await refreshQuestionDetail()
    
    closeDeleteAnswerModal()
  } catch (err) {
    console.error('Error deleting answer:', err)
    alert('Xóa đáp án thất bại. Vui lòng thử lại.')
  } finally {
    isDeletingAnswer.value = false
  }
}

// Watchers for edit form
watch(() => editForm.value.language, () => {
  editForm.value.levelTag = 'NONE'
  editForm.value.placementType = ''
})

watch(() => editForm.value.placementType, () => {
  if (editForm.value.placementType === 'FIRST_TEST') {
    editForm.value.levelTag = 'NONE'
  } else if (editForm.value.levelTag && editForm.value.levelTag !== 'NONE' && !editLevelTagOptions.value.some(opt => opt.value === editForm.value.levelTag)) {
    editForm.value.levelTag = ''
  }
})

// Lifecycle
onMounted(() => {
  fetchPlacementTest()
})
</script>
