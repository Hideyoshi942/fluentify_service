<template>
  <div class="space-y-6">
    <!-- Page Header -->
    <div class="flex justify-between items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Quản lý người dùng</h1>
        <p class="text-gray-600">Quản lý tài khoản người dùng và quyền truy cập</p>
      </div>
      <div class="flex gap-2">
        <button @click="openAddUserModal" class="bg-teal-600 hover:bg-teal-700 text-white px-4 py-2 rounded-lg font-medium transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
          </svg>
          Thêm người dùng
        </button>
      </div>
    </div>
    
    <!-- Stats Cards -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-blue-100 rounded-lg">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197m13.5-9a2.5 2.5 0 11-5 0 2.5 2.5 0 015 0z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng người dùng</p>
            <p class="text-2xl font-bold text-gray-900">{{ totalUsers }}</p>
          </div>
        </div>
      </div>

      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-green-100 rounded-lg">
            <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Đã xác thực</p>
            <p class="text-2xl font-bold text-gray-900">{{ activeUsersCount }}</p>
          </div>
        </div>
      </div>

      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-red-100 rounded-lg">
            <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M18.364 18.364A9 9 0 005.636 5.636m12.728 12.728L5.636 5.636m12.728 12.728L18.364 5.636M5.636 18.364l12.728-12.728" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Chưa xác thực</p>
            <p class="text-2xl font-bold text-gray-900">{{ inactiveUsersCount }}</p>
          </div>
        </div>
      </div>

      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-purple-100 rounded-lg">
            <svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197m13.5-9a2.5 2.5 0 11-5 0 2.5 2.5 0 015 0z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Trang hiện tại</p>
            <p class="text-2xl font-bold text-gray-900">{{ paginationInfo.start }}-{{ paginationInfo.end }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Search and Filters -->
    <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
      <div class="flex flex-col md:flex-row gap-4">
        <div class="flex-1">
          <div class="relative">
            <input
              v-model="searchQuery"
              type="text"
              placeholder="Tìm kiếm người dùng..."
              class="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
            />
            <svg class="absolute left-3 top-2.5 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
            </svg>
          </div>
        </div>
        <div class="flex gap-2">
          <div class="relative">
            <select v-model="statusFilter" @change="filterByStatus" class="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
              <option value="">Tất cả trạng thái</option>
              <option value="verified">Đã xác thực</option>
              <option value="unverified">Chưa xác thực</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
              <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
          </div>
          <button @click="searchUsers" class="px-4 py-2 bg-teal-600 hover:bg-teal-700 text-white rounded-lg transition-colors">
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
            </svg>
          </button>
          <button 
            @click="resetToFirstPage" 
            class="px-4 py-2 bg-gray-600 hover:bg-gray-700 text-white rounded-lg transition-colors"
            title="Reset về trang đầu tiên và xóa bộ lọc"
          >
            <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
            </svg>
          </button>
        </div>
        </div>
    </div>

    <!-- Users Display -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
      <div class="px-6 py-4 border-b border-gray-200">
        <div class="flex items-center justify-between">
          <h2 class="text-lg font-semibold text-gray-900">Danh sách người dùng</h2>
          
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
      
      <!-- Loading State -->
      <div v-if="isLoading" class="flex items-center justify-center py-12">
        <div class="flex items-center space-x-2">
          <svg class="animate-spin h-6 w-6 text-teal-600" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <span class="text-gray-600">Đang tải dữ liệu...</span>
        </div>
      </div>
      
      <!-- Empty State -->
      <div v-else-if="!isLoading && filteredUsers.length === 0" class="flex items-center justify-center py-12">
        <div class="text-center">
          <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197m13.5-9a2.5 2.5 0 11-5 0 2.5 2.5 0 015 0z" />
          </svg>
          <h3 class="mt-2 text-sm font-medium text-gray-900">Không có người dùng</h3>
          <p class="mt-1 text-sm text-gray-500">Không tìm thấy người dùng nào phù hợp với tiêu chí tìm kiếm.</p>
        </div>
      </div>
      
      <!-- List View -->
      <div v-else-if="!isLoading && filteredUsers.length > 0 && viewMode === 'list'" class="overflow-x-auto">
        <!-- Table -->
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">
                STT
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('displayName')">
                Người dùng
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='displayName' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('email')">
                Email
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='email' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('emailVerified')">
                Trạng thái
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='emailVerified' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('createdAt')">
                Ngày tham gia
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sort!=='createdAt' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-20">
                Thao tác
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="(user, idx) in filteredUsers" :key="user.id" class="hover:bg-gray-50 cursor-pointer" @click="openViewModal(user)">
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900 text-center">
                {{ (currentPage - 1) * pageSize + idx + 1 }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <div class="flex-shrink-0 h-10 w-10">
                    <!-- Loading state -->
                    <div v-if="loadingProfiles[user.id]" class="h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                      <svg class="animate-spin h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                      </svg>
                    </div>
                    <!-- Avatar image -->
                    <img 
                      v-else-if="completeUserProfiles[user.id]?.avatarUrl" 
                      :src="completeUserProfiles[user.id].avatarUrl" 
                      :alt="ensureUserDisplayProperties(user).displayName"
                      class="h-10 w-10 rounded-full object-cover border-2 border-gray-200"
                      @error="handleAvatarError"
                    />
                    <!-- Fallback with initial -->
                    <div v-else class="h-10 w-10 rounded-full bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center">
                      <span class="text-white text-sm font-medium">{{ getUserInitial(ensureUserDisplayProperties(user)) }}</span>
                    </div>
                  </div>
                  <div class="ml-4">
                    <div class="text-sm font-medium text-gray-900">{{ ensureUserDisplayProperties(user).displayName }}</div>
                    <div class="text-sm text-gray-500">ID: {{ user.id }}</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="text-sm text-gray-900">{{ ensureUserDisplayProperties(user).email }}</div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span :class="[
                  'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium',
                  ensureUserDisplayProperties(user).statusClass
                ]">
                  {{ ensureUserDisplayProperties(user).statusText }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                {{ ensureUserDisplayProperties(user).formattedCreatedAt }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-center" @click.stop>
                <div class="flex space-x-2 justify-center">
                  <button @click="openEditModal(user)" class="text-teal-600 hover:text-teal-900">Chỉnh sửa</button>
                  <button @click="openDeleteConfirm(user)" class="text-red-600 hover:text-red-900">Xóa</button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      
      <!-- Grid View -->
      <div v-else-if="!isLoading && filteredUsers.length > 0 && viewMode === 'grid'" class="p-6">
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
          <div 
            v-for="(user, idx) in filteredUsers" 
            :key="user.id" 
            class="bg-white border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow cursor-pointer"
            @click="openViewModal(user)"
          >
            <!-- User Avatar and Info -->
            <div class="flex items-center space-x-3 mb-4">
              <div class="flex-shrink-0">
                <!-- Loading state -->
                <div v-if="loadingProfiles[user.id]" class="h-12 w-12 rounded-full bg-gray-200 flex items-center justify-center">
                  <svg class="animate-spin h-6 w-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                  </svg>
                </div>
                <!-- Avatar image -->
                <img 
                  v-else-if="completeUserProfiles[user.id]?.avatarUrl" 
                  :src="completeUserProfiles[user.id].avatarUrl" 
                  :alt="ensureUserDisplayProperties(user).displayName"
                  class="h-12 w-12 rounded-full object-cover border-2 border-gray-200"
                  @error="handleAvatarError"
                />
                <!-- Fallback with initial -->
                <div v-else class="h-12 w-12 rounded-full bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center">
                  <span class="text-white text-lg font-medium">{{ getUserInitial(ensureUserDisplayProperties(user)) }}</span>
                </div>
              </div>
              <div class="flex-1 min-w-0">
                <h3 class="text-sm font-medium text-gray-900 truncate">{{ ensureUserDisplayProperties(user).displayName }}</h3>
                <p class="text-xs text-gray-500 truncate">ID: {{ user.id }}</p>
              </div>
            </div>
            
            <!-- User Details -->
            <div class="space-y-2 mb-4">
              <div class="flex items-center text-sm text-gray-600">
                <svg class="w-4 h-4 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 12a4 4 0 10-8 0 4 4 0 008 0zm0 0v1.5a2.5 2.5 0 005 0V12a9 9 0 10-9 9m4.5-1.206a8.959 8.959 0 01-4.5 1.207" />
                </svg>
                <span class="truncate">{{ ensureUserDisplayProperties(user).email }}</span>
              </div>
              
              <div class="flex items-center text-sm">
                <span :class="[
                  'inline-flex items-center px-2 py-1 rounded-full text-xs font-medium',
                  ensureUserDisplayProperties(user).statusClass
                ]">
                  {{ ensureUserDisplayProperties(user).statusText }}
                </span>
              </div>
              
              <div class="flex items-center text-xs text-gray-500">
                <svg class="w-4 h-4 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                </svg>
                {{ ensureUserDisplayProperties(user).formattedCreatedAt }}
              </div>
            </div>
            
            <!-- Action Buttons -->
            <div class="flex space-x-2 pt-3 border-t border-gray-100" @click.stop>
              <button 
                @click="openEditModal(user)" 
                class="flex-1 px-3 py-2 text-xs font-medium text-teal-600 bg-teal-50 rounded-md hover:bg-teal-100 transition-colors"
              >
                Chỉnh sửa
              </button>
              <button 
                @click="openDeleteConfirm(user)" 
                class="flex-1 px-3 py-2 text-xs font-medium text-red-600 bg-red-50 rounded-md hover:bg-red-100 transition-colors"
              >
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
            <select v-model.number="pageSize" @change="onSizeChange" class="px-2 py-1 border border-gray-300 rounded appearance-none pr-5">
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
          <button @click="changePage(currentPage-1)" :disabled="currentPage<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang trước">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M12.78 4.22a.75.75 0 010 1.06L8.06 10l4.72 4.72a.75.75 0 11-1.06 1.06l-5.25-5.25a.75.75 0 010-1.06l5.25-5.25a.75.75 0 011.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
          <template v-for="it in paginationItems" :key="`p-${it}-${currentPage}-${totalPages}`">
            <button v-if="it !== '...'" @click="changePage(it)" :disabled="it === currentPage || totalPages <= 1" :class="['h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center text-sm', it === currentPage ? 'bg-teal-600 text-white border-teal-600' : 'hover:bg-gray-50', (it === currentPage || totalPages <= 1) ? 'disabled:opacity-50' : '']">{{ it }}</button>
            <span v-else class="h-8 min-w-[2.25rem] px-2 border border-transparent rounded flex items-center justify-center text-sm text-gray-400">...</span>
          </template>
          <button @click="changePage(currentPage+1)" :disabled="currentPage>=totalPages || totalPages<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang sau">
            <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
              <path fill-rule="evenodd" d="M7.22 15.78a.75.75 0 010-1.06L11.94 10 7.22 5.28a.75.75 0 111.06-1.06l5.25 5.25a.75.75 0 010 1.06l-5.25 5.25a.75.75 0 01-1.06 0z" clip-rule="evenodd" />
            </svg>
          </button>
        </div>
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
  <ConfirmModal
    :show="showDeleteModal"
    title="Xác nhận xóa người dùng"
    :message="deleteConfirmMessage"
    confirmText="Xóa"
    cancelText="Hủy"
    variant="danger"
    @confirm="confirmDelete"
    @cancel="closeDeleteModal"
    @close="closeDeleteModal"
  />

  <ViewUserModal
    :show="showViewModal"
    :user="userToView"
    @close="showViewModal = false"
    @edit="handleViewToEdit"
  />
  
  <EditUserModal
    :show="showEditModal"
    :user="userToEdit"
    @save="handleSaveEdit"
    @cancel="closeEditModal"
    @close="closeEditModal"
    @avatar-updated="handleAvatarUpdated"
    @reload-profile="handleReloadProfile"
  />

  <AddUserModal
    :show="showAddUserModal"
    @close="closeAddUserModal"
    @user-created="handleUserCreated"
  />
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { getAllUsers, deleteUser } from '../../../services/userService.js'
import { GetAllUsersRequest } from '../../../dto/requests/user/getAllUsersRequest.js'
import { GetAllUsersResponse } from '../../../dto/responses/user/getAllUsersResponse.js'
import { useAdminStore } from '../../../stores/adminStore.js'
import ConfirmModal from '../../ConfirmModal.vue'
import EditUserModal from '../EditUserModal.vue'
import ViewUserModal from '../ViewUserModal.vue'
import AddUserModal from '../AddUserModal.vue'
import { getProfileByAccountId } from '../../../services/userService.js'
import NotificationToast from '../../NotificationToast.vue'
import Icon from '../../icons/Icon.vue'

// Reactive data
const users = ref([])
const isLoading = ref(false)
const searchQuery = ref('')
const statusFilter = ref('')
const currentPage = ref(1) // Start from page 1
const pageSize = ref(10)
const totalUsers = ref(0)
const totalPages = ref(0)
const userProfiles = ref({}) // Store user profiles with avatar URLs
const loadingProfiles = ref({}) // Track loading state for each profile
const sort = ref('createdAt')
const direction = ref('desc')
const viewMode = ref('list') // 'list' or 'grid'

// Use admin store
const adminStore = useAdminStore()

// Local storage keys
const STORAGE_KEYS = {
  CURRENT_PAGE: 'userManagement_currentPage',
  SEARCH_QUERY: 'userManagement_searchQuery',
  STATUS_FILTER: 'userManagement_statusFilter',
  VIEW_MODE: 'userManagement_viewMode'
}

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Delete confirm modal state
const showDeleteModal = ref(false)
const userToDelete = ref(null)

const deleteConfirmMessage = computed(() => {
  const name = userToDelete.value && userToDelete.value.displayName ? userToDelete.value.displayName : ''
  return `Bạn có chắc chắn muốn xóa người dùng "${name}"? Hành động này không thể hoàn tác.`
})

// Edit modal state
const showEditModal = ref(false)
const userToEdit = ref(null)

// Add user modal state
const showAddUserModal = ref(false)

// Save state to localStorage
const saveState = () => {
  try {
    localStorage.setItem(STORAGE_KEYS.CURRENT_PAGE, currentPage.value.toString())
    localStorage.setItem(STORAGE_KEYS.SEARCH_QUERY, searchQuery.value)
    localStorage.setItem(STORAGE_KEYS.STATUS_FILTER, statusFilter.value)
    localStorage.setItem(STORAGE_KEYS.VIEW_MODE, viewMode.value)
    
    // Save userProfiles to persist avatar updates
    localStorage.setItem('userProfiles', JSON.stringify(userProfiles.value))
  } catch (error) {
    console.warn('Could not save state to localStorage:', error)
  }
}

// Load state from localStorage
const loadState = () => {
  try {
    const savedPage = localStorage.getItem(STORAGE_KEYS.CURRENT_PAGE)
    const savedSearch = localStorage.getItem(STORAGE_KEYS.SEARCH_QUERY)
    const savedFilter = localStorage.getItem(STORAGE_KEYS.STATUS_FILTER)
    const savedViewMode = localStorage.getItem(STORAGE_KEYS.VIEW_MODE)
    const savedUserProfiles = localStorage.getItem('userProfiles')
    
    if (savedPage) {
      currentPage.value = parseInt(savedPage, 10)
    }
    if (savedSearch) {
      searchQuery.value = savedSearch
    }
    if (savedFilter) {
      statusFilter.value = savedFilter
    }
    if (savedViewMode) {
      viewMode.value = savedViewMode
    }
    if (savedUserProfiles) {
      try {
        userProfiles.value = JSON.parse(savedUserProfiles)
        console.log('Loaded userProfiles from localStorage:', userProfiles.value)
      } catch (parseError) {
        console.warn('Could not parse saved userProfiles:', parseError)
      }
    }
  } catch (error) {
    console.warn('Could not load state from localStorage:', error)
  }
}

// Clear saved state
const clearSavedState = () => {
  try {
    localStorage.removeItem(STORAGE_KEYS.CURRENT_PAGE)
    localStorage.removeItem(STORAGE_KEYS.SEARCH_QUERY)
    localStorage.removeItem(STORAGE_KEYS.STATUS_FILTER)
    localStorage.removeItem(STORAGE_KEYS.VIEW_MODE)
    localStorage.removeItem('userProfiles')
  } catch (error) {
    console.warn('Could not clear state from localStorage:', error)
  }
}

// Reset to first page and clear filters
const resetToFirstPage = async () => {
  // Clear saved state
  clearSavedState()
  
  // Reset component state
  currentPage.value = 1
  searchQuery.value = ''
  statusFilter.value = ''
  
  // Load first page
  const request = new GetAllUsersRequest('', 0, pageSize.value)
  await loadUsers(request, true) // Save state after reset
}

// Go to overview tab
const goToOverview = () => {
  adminStore.resetToOverview()
}

// Load user profile for avatar
const loadUserProfile = async (userId) => {
  if (userProfiles.value[userId] || loadingProfiles.value[userId]) {
    return // Already loaded or loading
  }
  
  try {
    loadingProfiles.value[userId] = true
    const response = await getProfileByAccountId(userId)
    
    if (response.code === 0 && response.result) {
      // Ensure we have complete user information
      const user = users.value.find(u => u.id === userId)
      if (user) {
        userProfiles.value[userId] = {
          ...response.result,
          id: user.id,
          email: user.email,
          displayName: user.displayName,
          emailVerified: user.emailVerified,
          createdAt: user.createdAt
        }
      } else {
        userProfiles.value[userId] = response.result
      }
    }
  } catch (error) {
    console.error(`Error loading profile for user ${userId}:`, error)
  } finally {
    loadingProfiles.value[userId] = false
  }
}

// Load users from API
const loadUsers = async (request = new GetAllUsersRequest(), shouldSaveState = true) => {
  try {
    isLoading.value = true
    
    // Call API with request parameters
    const response = await getAllUsers(request)
    
    // Parse response
    if (response && response.result) {
      const usersResponse = new GetAllUsersResponse(response.result)
      
      users.value = usersResponse.content
      totalUsers.value = usersResponse.totalElements
      totalPages.value = usersResponse.totalPages
      currentPage.value = usersResponse.number + 1 // Convert 0-based to 1-based
      
      // Load profiles for all users in current page
      await Promise.all(users.value.map(user => loadUserProfile(user.id)))
      
      // Save state after successful load only if requested
      if (shouldSaveState) {
        saveState()
      }
    } else {
      throw new Error('Invalid response format')
    }
    
  } catch (error) {
    console.error('Error loading users:', error)
    showErrorNotification('Lỗi tải dữ liệu', 'Không thể tải danh sách người dùng. Vui lòng thử lại.')
  } finally {
    isLoading.value = false
  }
}

// Search users
const searchUsers = async () => {
  const request = new GetAllUsersRequest(searchQuery.value, 0, pageSize.value)
  await loadUsers(request, true) // Save state after search
}

// Change page
const changePage = async (pageNum) => {
  // Convert 1-based page number to 0-based for API
  const apiPageNum = pageNum - 1
  const request = new GetAllUsersRequest(searchQuery.value, apiPageNum, pageSize.value)
  await loadUsers(request, true) // Save state after page change
}

// Sort functionality
const onSort = async (field) => {
  if (sort.value === field) {
    direction.value = direction.value === 'asc' ? 'desc' : 'asc'
  } else {
    sort.value = field
    direction.value = 'asc'
  }
  currentPage.value = 1
  await loadUsers(new GetAllUsersRequest(searchQuery.value, 0, pageSize.value), true)
}

// Size change functionality
const onSizeChange = async () => {
  currentPage.value = 1
  await loadUsers(new GetAllUsersRequest(searchQuery.value, 0, pageSize.value), true)
}

// Filter by status
const filterByStatus = async () => {
  // Note: API doesn't support status filter, so we'll filter client-side
  // In a real implementation, you might want to add status to the API
  await searchUsers() // searchUsers already saves state
}

// Computed properties
const filteredUsers = computed(() => {
  let filtered = users.value

  if (statusFilter.value) {
    filtered = filtered.filter(user => {
      if (statusFilter.value === 'verified') {
        return user.emailVerified
      } else if (statusFilter.value === 'unverified') {
        return !user.emailVerified
      }
      return true
    })
  }

  return filtered
})

// Ensure user object has all required properties for display
const ensureUserDisplayProperties = (user) => {
  if (!user) return user
  
  // Ensure all required properties exist for display
  return {
    ...user,
    id: user.id,
    email: user.email || '',
    username: user.username || '',
    emailVerified: user.emailVerified || false,
    createdAt: user.createdAt,
    displayName: user.displayName || user.username || user.email || 'Unknown User',
    avatarUrl: user.avatarUrl,
    // Ensure computed properties work correctly
    statusClass: user.emailVerified ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800',
    statusText: user.emailVerified ? 'Đã xác thực' : 'Chưa xác thực',
    formattedCreatedAt: user.createdAt ? new Date(user.createdAt).toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit'
    }) : 'N/A'
  }
}

// Ensure user information is complete
const completeUserProfiles = computed(() => {
  const complete = {}
  users.value.forEach(user => {
    if (userProfiles.value[user.id]) {
      complete[user.id] = {
        ...userProfiles.value[user.id],
        id: user.id,
        email: user.email,
        displayName: user.displayName,
        emailVerified: user.emailVerified,
        createdAt: user.createdAt
      }
    }
  })
  return complete
})

const activeUsersCount = computed(() => {
  return users.value.filter(user => user.emailVerified).length
})

const inactiveUsersCount = computed(() => {
  return users.value.filter(user => !user.emailVerified).length
})

const paginationInfo = computed(() => {
  const start = (currentPage.value - 1) * pageSize.value + 1
  const end = Math.min(currentPage.value * pageSize.value, totalUsers.value)
  
  return {
    start,
    end,
    total: totalUsers.value,
    currentPage: currentPage.value,
    totalPages: totalPages.value,
    hasNext: currentPage.value < totalPages.value,
    hasPrevious: currentPage.value > 1
  }
})

const paginationItems = computed(() => {
  const current = currentPage.value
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

// Notification functions
const showFeatureNotification = (feature) => {
  const notifications = {
    'add-user': {
      type: 'info',
      title: 'Thêm người dùng',
      message: 'Form thêm người dùng mới sẽ được mở trong cửa sổ popup.'
    },
    'edit-user': {
      type: 'info',
      title: 'Chỉnh sửa người dùng',
      message: 'Form chỉnh sửa thông tin người dùng sẽ được mở.'
    },
    'delete-user': {
      type: 'warning',
      title: 'Xóa người dùng',
      message: 'Bạn có chắc chắn muốn xóa người dùng này? Hành động này không thể hoàn tác.'
    }
  }

  const notification = notifications[feature] || {
    type: 'info',
    title: 'Thông báo',
    message: 'Tính năng này đang được phát triển.'
  }

  notificationData.value = notification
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

// Utility functions
const getUserInitial = (user) => {
  if (!user) return '?'
  
  // Try to get initial from displayName, username, or email
  const name = user.displayName || user.username || user.email || ''
  if (name) {
    // Get first character and convert to uppercase
    return name.charAt(0)
  }
  
  return '?'
}

// Handle avatar image error
const handleAvatarError = (event) => {
  // Hide the broken image and show fallback
  event.target.style.display = 'none'
  // The fallback div will show automatically due to v-else
}

const formatDate = (dateString) => {
  if (!dateString) return 'N/A'
  return new Date(dateString).toLocaleDateString('vi-VN')
}

// View modal helpers
const showViewModal = ref(false)
const userToView = ref(null)

const openViewModal = (user) => {
  userToView.value = user
  showViewModal.value = true
}

// Edit modal helpers
const openEditModal = async (user) => {
  try {
    // Use existing profile data if available, otherwise load from server
    if (userProfiles.value[user.id]) {
      const profile = userProfiles.value[user.id]
      userToEdit.value = { ...user, ...profile }
      showEditModal.value = true
    } else {
      // Only load from server if profile doesn't exist
      const resp = await getProfileByAccountId(user.id)
      const profile = (resp && resp.result) ? resp.result : {}
      userToEdit.value = { ...user, ...profile }
      showEditModal.value = true
    }
  } catch (e) {
    console.error('Load profile failed:', e)
    showErrorNotification('Lỗi', 'Không thể tải hồ sơ người dùng.')
  }
}

const closeEditModal = () => {
  showEditModal.value = false
  userToEdit.value = null
}

const handleViewToEdit = (user) => {
  showViewModal.value = false
  openEditModal(user)
}

const handleAvatarUpdated = (data) => {
  console.log('handleAvatarUpdated called with:', data)
  
  // Update avatar URL in userProfiles (which is used for display)
  if (userProfiles.value[data.id]) {
    console.log('Found user profile, current avatarUrl:', userProfiles.value[data.id].avatarUrl)
    userProfiles.value[data.id] = {
      ...userProfiles.value[data.id],
      avatarUrl: data.avatarUrl,
    }
    console.log('Updated user profile avatarUrl to:', data.avatarUrl)
  } else {
    console.warn('User profile not found for id:', data.id)
  }
  
  // Also update in users list for consistency
  const index = users.value.findIndex(u => u.id === data.id)
  if (index !== -1) {
    console.log('Found user at index:', index, 'Current avatarUrl:', users.value[index].avatarUrl)
    users.value[index] = {
      ...users.value[index],
      avatarUrl: data.avatarUrl,
    }
    console.log('Updated user avatarUrl to:', data.avatarUrl)
  } else {
    console.warn('User not found in list with id:', data.id)
  }
  
  console.log('Avatar updated immediately:', data)
  console.log('Current users list after update:', users.value)
  console.log('Current userProfiles after update:', userProfiles.value)
}

const handleReloadProfile = async (userId) => {
  console.log('Reloading profile for user:', userId)
  try {
    // Force reload user profile from server (bypass cache)
    loadingProfiles.value[userId] = true
    const response = await getProfileByAccountId(userId)
    
    if (response.code === 0 && response.result) {
      // Only update avatarUrl, preserve other user information
      if (userProfiles.value[userId]) {
        userProfiles.value[userId] = {
          ...userProfiles.value[userId],
          avatarUrl: response.result.avatarUrl
        }
      } else {
        userProfiles.value[userId] = response.result
      }
      console.log('Profile reloaded successfully:', response.result)
      
      // Ensure user information is preserved
      const user = users.value.find(u => u.id === userId)
      if (user && userProfiles.value[userId]) {
        userProfiles.value[userId] = {
          ...userProfiles.value[userId],
          id: user.id,
          email: user.email,
          displayName: user.displayName,
          emailVerified: user.emailVerified,
          createdAt: user.createdAt
        }
      }
    }
  } catch (error) {
    console.error('Failed to reload profile:', error)
  } finally {
    loadingProfiles.value[userId] = false
  }
}

const handleSaveEdit = async (updated) => {
  // TODO: integrate update API when available.
  // For now, update local list and show success toast.
  try {
    const index = users.value.findIndex(u => u.id === updated.id)
    if (index !== -1) {
      // Preserve all existing properties and only update the changed ones
      users.value[index] = {
        ...users.value[index], // Keep all existing properties including computed ones
        email: updated.email,
        emailVerified: updated.emailVerified,
        username: updated.username || updated.displayName,
        avatarUrl: updated.avatarUrl,
        // Preserve createdAt and other important properties
        createdAt: users.value[index].createdAt,
        displayName: updated.username || updated.displayName,
      }
    }
    
    // Also update userProfiles to keep data consistent
    if (userProfiles.value[updated.id]) {
      userProfiles.value[updated.id] = {
        ...userProfiles.value[updated.id],
        email: updated.email,
        emailVerified: updated.emailVerified,
        displayName: updated.username || updated.displayName,
        avatarUrl: updated.avatarUrl,
        username: updated.username || updated.displayName,
        // Preserve createdAt
        createdAt: userProfiles.value[updated.id].createdAt,
      }
    }
    
    notificationData.value = {
      type: 'success',
      title: 'Lưu thành công',
      message: 'Thông tin người dùng đã được cập nhật.'
    }
    showNotification.value = true
    closeEditModal()
  } catch (e) {
    showErrorNotification('Lưu thất bại', 'Không thể cập nhật người dùng.')
  }
}

// Delete confirm modal helpers
const openDeleteConfirm = (user) => {
  userToDelete.value = user
  showDeleteModal.value = true
}

const closeDeleteModal = () => {
  showDeleteModal.value = false
  userToDelete.value = null
}

const confirmDelete = async () => {
  if (!userToDelete.value) return
  const user = userToDelete.value
  try {
    isLoading.value = true
    await deleteUser(user.id)
    notificationData.value = {
      type: 'success',
      title: 'Xóa thành công',
      message: `Đã xóa người dùng \"${user.displayName}\"`
    }
    showNotification.value = true
    closeDeleteModal()

    // Reload current page; if current page becomes empty and not first page, go back one page
    let apiPageNum = currentPage.value - 1
    const request = new GetAllUsersRequest(searchQuery.value, apiPageNum, pageSize.value)
    await loadUsers(request, true) // Save state after delete

    if (users.value.length === 0 && currentPage.value > 1) {
      apiPageNum = currentPage.value - 2
      const prevReq = new GetAllUsersRequest(searchQuery.value, apiPageNum, pageSize.value)
      await loadUsers(prevReq, true) // Save state after page change
    }
  } catch (error) {
    console.error('Delete user failed:', error)
    showErrorNotification('Xóa thất bại', 'Không thể xóa người dùng. Vui lòng thử lại.')
  } finally {
    isLoading.value = false
  }
}

// Add user modal functions
const openAddUserModal = () => {
  showAddUserModal.value = true
}

const closeAddUserModal = () => {
  showAddUserModal.value = false
}

const handleUserCreated = async (userData) => {
  // Reload users list to show the new user
  const apiPageNum = currentPage.value - 1
  const request = new GetAllUsersRequest(searchQuery.value, apiPageNum, pageSize.value)
  await loadUsers(request, true)
  
  notificationData.value = {
    type: 'success',
    title: 'Tạo thành công',
    message: `Đã tạo người dùng "${userData.username}"`
  }
  showNotification.value = true
}

// Watch for view mode changes and save to localStorage
watch(viewMode, (newMode) => {
  try {
    localStorage.setItem(STORAGE_KEYS.VIEW_MODE, newMode)
  } catch (error) {
    console.warn('Could not save view mode to localStorage:', error)
  }
})

// Load initial data
onMounted(() => {
  // Ensure we're on the users tab
  adminStore.setActiveTab('users')
  
  // Load saved state first
  loadState()
  
  // Then load users with the restored state
  const apiPageNum = currentPage.value - 1 // Convert 1-based to 0-based
  const request = new GetAllUsersRequest(searchQuery.value, apiPageNum, pageSize.value)
  loadUsers(request, true) // Save state after initial load
})
</script>
