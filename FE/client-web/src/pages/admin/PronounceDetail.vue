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
                  <router-link to="/admin/ai-pronounce" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">AI Pronounce</router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">Chi tiết bài Pronounce</span>
                </div>
              </li>
            </ol>
          </nav>

          <!-- Loading State -->
          <div v-if="loading" class="flex items-center justify-center py-12">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-teal-600"></div>
            <span class="ml-2 text-gray-600">Đang tải...</span>
          </div>

          <!-- Error State -->
          <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-md p-4">
            <div class="flex">
              <div class="flex-shrink-0">
                <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                  <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
            </svg>
              </div>
              <div class="ml-3">
                <h3 class="text-sm font-medium text-red-800">Lỗi tải dữ liệu</h3>
                <div class="mt-2 text-sm text-red-700">
                  <p>{{ error }}</p>
                </div>
                <div class="mt-4">
                  <button @click="loadPronounceDetail" class="bg-red-100 px-3 py-2 rounded-md text-sm font-medium text-red-800 hover:bg-red-200">
              Thử lại
            </button>
                </div>
              </div>
            </div>
          </div>

          <!-- Content -->
          <div v-else-if="pronounceDetail" class="space-y-6">
            <!-- Header Section -->
            <div class="bg-white rounded-lg shadow-sm p-6">
              <div class="flex items-center justify-between">
                <div class="flex items-center space-x-4">
                    <div class="flex-shrink-0">
                    <div class="w-16 h-16 bg-blue-100 rounded-lg flex items-center justify-center">
                      <svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
                        </svg>
                      </div>
                    </div>
                  <div>
                    <h1 class="text-2xl font-bold text-gray-900">{{ pronounceDetail.text || 'Chưa có từ vựng' }}</h1>
                    <div class="flex items-center space-x-4 mt-2">
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                        {{ pronounceDetail.language || 'Chưa có ngôn ngữ' }}
                      </span>
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                        :class="levelBadgeClass(pronounceDetail.level)">
                        {{ pronounceDetail.level || 'Chưa có cấp độ' }}
                      </span>
                      </div>
                    </div>
                  </div>
                  <div class="flex items-center space-x-3">
                  <button @click="editPronounce" class="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500">
                      <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                      </svg>
                      Chỉnh sửa
                    </button>
                  <button @click="confirmDeletePronounce" class="inline-flex items-center px-4 py-2 border border-red-300 shadow-sm text-sm font-medium rounded-md text-red-700 bg-white hover:bg-red-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500">
                      <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                      </svg>
                      Xóa
                    </button>
                  </div>
                </div>
              </div>

            <!-- Details Section -->
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
              <!-- Main Content -->
              <div class="lg:col-span-2 space-y-6">
                <!-- Basic Information -->
                <div class="bg-white rounded-lg shadow-sm p-6">
                  <h2 class="text-lg font-semibold text-gray-900 mb-4">Thông tin cơ bản</h2>
                  <dl class="grid grid-cols-1 gap-x-4 gap-y-6 sm:grid-cols-2">
                      <div>
                        <dt class="text-sm font-medium text-gray-500">Từ/Cụm từ</dt>
                      <dd class="mt-1 text-sm text-gray-900 font-medium">{{ pronounceDetail.text || '—' }}</dd>
                      </div>
                      <div>
                        <dt class="text-sm font-medium text-gray-500">Ngôn ngữ</dt>
                      <dd class="mt-1 text-sm text-gray-900">{{ pronounceDetail.language || '—' }}</dd>
                      </div>
                      <div>
                        <dt class="text-sm font-medium text-gray-500">Cấp độ</dt>
                        <dd class="mt-1">
                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                          :class="levelBadgeClass(pronounceDetail.level)">
                          {{ pronounceDetail.level || '—' }}
                          </span>
                        </dd>
                      </div>
                    <div>
                      <dt class="text-sm font-medium text-gray-500">Phiên âm</dt>
                      <dd class="mt-1 text-sm text-gray-900 font-mono">{{ pronounceDetail.transcription || '—' }}</dd>
                    </div>
                    <div class="sm:col-span-2">
                      <dt class="text-sm font-medium text-gray-500">Nghĩa</dt>
                      <dd class="mt-1 text-sm text-gray-900">{{ pronounceDetail.mean || '—' }}</dd>
                      </div>
                    </dl>
                  </div>
                  
                 <!-- Media Section -->
                 <div v-if="pronounceDetail.mediaUrl && pronounceDetail.mediaUrl !== null" class="bg-white rounded-lg shadow-sm p-6">
                   <h2 class="text-lg font-semibold text-gray-900 mb-4">Media</h2>
                   <div class="flex justify-center">
                     <!-- Image -->
                     <div v-if="getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'IMAGE'" class="relative">
                       <img v-if="!mediaError" 
                            :src="pronounceDetail.mediaUrl" 
                            :alt="pronounceDetail.text"
                            class="max-w-full h-auto max-h-96 rounded-lg shadow-sm" 
                            @error="handleMediaError"
                            @load="handleMediaLoad" />
                       <div v-if="mediaError" class="max-w-full h-48 bg-gray-100 rounded-lg flex items-center justify-center">
                         <div class="text-center">
                           <svg class="w-12 h-12 text-gray-400 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                             <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
                           </svg>
                           <p class="text-sm text-gray-500">Không thể tải hình ảnh</p>
                         </div>
                       </div>
                       <div v-if="mediaLoading" class="absolute inset-0 flex items-center justify-center bg-gray-100 rounded-lg">
                         <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-teal-600"></div>
                       </div>
                     </div>
                     
                     <!-- Video -->
                     <div v-else-if="getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'VIDEO'" class="relative">
                       <video v-if="!mediaError" 
                              :src="pronounceDetail.mediaUrl" 
                              controls
                              class="max-w-full h-auto max-h-96 rounded-lg shadow-sm"
                              @error="handleMediaError"
                              @loadstart="handleMediaLoad"
                              @canplay="handleMediaLoad">
                         Trình duyệt của bạn không hỗ trợ video.
                       </video>
                       <div v-if="mediaError" class="max-w-full h-48 bg-gray-100 rounded-lg flex items-center justify-center">
                         <div class="text-center">
                           <svg class="w-12 h-12 text-gray-400 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                             <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                           </svg>
                           <p class="text-sm text-gray-500">Không thể tải video</p>
                         </div>
                       </div>
                       <div v-if="mediaLoading" class="absolute inset-0 flex items-center justify-center bg-gray-100 rounded-lg">
                         <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-teal-600"></div>
                       </div>
                     </div>
                     
                     <!-- Audio -->
                     <div v-else-if="getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'AUDIO'" class="w-full max-w-md">
                       <div class="bg-gray-50 rounded-lg p-4">
                         <div class="flex items-center justify-center mb-4">
                           <div class="w-16 h-16 bg-blue-100 rounded-full flex items-center justify-center">
                             <svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                               <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                             </svg>
                           </div>
                      </div>
                         <audio :src="pronounceDetail.mediaUrl" 
                                controls 
                                class="w-full" 
                                @error="handleMediaError"
                                @loadstart="handleMediaLoad"
                                @canplay="handleMediaLoad">
                           Trình duyệt của bạn không hỗ trợ audio.
                        </audio>
                       </div>
                     </div>

                     <!-- Unknown Media Type -->
                     <div v-else class="w-full max-w-md">
                       <div class="bg-gray-50 rounded-lg p-4">
                         <div class="flex items-center justify-center mb-4">
                           <div class="w-16 h-16 bg-gray-100 rounded-full flex items-center justify-center">
                             <svg class="w-8 h-8 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                               <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z" />
                             </svg>
                           </div>
                         </div>
                         <div class="text-center">
                           <p class="text-sm font-medium text-gray-900">Media File</p>
                           <p class="text-xs text-gray-500 mb-2">{{ getMediaTypeFromUrl(pronounceDetail.mediaUrl) }}</p>
                           <a :href="pronounceDetail.mediaUrl" 
                              target="_blank" 
                              class="text-xs text-teal-600 hover:text-teal-800 underline">
                             Mở file
                           </a>
                         </div>
                       </div>
                     </div>
                   </div>
                   
                   <!-- Media Info -->
                   <div class="text-center mt-4 space-y-2">
                     <div class="flex items-center justify-center space-x-4 text-xs text-gray-400">
                       <span>Loại: {{ getMediaTypeFromUrl(pronounceDetail.mediaUrl) }}</span>
                       <span>•</span>
                       <a :href="pronounceDetail.mediaUrl" 
                          target="_blank" 
                          class="text-teal-600 hover:text-teal-800 underline">
                         Xem gốc
                       </a>
                     </div>
                      </div>
                    </div>
                
                <!-- No Media State -->
                <div v-else class="bg-white rounded-lg shadow-sm p-6">
                  <h2 class="text-lg font-semibold text-gray-900 mb-4">Media</h2>
                  <div class="flex flex-col items-center justify-center py-8 text-gray-500">
                    <svg class="w-12 h-12 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 4V2a1 1 0 011-1h8a1 1 0 011 1v2m0 0V1a1 1 0 011-1h2a1 1 0 011 1v18a1 1 0 01-1 1H4a1 1 0 01-1-1V1a1 1 0 011-1h2a1 1 0 011 1v3m0 0h8m-8 0v16a1 1 0 001 1h6a1 1 0 001-1V4H7z" />
                    </svg>
                    <p class="text-sm">Không có media</p>
                    </div>
                  </div>
                </div>

              <!-- Sidebar -->
              <div class="space-y-6">
                <!-- Metadata -->
                <div class="bg-white rounded-lg shadow-sm p-6">
                  <h2 class="text-lg font-semibold text-gray-900 mb-4">Thông tin bổ sung</h2>
                  <dl class="space-y-4">
                    <div>
                      <dt class="text-sm font-medium text-gray-500">ID</dt>
                      <dd class="mt-1 text-sm text-gray-900 font-mono">{{ pronounceDetail.id }}</dd>
                    </div>
                    <div>
                      <dt class="text-sm font-medium text-gray-500">Ngày tạo</dt>
                      <dd class="mt-1 text-sm text-gray-900">{{ formatDate(pronounceDetail.createdAt) }}</dd>
                    </div>
                    <div>
                      <dt class="text-sm font-medium text-gray-500">Cập nhật lần cuối</dt>
                      <dd class="mt-1 text-sm text-gray-900">{{ pronounceDetail.updatedAt ? formatDate(pronounceDetail.updatedAt) : 'Chưa cập nhật' }}</dd>
                    </div>
                     <div v-if="pronounceDetail.mediaUrl && pronounceDetail.mediaUrl !== null">
                       <dt class="text-sm font-medium text-gray-500">Loại media</dt>
                       <dd class="mt-1">
                         <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                           {{ getMediaTypeFromUrl(pronounceDetail.mediaUrl) }}
                         </span>
                       </dd>
                     </div>
                  </dl>
                </div>

              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Edit Modal -->
    <div v-if="showEditModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeEditModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Chỉnh sửa bài Pronounce</h3>
          <button @click="closeEditModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="onSubmitEdit" class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Từ/Cụm từ <span class="text-red-500">*</span></label>
              <input v-model="editForm.text" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập từ hoặc cụm từ" required />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ <span class="text-red-500">*</span></label>
              <select v-model="editForm.language" @change="onLanguageChange" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" required>
                <option value="">Chọn ngôn ngữ</option>
                <option value="English">English</option>
                <option value="Japanese">Japanese</option>
              </select>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ <span class="text-red-500">*</span></label>
              <select v-model="editForm.level" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" required>
                <option value="">Chọn cấp độ</option>
                <!-- English levels -->
                <template v-if="editForm.language === 'English'">
                  <option value="BEGINNER">BEGINNER</option>
                  <option value="A1">A1</option>
                  <option value="A2">A2</option>
                  <option value="B1">B1</option>
                  <option value="B2">B2</option>
                  <option value="C1">C1</option>
                  <option value="C2">C2</option>
                </template>
                <!-- Japanese levels -->
                <template v-else-if="editForm.language === 'Japanese'">
                  <option value="N5">N5</option>
                  <option value="N4">N4</option>
                  <option value="N3">N3</option>
                  <option value="N2">N2</option>
                  <option value="N1">N1</option>
                </template>
              </select>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Phiên âm</label>
              <input v-model="editForm.transcription" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Ví dụ: /həˈloʊ/ hoặc こんにちは" />
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nghĩa</label>
            <textarea v-model="editForm.mean" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập nghĩa của từ/cụm từ"></textarea>
          </div>

          <!-- Media Upload Section for Edit -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Media (Tùy chọn)</label>
            
            <!-- Hidden File Input - Always present -->
            <input id="edit-media-upload" name="edit-media-upload" type="file" class="sr-only" accept="audio/*,video/*,image/*" @change="handleEditFileSelect" />
            
             <!-- Media Display -->
             <div v-if="(pronounceDetail.mediaUrl && pronounceDetail.mediaUrl !== null) || selectedEditFile" class="mb-4">
               <div class="text-center">
                 <div class="mb-3 cursor-pointer hover:opacity-80 transition-opacity" @click="triggerFileInput">
                   <!-- Current Image -->
                   <img v-if="!selectedEditFile && getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'IMAGE'" 
                        :src="pronounceDetail.mediaUrl" 
                        class="h-32 w-32 rounded-lg object-cover mx-auto shadow-sm" alt="Current media" />
                   <!-- New Image Preview -->
                   <img v-else-if="selectedEditFile && editMediaPreview && editForm.mediaType === 'IMAGE'" 
                        :src="editMediaPreview" 
                        class="h-32 w-32 rounded-lg object-cover mx-auto shadow-sm" alt="New media" />
                   
                   <!-- Current Video -->
                   <video v-else-if="!selectedEditFile && getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'VIDEO'" 
                          :src="pronounceDetail.mediaUrl" 
                          class="h-32 w-32 rounded-lg object-cover mx-auto shadow-sm" muted></video>
                   <!-- New Video Preview -->
                   <video v-else-if="selectedEditFile && editMediaPreview && editForm.mediaType === 'VIDEO'" 
                          :src="editMediaPreview" 
                          class="h-32 w-32 rounded-lg object-cover mx-auto shadow-sm" muted></video>
                   
                   <!-- Current Audio -->
                   <div v-else-if="!selectedEditFile && getMediaTypeFromUrl(pronounceDetail.mediaUrl) === 'AUDIO'" class="h-32 w-32 rounded-lg bg-blue-100 flex items-center justify-center mx-auto shadow-sm">
                     <svg class="h-16 w-16 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                       <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                     </svg>
                   </div>
                   <!-- New Audio Preview -->
                   <div v-else-if="selectedEditFile && editForm.mediaType === 'AUDIO'" class="h-32 w-32 rounded-lg bg-blue-100 flex items-center justify-center mx-auto shadow-sm">
                     <svg class="h-16 w-16 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                       <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                     </svg>
                   </div>
                   
                   <!-- Default Icon -->
                   <div v-else class="h-32 w-32 rounded-lg bg-gray-100 flex items-center justify-center mx-auto shadow-sm">
                     <svg class="h-16 w-16 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                       <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z" />
                     </svg>
                   </div>
                 </div>
                 <p class="text-sm font-medium text-gray-900">{{ selectedEditFile ? 'Media mới' : 'Media hiện tại' }}</p>
                 <p class="text-xs text-gray-500 mb-2">{{ selectedEditFile ? editForm.mediaType : getMediaTypeFromUrl(pronounceDetail.mediaUrl) }}</p>
                 <div class="flex justify-center gap-2">
                   <button type="button" @click="triggerFileInput" class="text-xs text-teal-600 hover:text-teal-800">Thay đổi</button>
                   <span v-if="selectedEditFile" class="text-xs text-gray-400">•</span>
                   <button v-if="selectedEditFile" type="button" @click="removeEditFile" class="text-xs text-red-600 hover:text-red-800">Xóa</button>
                 </div>
               </div>
             </div>
          
            <!-- File Input -->
            <div v-if="!selectedEditFile && (!pronounceDetail.mediaUrl || pronounceDetail.mediaUrl === null)" class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md hover:border-teal-400 transition-colors cursor-pointer" @click="triggerFileInput">
              <div class="space-y-1 text-center">
                <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                  <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
                <div class="flex text-sm text-gray-600">
                  <span class="font-medium text-teal-600 hover:text-teal-500">Chọn file mới</span>
                  <p class="pl-1">hoặc kéo thả vào đây</p>
                </div>
                <p class="text-xs text-gray-500">PNG, JPG, MP3, MP4, WAV lên đến 10MB</p>
              </div>
            </div>

          </div>
          
          <div class="flex items-center justify-end gap-3 pt-4">
            <button type="button" @click="closeEditModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">
              Hủy
            </button>
            <button type="submit" :disabled="saving" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700 disabled:opacity-50">
              <span v-if="saving" class="flex items-center">
                <svg class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
                Đang lưu...
              </span>
              <span v-else>Cập nhật</span>
            </button>
          </div>
        </form>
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

    <!-- Delete Confirmation Modal -->
  <div v-if="showDeleteConfirm" class="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
    <div class="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
      <div class="mt-3 text-center">
        <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-red-100">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
        <h3 class="text-lg font-medium text-gray-900 mt-4">Xác nhận xóa</h3>
        <div class="mt-2 px-7 py-3">
          <p class="text-sm text-gray-500">
            Bạn có chắc chắn muốn xóa bài Pronounce 
            <span class="font-semibold text-gray-900">"{{ deletingPronounce?.text || 'này' }}"</span>?
            <br>
            <span class="text-red-600">Hành động này không thể hoàn tác.</span>
          </p>
        </div>
        <div class="items-center px-4 py-3">
          <button 
            @click="deletePronounce" 
            class="px-4 py-2 bg-red-600 text-white text-base font-medium rounded-md w-24 mr-2 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-red-500"
          >
            Xóa
          </button>
          <button 
            @click="closeDeleteConfirm" 
            class="px-4 py-2 bg-gray-300 text-gray-800 text-base font-medium rounded-md w-24 hover:bg-gray-400 focus:outline-none focus:ring-2 focus:ring-gray-500"
          >
            Hủy
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import { getPronounceById, updatePronounce, deletePronounce as deletePronounceAPI } from '../../services/pronounceService'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'
import NotificationToast from '../../components/NotificationToast.vue'

const route = useRoute()
const router = useRouter()
const adminStore = useAdminStore()

// State
const loading = ref(false)
const error = ref(null)
const pronounceDetail = ref(null)
const showEditModal = ref(false)
const saving = ref(false)

// Edit form
const editForm = ref({
  text: '',
  language: '',
  level: '',
  transcription: '',
  mean: '',
  media: null,
  mediaType: ''
})

// Media upload state for edit
const selectedEditFile = ref(null)
const editMediaPreview = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Delete confirmation modal
const showDeleteConfirm = ref(false)
const deletingPronounce = ref(null)

// Media loading state
const mediaLoading = ref(false)
const mediaError = ref(false)

// Methods
const loadPronounceDetail = async () => {
    loading.value = true
    error.value = null
    mediaLoading.value = true
    mediaError.value = false
  try {
    const response = await getPronounceById(route.params.id)
    // Handle response structure: { code: 0, result: { ... } }
    if (response.code === 0 && response.result) {
      pronounceDetail.value = response.result
    } else {
      pronounceDetail.value = response
    }
  } catch (err) {
    error.value = 'Không thể tải thông tin bài Pronounce. Vui lòng thử lại.'
    console.error('Error loading pronounce detail:', err)
    showErrorNotification('Lỗi tải dữ liệu', err.message || 'Có lỗi xảy ra khi tải thông tin bài Pronounce')
  } finally {
    loading.value = false
  }
}

const editPronounce = () => {
  editForm.value = {
    text: pronounceDetail.value.text || '',
    language: pronounceDetail.value.language || '',
    level: pronounceDetail.value.level || '',
    transcription: pronounceDetail.value.transcription || '',
    mean: pronounceDetail.value.mean || '',
    media: null,
    mediaType: ''
  }
  selectedEditFile.value = null
  editMediaPreview.value = null
  showEditModal.value = true
}

const closeEditModal = () => {
  showEditModal.value = false
  editForm.value = {
    text: '',
    language: '',
    level: '',
    transcription: '',
    mean: '',
    media: null,
    mediaType: ''
  }
  selectedEditFile.value = null
  editMediaPreview.value = null
}

const onLanguageChange = () => {
  editForm.value.level = '' // Reset level when language changes
}

// File handling methods for edit
function handleEditFileSelect(event) {
  const file = event.target.files[0]
  if (!file) return

  // Validate file size (10MB limit)
  const maxSize = 10 * 1024 * 1024 // 10MB
  if (file.size > maxSize) {
    showErrorNotification('Lỗi', 'File quá lớn. Vui lòng chọn file nhỏ hơn 10MB.')
    return
  }

  // Validate file type
  const allowedTypes = ['image/', 'video/', 'audio/']
  const isValidType = allowedTypes.some(type => file.type.startsWith(type))
  if (!isValidType) {
    showErrorNotification('Lỗi', 'Loại file không được hỗ trợ. Vui lòng chọn file hình ảnh, video hoặc âm thanh.')
    return
  }

  selectedEditFile.value = file
  editForm.value.media = file

  // Determine media type
  if (file.type.startsWith('image/')) {
    editForm.value.mediaType = 'IMAGE'
  } else if (file.type.startsWith('video/')) {
    editForm.value.mediaType = 'VIDEO'
  } else if (file.type.startsWith('audio/')) {
    editForm.value.mediaType = 'AUDIO'
  }

  // Create preview for images and videos
  if (file.type.startsWith('image/') || file.type.startsWith('video/')) {
    const reader = new FileReader()
    reader.onload = (e) => {
      editMediaPreview.value = e.target.result
    }
    reader.readAsDataURL(file)
  }

  // Show success message
  showSuccessNotification('Thành công', `File "${file.name}" đã được chọn`)
}

function removeEditFile() {
  selectedEditFile.value = null
  editMediaPreview.value = null
  editForm.value.media = null
  editForm.value.mediaType = ''
  
  // Reset file input
  const fileInput = document.getElementById('edit-media-upload')
  if (fileInput) {
    fileInput.value = ''
  }
}

function formatFileSize(bytes) {
  if (bytes === 0) return '0 Bytes'
  const k = 1024
  const sizes = ['Bytes', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i]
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

// Media handling methods
const handleMediaLoad = () => {
  mediaLoading.value = false
  mediaError.value = false
}

const handleMediaError = () => {
  mediaLoading.value = false
  mediaError.value = true
  showErrorNotification('Lỗi tải media', 'Không thể tải media. Vui lòng kiểm tra URL hoặc thử lại.')
}

const onSubmitEdit = async () => {
  try {
    saving.value = true
    
    // Create FormData for multipart request
    const formData = new FormData()
    formData.append('text', editForm.value.text)
    formData.append('language', editForm.value.language)
    formData.append('level', editForm.value.level)
    formData.append('transcription', editForm.value.transcription || '')
    formData.append('mean', editForm.value.mean || '')
    
    // Add media file if selected
    if (editForm.value.media) {
      formData.append('media', editForm.value.media)
      formData.append('mediaType', editForm.value.mediaType)
    } else {
      // Send empty file and mediaType if no media selected
      formData.append('media', new File([], ''))
      formData.append('mediaType', '')
    }
    
    const response = await updatePronounce(route.params.id, formData)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật thành công', `Bài Pronounce "${editForm.value.text}" đã được cập nhật.`)
      closeEditModal()
      await loadPronounceDetail()
    } else {
      showErrorNotification('Lỗi cập nhật', response.message || 'Có lỗi xảy ra khi cập nhật bài Pronounce.')
    }
  } catch (err) {
    console.error('Error updating pronounce:', err)
    showErrorNotification('Lỗi cập nhật', err.message || 'Có lỗi xảy ra khi cập nhật bài Pronounce. Vui lòng thử lại.')
  } finally {
    saving.value = false
  }
}

const confirmDeletePronounce = () => {
  deletingPronounce.value = pronounceDetail.value
  showDeleteConfirm.value = true
}

const deletePronounce = async () => {
  try {
    const response = await deletePronounceAPI(route.params.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa thành công', `Bài Pronounce "${deletingPronounce.value?.text || 'này'}" đã được xóa.`)
      closeDeleteConfirm()
      router.push('/admin/ai-pronounce')
    } else {
      showErrorNotification('Lỗi xóa', response.message || 'Có lỗi xảy ra khi xóa bài Pronounce.')
    }
  } catch (err) {
    console.error('Error deleting pronounce:', err)
    showErrorNotification('Lỗi xóa', err.message || 'Có lỗi xảy ra khi xóa bài Pronounce. Vui lòng thử lại.')
  }
}

const closeDeleteConfirm = () => {
  showDeleteConfirm.value = false
  deletingPronounce.value = null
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

// Media selector for main view
const openMediaSelector = () => {
  // Trigger file input for media selection
  const fileInput = document.createElement('input')
  fileInput.type = 'file'
  fileInput.accept = 'audio/*,video/*,image/*'
  fileInput.onchange = (event) => {
    const file = event.target.files[0]
    if (file) {
      // Open edit modal with the selected file
      editPronounce()
      // Set the file in edit form
      setTimeout(() => {
        handleEditFileSelect({ target: { files: [file] } })
      }, 100)
    }
  }
  fileInput.click()
}

// Trigger file input for edit modal
const triggerFileInput = () => {
  const fileInput = document.getElementById('edit-media-upload')
  if (fileInput) {
    fileInput.click()
  }
}

const goBack = () => {
  router.push('/admin/ai-pronounce')
}

const levelBadgeClass = (level) => {
  const classes = {
    'BEGINNER': 'bg-green-100 text-green-800',
    'A1': 'bg-blue-100 text-blue-800',
    'A2': 'bg-blue-100 text-blue-800',
    'B1': 'bg-yellow-100 text-yellow-800',
    'B2': 'bg-yellow-100 text-yellow-800',
    'C1': 'bg-purple-100 text-purple-800',
    'C2': 'bg-purple-100 text-purple-800',
    'N5': 'bg-green-100 text-green-800',
    'N4': 'bg-blue-100 text-blue-800',
    'N3': 'bg-yellow-100 text-yellow-800',
    'N2': 'bg-orange-100 text-orange-800',
    'N1': 'bg-red-100 text-red-800'
  }
  return classes[level] || 'bg-gray-100 text-gray-800'
}

const formatDate = (dateString) => {
  if (!dateString) return '—'
  const date = new Date(dateString)
  return date.toLocaleDateString('vi-VN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const handleTabNavigate = (tab) => {
  // Find the tab configuration
  const tabConfig = adminStore.tabs.find(t => t.id === tab)
  if (tabConfig && tabConfig.route) {
    // Use Vue Router to navigate
    router.push(tabConfig.route)
  }
}

// Lifecycle
onMounted(() => {
  loadPronounceDetail()
})
</script>
