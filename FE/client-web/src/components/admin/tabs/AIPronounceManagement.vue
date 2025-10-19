<template>
  <div class="space-y-6">
    <!-- Header Section -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Quản lý bài Pronounce</h1>
          <p class="text-gray-600 mt-1">Quản lý và theo dõi các bài tập Pronounce của người dùng</p>
        </div>
        <button @click="openCreate" class="bg-teal-600 text-white px-4 py-2 rounded-lg hover:bg-teal-700 transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
          </svg>
          Tạo bài Pronounce mới
        </button>
      </div>
    </div>

    <!-- Summary -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <div class="bg-white rounded-lg shadow-sm p-6">
        <div class="flex items-center">
          <div class="p-3 rounded-full bg-blue-100">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng số bài Pronounce</p>
            <p class="text-2xl font-bold text-gray-900">{{ totalItems }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Filters and Search -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div class="flex flex-col sm:flex-row gap-4">
          <!-- Search -->
          <div class="relative">
            <svg class="absolute left-3 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
            </svg>
            <input
              v-model="keyword"
              type="text"
              placeholder="Tìm kiếm bài Pronounce..."
              class="pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent"
            />
          </div>
        </div>
      </div>
    </div>

    <!-- Data Display -->
    <div class="bg-white rounded-lg shadow-sm overflow-hidden">
      <div class="px-6 py-4 border-b border-gray-200">
        <div class="flex items-center justify-between">
          <h2 class="text-lg font-semibold text-gray-900">Danh sách bài Pronounce</h2>
          
          <!-- View Mode Toggle -->
          <div class="flex border border-gray-300 rounded-lg overflow-hidden">
            <button 
              @click="viewMode = 'list'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'list' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
              title="Hiển thị dạng danh sách"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16" />
              </svg>
            </button>
            <button 
              @click="viewMode = 'grid'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'grid' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
              title="Hiển thị dạng lưới"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z" />
              </svg>
            </button>
          </div>
        </div>
      </div>
      
      <!-- List View -->
      <div v-if="viewMode === 'list'" class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">
                STT
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-48" @click="onSort('text')">
                Từ/Cụm từ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='text' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('language')">
                Ngôn ngữ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='language' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('level')">
                Cấp độ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='level' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider w-64">
                Phiên âm
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('createdAt')">
                Ngày tạo
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='createdAt' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-20">
                Thao tác
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-if="loading">
              <td colspan="7" class="px-6 py-6 text-center text-sm text-gray-500">Đang tải...</td>
            </tr>
            <tr v-else-if="items.length === 0">
              <td colspan="7" class="px-6 py-6 text-center text-sm text-gray-500">Không có dữ liệu</td>
            </tr>
            <tr v-else v-for="(row, idx) in items" :key="row.id" 
              class="hover:bg-gray-50 cursor-pointer" @click="navigateToDetail(row.id)">
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900 text-center">{{ page * size + idx + 1 }}</td>
              <td class="px-4 py-4 text-sm text-gray-900">
                <div class="font-medium truncate">{{ row.text || 'Chưa có từ vựng' }}</div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.language || 'Chưa có ngôn ngữ' }}
                </span>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                  :class="levelBadgeClass(row.level)">{{ row.level || 'Chưa có cấp độ' }}</span>
              </td>
              <td class="px-4 py-4 text-sm text-gray-600">
                <div class="truncate max-w-xs font-mono">{{ row.transcription || 'Không có phiên âm' }}</div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDate(row.createdAt) }}</td>
              <td class="px-4 py-4 whitespace-nowrap text-sm font-medium text-center" @click.stop>
                <button @click="onDelete(row.id)" class="text-red-600 hover:text-red-900 transition-colors">
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                  </svg>
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- Grid View -->
      <div v-else-if="viewMode === 'grid'" class="p-6">
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
          <div 
            v-for="(row, idx) in items" 
            :key="row.id" 
            class="bg-white border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow cursor-pointer"
            @click="navigateToDetail(row.id)"
          >
            <!-- Header with Icon -->
            <div class="mb-4">
              <div class="flex items-center justify-center w-12 h-12 bg-blue-100 rounded-lg mb-3">
                <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
                </svg>
              </div>
              <h3 class="font-medium text-gray-900 truncate">{{ row.text || 'Chưa có từ vựng' }}</h3>
            </div>
            
            <!-- Details -->
            <div class="space-y-2 mb-4">
              <div class="flex items-center text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.language || 'Chưa có ngôn ngữ' }}
                </span>
              </div>
              
              <div class="flex items-center text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium"
                  :class="levelBadgeClass(row.level)">{{ row.level || 'Chưa có cấp độ' }}</span>
              </div>
              
              <div class="text-sm text-gray-600">
                <div class="truncate font-mono">{{ row.transcription || 'Không có phiên âm' }}</div>
              </div>
              
              <div class="text-xs text-gray-500">
                {{ formatDate(row.createdAt) }}
              </div>
            </div>
            
            <!-- Action Button -->
            <div class="pt-3 border-t border-gray-100" @click.stop>
              <button @click="onDelete(row.id)" class="w-full px-3 py-2 text-xs font-medium text-red-600 bg-red-50 rounded-md hover:bg-red-100 transition-colors">
                Xóa
              </button>
            </div>
          </div>
        </div>
      </div>

      <!-- Pagination -->
      <div v-if="totalPages > 0" class="flex items-center justify-between px-6 py-4 border-t border-gray-200">
        <div class="flex items-center space-x-2">
          <span class="text-sm text-gray-600">Hiển thị</span>
          <div class="relative">
            <select v-model.number="size" @change="onSizeChange" class="px-2 py-1 border border-gray-300 rounded appearance-none pr-5">
              <option :value="10">10</option>
              <option :value="20">20</option>
              <option :value="50">50</option>
              <option :value="100">100</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
              <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
          </div>
          <span class="text-sm text-gray-600">mục mỗi trang</span>
        </div>

        <div class="flex items-center space-x-2">
          <button @click="goToPage(page-1)" :disabled="page<=0" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang trước">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M12.78 4.22a.75.75 0 010 1.06L8.06 10l4.72 4.72a.75.75 0 11-1.06 1.06l-5.25-5.25a.75.75 0 010-1.06l5.25-5.25a.75.75 0 011.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
          <template v-for="it in paginationItems" :key="`p-${it}-${page}-${totalPages}`">
            <button v-if="it !== '...'" @click="goToPage(it)" :disabled="it === page || totalPages <= 1" :class="['h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center text-sm', it === page ? 'bg-teal-600 text-white border-teal-600' : 'hover:bg-gray-50', (it === page || totalPages <= 1) ? 'disabled:opacity-50' : '']">{{ it + 1 }}</button>
            <span v-else class="h-8 min-w-[2.25rem] px-2 border border-transparent rounded flex items-center justify-center text-sm text-gray-400">...</span>
          </template>
          <button @click="goToPage(page+1)" :disabled="page>=totalPages-1 || totalPages<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang sau">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M7.22 15.78a.75.75 0 010-1.06L11.94 10 7.22 5.28a.75.75 0 111.06-1.06l5.25 5.25a.75.75 0 010 1.06l-5.25 5.25a.75.75 0 01-1.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
        </div>
      </div>
    </div>

    <!-- Create/Edit Modal -->
    <div v-if="showModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">
            Tạo bài Pronounce mới
          </h3>
          <button @click="closeModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
            </svg>
          </button>
        </div>

        <form @submit.prevent="onSubmit" class="space-y-4">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Từ/Cụm từ <span class="text-red-500">*</span></label>
              <input v-model="form.text" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập từ hoặc cụm từ" required />
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ <span class="text-red-500">*</span></label>
              <select v-model="form.language" @change="onLanguageChange" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" required>
                <option value="">Chọn ngôn ngữ</option>
                <option value="English">English</option>
                <option value="Japanese">Japanese</option>
              </select>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ <span class="text-red-500">*</span></label>
              <select v-model="form.level" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" required>
                <option value="">Chọn cấp độ</option>
                <!-- English levels -->
                <template v-if="form.language === 'English'">
                  <option value="BEGINNER">BEGINNER</option>
                  <option value="A1">A1</option>
                  <option value="A2">A2</option>
                  <option value="B1">B1</option>
                  <option value="B2">B2</option>
                  <option value="C1">C1</option>
                  <option value="C2">C2</option>
                </template>
                <!-- Japanese levels -->
                <template v-else-if="form.language === 'Japanese'">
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
              <input v-model="form.transcription" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Ví dụ: /həˈloʊ/ hoặc こんにちは" />
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nghĩa</label>
            <textarea v-model="form.mean" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập nghĩa của từ/cụm từ"></textarea>
          </div>

          <!-- Media Upload Section -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Media (Tùy chọn)</label>
            
            <!-- File Input -->
            <div v-if="!selectedFile" class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md hover:border-teal-400 transition-colors">
              <div class="space-y-1 text-center">
                <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                  <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
                <div class="flex text-sm text-gray-600">
                  <label for="media-upload" class="relative cursor-pointer bg-white rounded-md font-medium text-teal-600 hover:text-teal-500 focus-within:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-teal-500">
                    <span>Chọn file</span>
                    <input id="media-upload" name="media-upload" type="file" class="sr-only" accept="audio/*,video/*,image/*" @change="handleFileSelect" />
                  </label>
                  <p class="pl-1">hoặc kéo thả vào đây</p>
                </div>
                <p class="text-xs text-gray-500">PNG, JPG, MP3, MP4, WAV lên đến 10MB</p>
              </div>
            </div>

            <!-- File Preview -->
            <div v-else class="mt-1">
              <div class="flex items-center justify-between p-3 bg-gray-50 rounded-md">
                <div class="flex items-center">
                  <div class="flex-shrink-0">
                    <!-- Image Preview -->
                    <img v-if="mediaPreview && form.mediaType === 'IMAGE'" :src="mediaPreview" class="h-10 w-10 rounded object-cover" alt="Preview" />
                    <!-- Video Preview -->
                    <video v-else-if="mediaPreview && form.mediaType === 'VIDEO'" :src="mediaPreview" class="h-10 w-10 rounded object-cover" muted></video>
                    <!-- Audio Icon -->
                    <div v-else-if="form.mediaType === 'AUDIO'" class="h-10 w-10 rounded bg-blue-100 flex items-center justify-center">
                      <svg class="h-6 w-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19V6l12-3v13M9 19c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zm12-3c0 1.105-1.343 2-3 2s-3-.895-3-2 1.343-2 3-2 3 .895 3 2zM9 10l12-3" />
                      </svg>
                    </div>
                    <!-- Default Icon -->
                    <div v-else class="h-10 w-10 rounded bg-gray-100 flex items-center justify-center">
                      <svg class="h-6 w-6 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z" />
                      </svg>
                    </div>
                  </div>
                  <div class="ml-3">
                    <p class="text-sm font-medium text-gray-900">{{ selectedFile.name }}</p>
                    <p class="text-xs text-gray-500">{{ formatFileSize(selectedFile.size) }} • {{ form.mediaType }}</p>
                  </div>
                </div>
                <button type="button" @click="removeFile" class="ml-3 text-red-600 hover:text-red-800">
                  <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>
            </div>
          </div>

          <div class="flex items-center justify-end gap-3 pt-4">
            <button type="button" @click="closeModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">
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
              <span v-else>Tạo mới</span>
            </button>
          </div>
        </form>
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

  <!-- Confirm Modal -->
  <ConfirmModal
    :show="showConfirm"
    title="Xác nhận xóa"
    :message="confirmMessage"
    confirmText="Xóa"
    cancelText="Hủy"
    variant="danger"
    @confirm="confirmDelete"
    @cancel="() => showConfirm = false"
    @close="() => showConfirm = false"
  />
  </div>
</template>

<script setup>
import { ref, onMounted, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { getAllPronounceAdmin, createPronounce, updatePronounce, deletePronounce } from '../../../services/pronounceService'
import Icon from '../../icons/Icon.vue'
import ConfirmModal from '../../ConfirmModal.vue'
import NotificationToast from '../../NotificationToast.vue'

const router = useRouter()

const loading = ref(false)
const items = ref([])
const showModal = ref(false)
const saving = ref(false)
const form = ref({ 
  text: '', 
  language: '', 
  level: '', 
  transcription: '', 
  mean: '', 
  media: null,
  mediaType: ''
})

// Media upload state
const selectedFile = ref(null)
const mediaPreview = ref(null)
const isUploadingMedia = ref(false)

// Pagination and search
const page = ref(0)
const size = ref(20)
const totalItems = ref(0)
const totalPages = ref(0)
const keyword = ref('')
const sort = ref('createdAt')
const direction = ref('desc')
const viewMode = ref('list') // 'list' or 'grid'

// Confirm & Notification state
const showConfirm = ref(false)
const confirmId = ref(null)
const confirmMessage = ref('Bạn có chắc muốn xóa mục Pronounce này? Hành động này không thể hoàn tác.')

const showNotification = ref(false)
const notificationData = ref({ type: 'info', title: '', message: '' })
const notify = (type, title, message) => { notificationData.value = { type, title, message }; showNotification.value = true }
const closeNotification = () => { showNotification.value = false }

// Methods
const load = async () => {
  loading.value = true
  try {
    const response = await getAllPronounceAdmin(page.value, size.value, sort.value, direction.value, keyword.value)
    
    // Handle Page response structure
    if (response?.result) {
      const pageData = response.result
      items.value = pageData.content || pageData.data || []
      totalItems.value = pageData.totalElements || pageData.total || 0
      totalPages.value = pageData.totalPages || Math.ceil(totalItems.value / size.value)
    } else if (Array.isArray(response)) {
      items.value = response
      totalItems.value = response.length
      totalPages.value = 1
    } else {
      items.value = []
      totalItems.value = 0
      totalPages.value = 0
    }
  } catch (error) {
    console.error('Error loading AI Pronounce items:', error)
    items.value = []
    totalItems.value = 0
    totalPages.value = 0
  } finally {
    loading.value = false
  }
}

function onDelete(id) {
  if (!id) return
  confirmId.value = id
  showConfirm.value = true
}

async function confirmDelete() {
  if (!confirmId.value) { showConfirm.value = false; return }
  try {
    await deletePronounce(confirmId.value)
    notify('success', 'Xóa thành công', 'Mục Pronounce đã được xóa.')
    await load()
  } catch (e) {
    console.error('Delete pronounce failed', e)
    const msg = e?.response?.data?.message || 'Không thể xóa mục Pronounce. Vui lòng thử lại.'
    notify('error', 'Xóa thất bại', msg)
  } finally {
    showConfirm.value = false
    confirmId.value = null
  }
}

function openCreate() {
  form.value = { text: '', language: '', level: '', transcription: '', mean: '', media: null, mediaType: '' }
  selectedFile.value = null
  mediaPreview.value = null
  showModal.value = true
}

function closeModal() {
  showModal.value = false
  form.value = { text: '', language: '', level: '', transcription: '', mean: '', media: null, mediaType: '' }
  selectedFile.value = null
  mediaPreview.value = null
}

// Language change handler
function onLanguageChange() {
  form.value.level = '' // Reset level when language changes
}

// File handling methods
function handleFileSelect(event) {
  const file = event.target.files[0]
  if (!file) return

  // Validate file size (10MB limit)
  const maxSize = 10 * 1024 * 1024 // 10MB
  if (file.size > maxSize) {
    notify('warning', 'Tệp quá lớn', 'Vui lòng chọn tệp nhỏ hơn 10MB.')
    return
  }

  // Validate file type
  const allowedTypes = ['image/', 'video/', 'audio/']
  const isValidType = allowedTypes.some(type => file.type.startsWith(type))
  if (!isValidType) {
    notify('warning', 'Tệp không hỗ trợ', 'Chỉ hỗ trợ hình ảnh, video hoặc âm thanh.')
    return
  }

  selectedFile.value = file
  form.value.media = file

  // Determine media type
  if (file.type.startsWith('image/')) {
    form.value.mediaType = 'IMAGE'
  } else if (file.type.startsWith('video/')) {
    form.value.mediaType = 'VIDEO'
  } else if (file.type.startsWith('audio/')) {
    form.value.mediaType = 'AUDIO'
  }

  // Create preview for images and videos
  if (file.type.startsWith('image/') || file.type.startsWith('video/')) {
    const reader = new FileReader()
    reader.onload = (e) => {
      mediaPreview.value = e.target.result
    }
    reader.readAsDataURL(file)
  }
}

function removeFile() {
  selectedFile.value = null
  mediaPreview.value = null
  form.value.media = null
  form.value.mediaType = ''
  
  // Reset file input
  const fileInput = document.getElementById('media-upload')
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

async function onSubmit() {
  try {
    saving.value = true
    
    // Create FormData for multipart request
    const formData = new FormData()
    formData.append('text', form.value.text)
    formData.append('language', form.value.language)
    formData.append('level', form.value.level)
    formData.append('transcription', form.value.transcription || '')
    formData.append('mean', form.value.mean || '')
    
    // Add media file if selected
    if (form.value.media) {
      formData.append('media', form.value.media)
      formData.append('mediaType', form.value.mediaType)
    } else {
      // Send empty file and mediaType if no media selected
      formData.append('media', new File([], ''))
      formData.append('mediaType', '')
    }
    
    await createPronounce(formData)
    showModal.value = false
    await load()
  } catch (error) {
    console.error('Error creating pronounce:', error)
    const msg = error?.response?.data?.message || 'Có lỗi xảy ra khi tạo bài Pronounce. Vui lòng thử lại.'
    notify('error', 'Tạo thất bại', msg)
  } finally {
    saving.value = false
  }
}

function navigateToDetail(pronounceTaskId) {
  router.push(`/admin/pronounce/${pronounceTaskId}`)
}

const levelBadgeClass = (level) => {
  const classes = {
    'BEGINNER': 'bg-green-100 text-green-800',
    'INTERMEDIATE': 'bg-yellow-100 text-yellow-800',
    'ADVANCED': 'bg-red-100 text-red-800'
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

// Methods
const onSort = (field) => {
  if (sort.value === field) {
    direction.value = direction.value === 'asc' ? 'desc' : 'asc'
  } else {
    sort.value = field
    direction.value = 'desc'
  }
  page.value = 0
  load()
}

const onSizeChange = () => {
  page.value = 0
  load()
}

const goToPage = (newPage) => {
  if (newPage >= 0 && newPage < totalPages.value) {
    page.value = newPage
    load()
  }
}

// Computed properties
const paginationItems = computed(() => {
  const items = []
  const current = page.value
  const total = totalPages.value
  
  if (total <= 7) {
    for (let i = 0; i < total; i++) {
      items.push(i)
    }
  } else {
    if (current <= 3) {
      for (let i = 0; i <= 4; i++) {
        items.push(i)
      }
      items.push('...')
      items.push(total - 1)
    } else if (current >= total - 4) {
      items.push(0)
      items.push('...')
      for (let i = total - 5; i < total; i++) {
        items.push(i)
      }
    } else {
      items.push(0)
      items.push('...')
      for (let i = current - 1; i <= current + 1; i++) {
        items.push(i)
      }
      items.push('...')
      items.push(total - 1)
    }
  }
  
  return items
})

// Watch for keyword changes with debounce
let searchTimeout = null
watch(keyword, (newKeyword) => {
  if (searchTimeout) {
    clearTimeout(searchTimeout)
  }
  searchTimeout = setTimeout(() => {
    page.value = 0
    load()
  }, 500)
})

// Lifecycle
onMounted(() => {
  load()
})
</script>
