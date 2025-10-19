<template>
  <div class="h-screen bg-gray-50 flex flex-col">
    <!-- Admin Header -->
    <AdminHeader />
    
    <div class="flex flex-1 overflow-hidden">
      <!-- Admin Sidebar -->
      <AdminSidebar 
        :activeTab="adminStore.activeTab" 
        :tabs="adminStore.tabs" 
        @tabNavigate="handleTabNavigate" 
      />
      
      <!-- Mobile Sidebar -->
      <AdminMobileSidebar 
        :activeTab="adminStore.activeTab" 
        :tabs="adminStore.tabs" 
        @tabNavigate="handleTabNavigate" 
      />

      <!-- Main Content -->
      <div class="flex-1 overflow-y-auto">
        <div class="p-6">
          <!-- Breadcrumb -->
          <nav class="flex mb-6" aria-label="Breadcrumb">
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
                  <router-link to="/admin/ai-writing" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">AI Writing</router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">Chi tiết bài Writing</span>
                </div>
              </li>
            </ol>
          </nav>

          <!-- Content -->
          <div class="space-y-6">
            <!-- Header Card -->
            <div class="bg-white rounded-lg shadow-sm p-6">
              <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div class="flex items-center space-x-4">
                  <div class="p-3 bg-teal-100 rounded-lg">
                    <svg class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                  </div>
                  <div>
                    <h1 class="text-2xl font-bold text-gray-900">Chi tiết bài Writing</h1>
                    <p class="text-gray-600 mt-1">ID: {{ writingTaskId }}</p>
                  </div>
                </div>
                <div class="flex items-center gap-3">
                  <button @click="openEditModal" class="bg-blue-600 text-white px-4 py-2 rounded-lg hover:bg-blue-700 transition-colors flex items-center">
                    <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                    Chỉnh sửa
                  </button>
                  <button @click="confirmDelete" class="bg-red-600 text-white px-4 py-2 rounded-lg hover:bg-red-700 transition-colors flex items-center">
                    <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                    </svg>
                    Xóa
                  </button>
                </div>
              </div>
            </div>

            <!-- Loading State -->
            <div v-if="loading" class="bg-white rounded-lg shadow-sm p-12">
              <div class="text-center">
                <div class="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-teal-600"></div>
                <p class="mt-4 text-gray-600 text-lg">Đang tải thông tin bài Writing...</p>
              </div>
            </div>

            <!-- Writing Task Details -->
            <div v-else-if="writingTask" class="space-y-6">
              <!-- Main Content Grid -->
              <div class="grid grid-cols-1 xl:grid-cols-3 gap-6">
                <!-- Left Column - Main Info -->
                <div class="xl:col-span-2 space-y-6">
                  <!-- Basic Information Card -->
                  <div class="bg-white rounded-lg shadow-sm p-6">
                    <div class="flex items-center mb-4">
                      <div class="p-2 bg-blue-100 rounded-lg mr-3">
                        <svg class="w-5 h-5 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                      </div>
                      <h3 class="text-lg font-semibold text-gray-900">Thông tin cơ bản</h3>
                    </div>
                    
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                      <div class="space-y-4">
                        <div>
                          <label class="block text-sm font-medium text-gray-700 mb-2">Tiêu đề</label>
                          <div class="p-3 bg-gray-50 rounded-lg border">
                            <p class="text-gray-900 font-medium">{{ writingTask.title || 'Chưa có tiêu đề' }}</p>
                          </div>
                        </div>
                        
                        <div>
                          <label class="block text-sm font-medium text-gray-700 mb-2">Chủ đề</label>
                          <div class="p-3 bg-gray-50 rounded-lg border">
                            <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-blue-100 text-blue-800">
                              {{ writingTask.theme || 'Chưa có chủ đề' }}
                            </span>
                          </div>
                        </div>
                      </div>
                      
                      <div class="space-y-4">
                        <div>
                          <label class="block text-sm font-medium text-gray-700 mb-2">Ngày tạo</label>
                          <div class="p-3 bg-gray-50 rounded-lg border">
                            <p class="text-gray-900">{{ formatDate(writingTask.createdAt) }}</p>
                          </div>
                        </div>
                        
                        <div>
                          <label class="block text-sm font-medium text-gray-700 mb-2">Trạng thái</label>
                          <div class="p-3 bg-gray-50 rounded-lg border">
                            <span class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-green-100 text-green-800">
                              <svg class="w-4 h-4 mr-1" fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                              </svg>
                              Hoạt động
                            </span>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>

                  <!-- Description Card -->
                  <div class="bg-white rounded-lg shadow-sm p-6">
                    <div class="flex items-center mb-4">
                      <div class="p-2 bg-green-100 rounded-lg mr-3">
                        <svg class="w-5 h-5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                        </svg>
                      </div>
                      <h3 class="text-lg font-semibold text-gray-900">Mô tả chi tiết</h3>
                    </div>
                    
                    <div class="bg-gray-50 rounded-lg border p-4">
                      <div class="max-h-80 overflow-y-auto scrollbar-thin scrollbar-thumb-gray-300 scrollbar-track-gray-100">
                        <p class="text-gray-900 whitespace-pre-wrap break-words leading-relaxed">
                          {{ writingTask.description || 'Không có mô tả chi tiết cho bài Writing này.' }}
                        </p>
                      </div>
                    </div>
                  </div>
                </div>

                <!-- Right Column - Image -->
                <div class="space-y-6">
                  <!-- Image Card -->
                  <div class="bg-white rounded-lg shadow-sm p-6">
                    <div class="flex items-center mb-4">
                      <div class="p-2 bg-purple-100 rounded-lg mr-3">
                        <svg class="w-5 h-5 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                      <h3 class="text-lg font-semibold text-gray-900">Hình ảnh</h3>
                    </div>
                    
                    <div v-if="writingTask.imageUrl" class="aspect-square bg-gray-100 rounded-lg overflow-hidden border-2 border-gray-200">
                      <img :src="writingTask.imageUrl" :alt="writingTask.title" class="w-full h-full object-cover hover:scale-105 transition-transform duration-300" />
                    </div>
                    <div v-else class="aspect-square bg-gray-100 rounded-lg flex items-center justify-center border-2 border-dashed border-gray-300">
                      <div class="text-center">
                        <svg class="w-16 h-16 text-gray-400 mx-auto mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                        <p class="text-sm text-gray-500 font-medium">Không có hình ảnh</p>
                        <p class="text-xs text-gray-400 mt-1">Chưa có hình ảnh cho bài Writing này</p>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <!-- Not Found State -->
            <div v-else class="bg-white rounded-lg shadow-sm p-12">
              <div class="text-center">
                <div class="p-4 bg-red-100 rounded-full w-20 h-20 mx-auto mb-4 flex items-center justify-center">
                  <svg class="w-10 h-10 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                  </svg>
                </div>
                <h3 class="text-lg font-semibold text-gray-900 mb-2">Không tìm thấy bài Writing</h3>
                <p class="text-gray-600 mb-6">Bài Writing với ID này không tồn tại hoặc đã bị xóa.</p>
                <router-link to="/admin" class="inline-flex items-center px-4 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 transition-colors">
                  <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18" />
                  </svg>
                  Quay lại Admin
                </router-link>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Edit Modal -->
    <div v-if="showEditModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 w-full max-w-4xl mx-4 max-h-[90vh] overflow-y-auto scrollbar-thin scrollbar-thumb-gray-300 scrollbar-track-gray-100">
        <div class="flex items-center justify-between mb-6">
          <h4 class="text-xl font-semibold text-gray-900">Chỉnh sửa bài Writing</h4>
          <button @click="closeEditModal" class="text-gray-400 hover:text-gray-600 transition-colors">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <!-- Left Column - Form Fields -->
          <div class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Tiêu đề</label>
              <input v-model="editForm.title" type="text" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent" placeholder="Nhập tiêu đề bài Writing" />
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Chủ đề (theme)</label>
              <div class="relative">
                <select v-model="editForm.theme" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent appearance-none pr-10">
                  <option value="">Chọn chủ đề</option>
                  <option value="Bar Chart">Biểu đồ thanh</option>
                  <option value="Line Graph">Biểu đồ đường</option>
                  <option value="Maps">Bản đồ</option>
                  <option value="Multiple Graph">Biểu đồ đa dạng</option>
                  <option value="Pie Chart">Biểu đồ tròn</option>
                  <option value="Process Diagram">Biểu đồ quy trình</option>
                  <option value="Table">Bảng</option>
                  <option value="Other">Khác</option>
                </select>
                <div class="absolute right-3 top-1/2 transform -translate-y-1/2 pointer-events-none">
                  <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                  </svg>
                </div>
              </div>
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Mô tả</label>
              <textarea v-model="editForm.description" rows="6" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent" placeholder="Nhập mô tả chi tiết cho bài Writing"></textarea>
            </div>
          </div>
          
          <!-- Right Column - Image Section -->
          <div class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">Hình ảnh</label>
              
              <!-- Current Image Display -->
              <div v-if="currentImageUrl || pickedImage" class="mb-4">
                <div class="relative group">
                  <div class="aspect-square bg-gray-100 rounded-lg overflow-hidden border-2 border-gray-200">
                    <img 
                      :src="currentImageUrl || imagePreview" 
                      :alt="editForm.title" 
                      class="w-full h-full object-cover"
                    />
                  </div>
                  <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-30 transition-all duration-200 rounded-lg flex items-center justify-center">
                    <div class="opacity-0 group-hover:opacity-100 transition-opacity duration-200">
                      <button @click="triggerFileInput" class="bg-white text-gray-800 px-4 py-2 rounded-lg shadow-lg hover:bg-gray-100 transition-colors flex items-center">
                        <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                        Thay đổi ảnh
                      </button>
                    </div>
                  </div>
                </div>
                <p class="text-xs text-gray-500 mt-2 text-center">Click vào ảnh để thay đổi</p>
              </div>
              
              <!-- No Image State -->
              <div v-else class="mb-4">
                <div @click="triggerFileInput" class="aspect-square bg-gray-100 rounded-lg border-2 border-dashed border-gray-300 flex items-center justify-center cursor-pointer hover:border-teal-400 hover:bg-gray-50 transition-colors">
                  <div class="text-center">
                    <svg class="w-12 h-12 text-gray-400 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    <p class="text-sm text-gray-500 font-medium">Thêm hình ảnh</p>
                    <p class="text-xs text-gray-400 mt-1">Click để chọn ảnh từ máy tính</p>
                  </div>
                </div>
              </div>
              
              <!-- Hidden File Input -->
              <input 
                ref="fileInput"
                type="file" 
                accept="image/*" 
                @change="onPickImage" 
                class="hidden"
              />
              
              <!-- File Info -->
              <div v-if="pickedImage" class="mt-2 p-2 bg-blue-50 rounded-lg">
                <div class="flex items-center">
                  <svg class="w-4 h-4 text-blue-600 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                  </svg>
                  <span class="text-sm text-blue-800 font-medium">{{ pickedImage.name }}</span>
                </div>
                <p class="text-xs text-blue-600 mt-1">Ảnh mới đã được chọn</p>
              </div>
            </div>
          </div>
        </div>
        
        <!-- Action Buttons -->
        <div class="flex justify-end gap-3 mt-8 pt-6 border-t border-gray-200">
          <button @click="closeEditModal" class="px-6 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50 transition-colors">
            Hủy
          </button>
          <button @click="handleUpdate" :disabled="saving" class="px-6 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center">
            <svg v-if="saving" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ saving ? 'Đang lưu...' : 'Lưu thay đổi' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 w-full max-w-md mx-4">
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
            Bạn có chắc chắn muốn xóa bài Writing 
            <span class="font-medium text-gray-900">"{{ writingTask?.title }}"</span>?
            <br>
            <span class="text-red-600">Hành động này không thể hoàn tác.</span>
          </p>
          
          <div class="flex items-center justify-center space-x-3">
            <button @click="showDeleteModal = false" 
              class="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 transition-colors">
              Huỷ
            </button>
            <button @click="handleDelete" :disabled="deleting"
              class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors">
              <span v-if="deleting" class="flex items-center">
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
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import { getWritingTaskById, updateWritingTask, deleteWritingTask } from '../../services/aiService'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'

const route = useRoute()
const router = useRouter()
const adminStore = useAdminStore()

// Data
const writingTaskId = computed(() => route.params.id)
const writingTask = ref(null)
const loading = ref(false)
const saving = ref(false)
const deleting = ref(false)

// Modals
const showEditModal = ref(false)
const showDeleteModal = ref(false)

// Edit form
const editForm = ref({
  title: '',
  theme: '',
  description: ''
})
const pickedImage = ref(null)
const currentImageUrl = ref('')
const imagePreview = ref('')
const fileInput = ref(null)

// Methods
const loadWritingTask = async () => {
  loading.value = true
  try {
    const resp = await getWritingTaskById(writingTaskId.value)
    writingTask.value = resp?.result || resp?.data || resp
  } catch (error) {
    console.error('Failed to load writing task:', error)
  } finally {
    loading.value = false
  }
}

const openEditModal = () => {
  if (writingTask.value) {
    editForm.value = {
      title: writingTask.value.title || '',
      theme: writingTask.value.theme || '',
      description: writingTask.value.description || ''
    }
    currentImageUrl.value = writingTask.value.imageUrl || ''
    pickedImage.value = null
    imagePreview.value = ''
    showEditModal.value = true
  }
}

const closeEditModal = () => {
  showEditModal.value = false
  pickedImage.value = null
  imagePreview.value = ''
}

const triggerFileInput = () => {
  if (fileInput.value) {
    fileInput.value.click()
  }
}

const onPickImage = (e) => {
  const file = e.target.files && e.target.files[0] ? e.target.files[0] : null
  pickedImage.value = file
  
  if (file) {
    // Create preview URL
    const reader = new FileReader()
    reader.onload = (event) => {
      imagePreview.value = event.target.result
    }
    reader.readAsDataURL(file)
  } else {
    imagePreview.value = ''
  }
}

const handleUpdate = async () => {
  try {
    saving.value = true
    await updateWritingTask(
      writingTaskId.value,
      editForm.value.theme,
      editForm.value.description,
      pickedImage.value || null,
      editForm.value.title
    )
    showEditModal.value = false
    await loadWritingTask()
  } catch (error) {
    console.error('Failed to update writing task:', error)
  } finally {
    saving.value = false
  }
}

const confirmDelete = () => {
  showDeleteModal.value = true
}

const handleDelete = async () => {
  try {
    deleting.value = true
    await deleteWritingTask(writingTaskId.value)
    router.push('/admin')
  } catch (error) {
    console.error('Failed to delete writing task:', error)
  } finally {
    deleting.value = false
  }
}

const formatDate = (iso) => {
  if (!iso) return ''
  try {
    const d = new Date(iso)
    return d.toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit'
    })
  } catch {
    return iso
  }
}

const handleTabNavigate = (tabId) => {
  adminStore.setActiveTab(tabId)
  const tab = adminStore.tabs.find(t => t.id === tabId)
  if (tab && tab.route) {
    router.push(tab.route)
  }
}

onMounted(() => {
  loadWritingTask()
})
</script>
