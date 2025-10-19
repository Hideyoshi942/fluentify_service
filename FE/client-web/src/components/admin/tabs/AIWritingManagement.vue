<template>
  <div class="space-y-6">
    <!-- Header Section -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Quản lý bài Writing</h1>
          <p class="text-gray-600 mt-1">Quản lý và theo dõi các bài tập Writing của người dùng</p>
        </div>
        <button @click="openCreate" class="bg-teal-600 text-white px-4 py-2 rounded-lg hover:bg-teal-700 transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
          </svg>
          Tạo bài Writing mới
                </button>
            </div>
        </div>

    <!-- Summary -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <div class="bg-white rounded-lg shadow-sm p-6">
        <div class="flex items-center">
          <div class="p-3 rounded-full bg-blue-100">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng số bài Writing</p>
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
              placeholder="Tìm kiếm bài Writing..."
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
          <h2 class="text-lg font-semibold text-gray-900">Danh sách bài Writing</h2>
          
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
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-48" @click="onSort('title')">
                Tiêu đề
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='title' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none w-32" @click="onSort('theme')">
                Chủ đề
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='theme' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider w-64">
                Mô tả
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
              <td colspan="6" class="px-6 py-6 text-center text-sm text-gray-500">Đang tải...</td>
            </tr>
            <tr v-else-if="items.length === 0">
              <td colspan="6" class="px-6 py-6 text-center text-sm text-gray-500">Không có dữ liệu</td>
            </tr>
            <tr v-else v-for="(row, idx) in items" :key="row.id" 
              class="hover:bg-gray-50 cursor-pointer" @click="navigateToDetail(row.id)">
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900 text-center">{{ (page - 1) * size + idx + 1 }}</td>
              <td class="px-4 py-4 text-sm text-gray-900">
                <div class="flex items-center">
                  <div v-if="row.imageUrl" class="flex-shrink-0 h-8 w-8 mr-2">
                    <img class="h-8 w-8 rounded object-cover" :src="row.imageUrl" :alt="row.title" />
                  </div>
                  <div v-else class="flex-shrink-0 h-8 w-8 mr-2 bg-gray-100 rounded flex items-center justify-center">
                    <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                    </svg>
                  </div>
                  <div class="font-medium truncate">{{ row.title }}</div>
                </div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.theme || 'Chưa có chủ đề' }}
                </span>
              </td>
              <td class="px-4 py-4 text-sm text-gray-600">
                <div class="truncate max-w-xs">{{ row.description || 'Không có mô tả' }}</div>
              </td>
              <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDate(row.createdAt) }}</td>
              <td class="px-4 py-4 whitespace-nowrap text-sm font-medium text-center" @click.stop>
                <button @click="confirmDelete(row)" class="text-red-600 hover:text-red-900 transition-colors">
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
            <!-- Image and Title -->
            <div class="mb-4">
              <div v-if="row.imageUrl" class="aspect-square bg-gray-100 rounded-lg overflow-hidden border-2 border-gray-200 mb-3">
                <img class="w-full h-full object-cover" :src="row.imageUrl" :alt="row.title" />
              </div>
              <div v-else class="aspect-square bg-gray-100 rounded-lg border-2 border-dashed border-gray-300 flex items-center justify-center mb-3">
                <svg class="w-12 h-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                </svg>
              </div>
              <h3 class="font-medium text-gray-900 truncate">{{ row.title }}</h3>
            </div>
            
            <!-- Details -->
            <div class="space-y-2 mb-4">
              <div class="flex items-center text-sm">
                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                  {{ row.theme || 'Chưa có chủ đề' }}
                </span>
              </div>
              
              <div class="text-sm text-gray-600">
                <div class="truncate">{{ row.description || 'Không có mô tả' }}</div>
              </div>
              
              <div class="text-xs text-gray-500">
                {{ formatDate(row.createdAt) }}
              </div>
            </div>
            
            <!-- Action Button -->
            <div class="pt-3 border-t border-gray-100" @click.stop>
              <button @click="confirmDelete(row)" class="w-full px-3 py-2 text-xs font-medium text-red-600 bg-red-50 rounded-md hover:bg-red-100 transition-colors">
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
          <button @click="goToPage(page-1)" :disabled="page<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang trước">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M12.78 4.22a.75.75 0 010 1.06L8.06 10l4.72 4.72a.75.75 0 11-1.06 1.06l-5.25-5.25a.75.75 0 010-1.06l5.25-5.25a.75.75 0 011.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
          <template v-for="it in paginationItems" :key="`p-${it}-${page}-${totalPages}`">
            <button v-if="it !== '...'" @click="goToPage(it)" :disabled="it === page || totalPages <= 1" :class="['h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center text-sm', it === page ? 'bg-teal-600 text-white border-teal-600' : 'hover:bg-gray-50', (it === page || totalPages <= 1) ? 'disabled:opacity-50' : '']">{{ it }}</button>
            <span v-else class="h-8 min-w-[2.25rem] px-2 border border-transparent rounded flex items-center justify-center text-sm text-gray-400">...</span>
          </template>
          <button @click="goToPage(page+1)" :disabled="page>=totalPages || totalPages<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang sau">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M7.22 15.78a.75.75 0 010-1.06L11.94 10 7.22 5.28a.75.75 0 111.06-1.06l5.25 5.25a.75.75 0 010 1.06l-5.25 5.25a.75.75 0 01-1.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
                </div>
            </div>
        </div>


        <!-- Create/Edit Modal -->
        <div v-if="showModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
            <div class="bg-white rounded-lg p-6 w-full max-w-4xl mx-4 max-h-[90vh] overflow-y-auto">
                <div class="flex items-center justify-between mb-6">
                    <h4 class="text-xl font-semibold text-gray-900">{{ isEditing ? 'Chỉnh sửa Writing' : 'Tạo bài Writing' }}</h4>
                    <button @click="closeModal" class="text-gray-400 hover:text-gray-600 transition-colors">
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
                            <input v-model="form.title" type="text" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent" placeholder="Nhập tiêu đề bài Writing" />
                    </div>
                        
                        <div>
                            <label class="block text-sm font-medium text-gray-700 mb-2">Chủ đề (theme)</label>
                            <div class="relative">
                                <select v-model="form.theme" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent appearance-none pr-10">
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
                            <textarea v-model="form.description" rows="6" class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent" placeholder="Nhập mô tả chi tiết cho bài Writing"></textarea>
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
                                            :alt="form.title" 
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
                    <button @click="closeModal" class="px-6 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50 transition-colors">
                        Hủy
                    </button>
                    <button @click="onSubmit" :disabled="saving" class="px-6 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center">
                        <svg v-if="saving" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                        </svg>
                        {{ saving ? 'Đang lưu...' : (isEditing ? 'Lưu thay đổi' : 'Tạo mới') }}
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
                    <span class="font-medium text-gray-900">"{{ itemToDelete?.title }}"</span>?
                    <br>
                    <span class="text-red-600">Hành động này không thể hoàn tác.</span>
                </p>
                
                <div class="flex items-center justify-center space-x-3">
                    <button @click="showDeleteModal = false; itemToDelete = null" 
                        class="px-4 py-2 border border-gray-300 rounded-md text-gray-700 hover:bg-gray-50 transition-colors">
                        Huỷ
                    </button>
                    <button @click="onDelete" :disabled="loading"
                        class="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors">
                        <span v-if="loading" class="flex items-center">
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
import { ref, onMounted, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { getAllWritingTasksAdmin, deleteWritingTask, createWritingTask, updateWritingTask } from '../../../services/aiService'
import Icon from '../../icons/Icon.vue'

const router = useRouter()

// Data
const loading = ref(false)
const items = ref([])
const totalItems = ref(0)
const totalPages = ref(0)
const page = ref(1)
const size = ref(20)
const sort = ref('createdAt')
const direction = ref('desc')
const keyword = ref('')
const viewMode = ref('list') // 'list' or 'grid'


// Modal
const showModal = ref(false)
const isEditing = ref(false)
const saving = ref(false)
const pickedImage = ref(null)
const currentImageUrl = ref('')
const imagePreview = ref('')
const fileInput = ref(null)
const form = ref({ id: null, title: '', theme: '', description: '' })

// Delete confirmation
const showDeleteModal = ref(false)
const itemToDelete = ref(null)

// Computed
const paginationItems = computed(() => {
  const current = page.value
  const total = totalPages.value
  const items = []
  
  if (total <= 7) {
    for (let i = 1; i <= total; i++) {
      items.push(i)
    }
  } else {
    items.push(1)
    if (current > 4) {
      items.push('...')
    }
    
    const start = Math.max(2, current - 1)
    const end = Math.min(total - 1, current + 1)
    
    for (let i = start; i <= end; i++) {
      items.push(i)
    }
    
    if (current < total - 3) {
      items.push('...')
    }
    items.push(total)
  }
  
  return items
})

// Methods
async function load() {
    loading.value = true
    try {
        const resp = await getAllWritingTasksAdmin(page.value - 1, size.value, sort.value, direction.value, keyword.value)
        
        if (resp?.result) {
            items.value = resp.result.content || []
            totalItems.value = resp.result.totalElements || 0
            totalPages.value = resp.result.totalPages || 0
        } else {
            items.value = []
            totalItems.value = 0
            totalPages.value = 0
        }
    } catch (e) {
        console.error('Failed to load writing tasks', e)
        items.value = []
        totalItems.value = 0
        totalPages.value = 0
    } finally {
        loading.value = false
    }
}

function onSort(field) {
    if (sort.value === field) {
        direction.value = direction.value === 'asc' ? 'desc' : 'asc'
    } else {
        sort.value = field
        direction.value = 'asc'
    }
    page.value = 1
    load()
}

function onSizeChange() {
    page.value = 1
    load()
}

function goToPage(newPage) {
    if (newPage >= 1 && newPage <= totalPages.value) {
        page.value = newPage
        load()
    }
}

function confirmDelete(item) {
    itemToDelete.value = item
    showDeleteModal.value = true
}

async function onDelete() {
    if (!itemToDelete.value?.id) return
    try {
        await deleteWritingTask(itemToDelete.value.id)
        showDeleteModal.value = false
        itemToDelete.value = null
        await load()
    } catch (e) {
        console.error('Delete writing failed', e)
    }
}


// Watchers
watch(keyword, () => {
    page.value = 1
    load()
})

onMounted(load)

function navigateToDetail(writingTaskId) {
    router.push(`/admin/writing/${writingTaskId}`)
}

function openCreate() {
    isEditing.value = false
    form.value = { id: null, title: '', theme: '', description: '' }
    currentImageUrl.value = ''
    pickedImage.value = null
    imagePreview.value = ''
    showModal.value = true
}

function openEdit(item) {
    isEditing.value = true
    form.value = { id: item.id, title: item.title || '', theme: item.theme || '', description: item.description || '' }
    currentImageUrl.value = item.imageUrl || ''
    pickedImage.value = null
    imagePreview.value = ''
    showModal.value = true
}

function closeModal() {
    showModal.value = false
    currentImageUrl.value = ''
    pickedImage.value = null
    imagePreview.value = ''
}

function triggerFileInput() {
    if (fileInput.value) {
        fileInput.value.click()
    }
}

function onPickImage(e) {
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

async function onSubmit() {
    try {
        saving.value = true
        if (isEditing.value && form.value.id) {
            await updateWritingTask(
                form.value.id,
                form.value.theme,
                form.value.description,
                pickedImage.value || null,
                form.value.title
            )
        } else {
            await createWritingTask(
                form.value.theme,
                form.value.description,
                pickedImage.value || null,
                form.value.title
            )
        }
        showModal.value = false
        await load()
    } finally {
        saving.value = false
    }
}

function formatDate(iso) {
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
</script>
