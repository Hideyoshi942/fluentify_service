<template>
  <div class="space-y-8 py-6">
    <!-- Page Header -->
    <div class="flex justify-between items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900 mb-3">Quản lý khóa học</h1>
        <p class="text-gray-600">Tạo và quản lý các khóa học trong hệ thống</p>
      </div>
              <button @click="openCreateCourseModal" class="bg-teal-600 hover:bg-teal-700 text-white px-4 py-2 rounded-lg font-medium transition-colors">
        <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
        </svg>
        Tạo khóa học
      </button>
    </div>

    <!-- Loading State -->
    <div v-if="isLoading" class="flex justify-center items-center py-12">
      <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" viewBox="0 0 24 24">
        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
      </svg>
      <span class="ml-2 text-gray-600">Đang tải danh sách khóa học...</span>
    </div>

    <!-- Error State -->
    <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
      <svg class="mx-auto h-12 w-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.34 16.5c-.77.833.192 2.5 1.732 2.5z" />
      </svg>
      <h3 class="mt-2 text-sm font-medium text-red-800">Lỗi khi tải dữ liệu</h3>
      <p class="mt-1 text-sm text-red-700">{{ error }}</p>
      <button @click="fetchCourses" class="mt-4 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg text-sm font-medium">
        Thử lại
      </button>
    </div>

    <!-- Content -->
    <div v-else class="space-y-8">
      <!-- Stats Cards -->
      <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
        <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
          <div class="flex items-center">
            <div class="p-2 bg-blue-100 rounded-lg">
              <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
              </svg>
            </div>
            <div class="ml-4">
              <p class="text-sm font-medium text-gray-600 mb-1">Tổng khóa học</p>
              <p class="text-2xl font-bold text-gray-900">{{ totalElements }}</p>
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
              <p class="text-sm font-medium text-gray-600 mb-1">Đang hoạt động</p>
              <p class="text-2xl font-bold text-gray-900">{{ activeCoursesCount }}</p>
            </div>
          </div>
        </div>

        <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
          <div class="flex items-center">
            <div class="p-2 bg-yellow-100 rounded-lg">
              <svg class="w-6 h-6 text-yellow-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <div class="ml-4">
              <p class="text-sm font-medium text-gray-600 mb-1">Không hoạt động</p>
              <p class="text-2xl font-bold text-gray-900">{{ draftCoursesCount }}</p>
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
              <p class="text-sm font-medium text-gray-600 mb-1">Trang hiện tại</p>
              <p class="text-2xl font-bold text-gray-900">{{ (currentPage * pageSize) + 1 }}-{{ Math.min((currentPage + 1) * pageSize, totalElements) }}</p>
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
                placeholder="Tìm kiếm khóa học..."
                class="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              />
              <svg class="absolute left-3 top-2.5 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
              </svg>
            </div>
          </div>
          <div class="flex gap-2">
            <div class="relative">
              <select v-model="statusFilter" class="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả trạng thái</option>
                <option value="true">Đang hoạt động</option>
                <option value="false">Không hoạt động</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <div class="relative">
              <select v-model="themeFilter" class="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả chủ đề</option>
                <option v-for="category in categories" :key="category.theme" :value="category.theme">
                  {{ category.theme }} ({{ category.count }})
                </option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <div class="relative" ref="filterRef">
              <button @click="isFilterOpen = !isFilterOpen" class="inline-flex items-center gap-2 px-4 py-2 border border-gray-300 rounded-lg bg-white text-gray-700 hover:bg-gray-50 transition-colors focus:outline-none focus:ring-2 focus:ring-teal-500">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 4a1 1 0 011-1h16a1 1 0 011 1v2.586a1 1 0 01-.293.707l-6.414 6.414a1 1 0 00-.293.707V17l-4 4v-6.586a1 1 0 00-.293-.707L3.293 7.207A1 1 0 013 6.5V4z" />
                </svg>
                <span class="text-sm font-medium">Bộ lọc</span>
                <svg class="w-4 h-4 text-gray-500 ml-1" :class="{'rotate-180': isFilterOpen}" style="transition: transform 150ms" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7" />
                </svg>
              </button>

              <div v-if="isFilterOpen" class="absolute right-0 mt-2 w-64 bg-white border border-gray-200 rounded-lg shadow-lg z-10">
                <div class="p-3">
                  <p class="text-xs font-semibold text-gray-500 mb-2">Trạng thái</p>
                  <div class="grid grid-cols-2 gap-2 mb-3">
                    <button @click="setStatus('')" class="px-2 py-1.5 text-sm rounded border border-gray-300 hover:bg-gray-50" :class="{'bg-teal-50 border-teal-300 text-teal-700': statusFilter === ''}">Tất cả</button>
                    <button @click="setStatus('true')" class="px-2 py-1.5 text-sm rounded border border-gray-300 hover:bg-gray-50" :class="{'bg-teal-50 border-teal-300 text-teal-700': statusFilter === 'true'}">Hoạt động</button>
                    <button @click="setStatus('false')" class="px-2 py-1.5 text-sm rounded border border-gray-300 hover:bg-gray-50 col-span-2" :class="{'bg-teal-50 border-teal-300 text-teal-700': statusFilter === 'false'}">Không hoạt động</button>
                  </div>

                  <p class="text-xs font-semibold text-gray-500 mb-2">Chủ đề</p>
                  <div class="grid grid-cols-2 gap-2 mb-3">
                    <button @click="setTheme('')" class="px-2 py-1.5 text-sm rounded border border-gray-300 hover:bg-gray-50" :class="{'bg-teal-50 border-teal-300 text-teal-700': themeFilter === ''}">Tất cả</button>
                    <button 
                      v-for="category in categories" 
                      :key="category.theme"
                      @click="setTheme(category.theme)" 
                      class="px-2 py-1.5 text-sm rounded border border-gray-300 hover:bg-gray-50" 
                      :class="{'bg-teal-50 border-teal-300 text-teal-700': themeFilter === category.theme}"
                    >
                      {{ category.theme }} ({{ category.count }})
                    </button>
                  </div>

                  <div class="flex items-center justify-between">
                    <button @click="resetFilters" class="text-sm text-gray-600 hover:text-gray-900">Xóa bộ lọc</button>
                    <button @click="isFilterOpen = false" class="px-3 py-1.5 text-sm rounded bg-teal-600 text-white hover:bg-teal-700">Áp dụng</button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Courses Display -->
      <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
        <div class="px-6 py-4 border-b border-gray-200">
          <div class="flex items-center justify-between">
            <h2 class="text-lg font-semibold text-gray-900">Danh sách khóa học</h2>
            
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
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">
                  STT
                </th>
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('title')">
                  Khóa học
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='title' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('theme')">
                  Chủ đề
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='theme' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('level')">
                  Cấp độ
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='level' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('language')">
                  Ngôn ngữ
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='language' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('published')">
                  Trạng thái
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='published' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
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
              <tr v-for="(course, idx) in filteredCourses" :key="course.id" class="hover:bg-gray-50 cursor-pointer" @click="navigateToCourseEdit(course.id)">
                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900 text-center">
                  {{ (currentPage * pageSize) + idx + 1 }}
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                  <div class="flex items-center">
                    <div class="flex-shrink-0 h-12 w-12">
                      <img 
                        v-if="course.imageUrl" 
                        :src="course.imageUrl" 
                        :alt="course.title"
                        class="h-12 w-12 rounded-lg object-cover"
                        @error="handleImageError"
                      />
                      <div v-else class="h-12 w-12 rounded-lg bg-gradient-to-br from-teal-100 to-blue-100 flex items-center justify-center">
                        <svg class="w-6 h-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                        </svg>
                      </div>
                    </div>
                    <div class="ml-4">
                      <div class="text-sm font-medium text-gray-900">{{ course.title }}</div>
                      <div class="text-sm text-gray-500 truncate max-w-xs">{{ course.description || 'Không có mô tả' }}</div>
                    </div>
                  </div>
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">
                    {{ course.theme || 'Chưa phân loại' }}
                  </span>
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {{ course.level || 'Chưa xác định' }}
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                  {{ course.language || 'Chưa xác định' }}
                </td>
                <td class="px-6 py-4 whitespace-nowrap">
                  <span :class="[
                    'inline-flex items-center px-2 py-1 rounded-full text-xs font-medium',
                    course.published 
                      ? 'bg-green-100 text-green-800' 
                      : 'bg-yellow-100 text-yellow-800'
                  ]">
                    {{ course.published ? 'Hoạt động' : 'Không hoạt động' }}
                  </span>
                </td>
                <td class="px-6 py-4 whitespace-nowrap text-sm font-medium text-center">
                  <div class="flex space-x-2 justify-center">
                    <button @click.stop="onEditCourse(course.id)" class="text-teal-600 hover:text-teal-900">Chỉnh sửa</button>
                    <button @click.stop="openCourseDetail(course, false)" class="text-blue-600 hover:text-blue-900">Xem</button>
                    <button @click.stop="confirmDeleteCourse(course)" class="text-red-600 hover:text-red-900">Xóa</button>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
        
        <!-- Grid View -->
        <div v-else-if="viewMode === 'grid'" class="p-6">
          <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <div v-for="course in filteredCourses" :key="course.id" class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden hover:shadow-md transition-shadow h-96 flex flex-col cursor-pointer" @click="navigateToCourseEdit(course.id)">
              <!-- Course Image -->
              <div class="h-32 bg-gray-100 flex items-center justify-center overflow-hidden">
                <img 
                  v-if="course.imageUrl" 
                  :src="course.imageUrl" 
                  :alt="course.title"
                  class="w-full h-full object-cover"
                  @error="handleImageError"
                />
                <div v-else class="image-placeholder w-full h-full bg-gradient-to-br from-teal-100 to-blue-100 flex items-center justify-center">
                  <svg class="w-12 h-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                </div>
              </div>

              <!-- Course Content -->
              <div class="p-4 flex-1 flex flex-col">
                <!-- Header with Title and Status -->
                <div class="flex items-start justify-between mb-3">
                  <h3 class="text-base font-semibold text-gray-900 line-clamp-2 flex-1 mr-2">{{ course.title }}</h3>
                  <span :class="[
                    'inline-flex items-center px-2 py-1 rounded-full text-xs font-medium whitespace-nowrap flex-shrink-0',
                    course.published 
                      ? 'bg-green-100 text-green-800' 
                      : 'bg-yellow-100 text-yellow-800'
                  ]">
                    {{ course.published ? 'Hoạt động' : 'Không hoạt động' }}
                  </span>
                </div>

                <!-- Description -->
                <p class="text-sm text-gray-600 mb-4 line-clamp-3 flex-1">{{ course.description || 'Không có mô tả' }}</p>

                <!-- Course Metadata -->
                <div class="flex items-center justify-between text-xs text-gray-500 mb-4">
                  <div class="flex items-center">
                    <svg class="w-3 h-3 mr-1 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 7h.01M7 3h5c.512 0 1.024.195 1.414.586l7 7a2 2 0 010 2.828l-7 7a2 2 0 01-2.828 0l-7-7A1.994 1.994 0 013 12V7a4 4 0 014-4z" />
                    </svg>
                    <span class="truncate max-w-16">{{ course.theme || 'Chưa phân loại' }}</span>
                  </div>
                  <div class="flex items-center">
                    <svg class="w-3 h-3 mr-1 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
                    </svg>
                    <span class="truncate max-w-16">{{ course.level || 'Chưa xác định' }}</span>
                  </div>
                  <div class="flex items-center">
                    <svg class="w-3 h-3 mr-1 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 5a2 2 0 012-2h3.28a1 1 0 01.948.684l1.498 4.493a1 1 0 01-.502 1.21l-2.257 1.13a11.042 11.042 0 005.516 5.516l1.13-2.257a1 1 0 011.21-.502l4.493 1.498a1 1 0 01.684.949V19a2 2 0 01-2 2h-1C9.716 21 3 14.284 3 6V5z" />
                    </svg>
                    <span class="truncate max-w-16">{{ course.language || 'Chưa xác định' }}</span>
                  </div>
                </div>

                <!-- Action Buttons -->
                <div class="mt-auto pt-3 border-t border-gray-100">
                  <div class="flex items-center justify-between">
                    <div class="flex space-x-2">
                      <button @click.stop="onEditCourse(course.id)" class="text-teal-600 hover:text-teal-900 text-xs font-medium px-2 py-1 rounded hover:bg-teal-50">Chỉnh sửa</button>
                      <button @click.stop="openCourseDetail(course, false)" class="text-blue-600 hover:text-blue-900 text-xs font-medium px-2 py-1 rounded hover:bg-blue-50">Xem</button>
                    </div>
                    <div class="flex space-x-2">
                      <!-- Publish/Unpublish Switch -->
                      <div class="flex items-center">
                        <button 
                          @click.stop="toggleCourseStatus(course)"
                          :disabled="course.isUpdating"
                          class="relative inline-flex h-5 w-10 items-center rounded-full transition-colors focus:outline-none focus:ring-2 focus:ring-teal-500 focus:ring-offset-2 disabled:opacity-50 disabled:cursor-not-allowed"
                          :class="course.published ? 'bg-teal-600' : 'bg-gray-200'"
                        >
                          <span 
                            class="inline-block h-4 w-4 transform rounded-full bg-white transition-transform"
                            :class="course.published ? 'translate-x-5' : 'translate-x-1'"
                          ></span>
                        </button>
                        <span class="ml-2 text-xs text-gray-500">
                          {{ course.published ? 'Hoạt động' : 'Không hoạt động' }}
                        </span>
                      </div>
                      
                      <button @click.stop="confirmDeleteCourse(course)" class="text-red-600 hover:text-red-900 text-xs font-medium px-2 py-1 rounded hover:bg-red-50">Xóa</button>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Empty State -->
      <div v-if="filteredCourses.length === 0 && !isLoading" class="text-center py-16">
        <svg class="mx-auto h-16 w-16 text-gray-400 mb-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
        </svg>
        <h3 class="text-lg font-medium text-gray-900 mb-2">Không tìm thấy khóa học</h3>
        <p class="text-gray-500">Thử thay đổi bộ lọc hoặc tìm kiếm khác.</p>
      </div>

      <!-- Pagination -->
      <div v-if="filteredCourses.length > 0" class="bg-white px-6 py-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center justify-between">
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
            <button @click="goToPage(currentPage-1)" :disabled="currentPage<=0" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang trước">
              <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
                <path fill-rule="evenodd" d="M12.78 4.22a.75.75 0 010 1.06L8.06 10l4.72 4.72a.75.75 0 11-1.06 1.06l-5.25-5.25a.75.75 0 010-1.06l5.25-5.25a.75.75 0 011.06 0z" clip-rule="evenodd" />
              </svg>
            </button>
            <template v-for="it in paginationItems" :key="`p-${it}-${currentPage}-${totalPages}`">
              <button v-if="it !== '...'" @click="goToPage(it)" :disabled="it === currentPage || totalPages <= 1" :class="['h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center text-sm', it === currentPage ? 'bg-teal-600 text-white border-teal-600' : 'hover:bg-gray-50', (it === currentPage || totalPages <= 1) ? 'disabled:opacity-50' : '']">{{ it + 1 }}</button>
              <span v-else class="h-8 min-w-[2.25rem] px-2 border border-transparent rounded flex items-center justify-center text-sm text-gray-400">...</span>
            </template>
            <button @click="goToPage(currentPage+1)" :disabled="currentPage>=totalPages-1 || totalPages<=1" class="h-8 min-w-[2.25rem] px-2 border rounded flex items-center justify-center disabled:opacity-50" aria-label="Trang sau">
              <svg class="w-4 h-4" viewBox="0 0 20 20" fill="currentColor" aria-hidden="true">
                <path fill-rule="evenodd" d="M7.22 15.78a.75.75 0 010-1.06L11.94 10 7.22 5.28a.75.75 0 111.06-1.06l5.25 5.25a.75.75 0 010 1.06l-5.25 5.25a.75.75 0 01-1.06 0z" clip-rule="evenodd" />
              </svg>
            </button>
          </div>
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
          <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa khóa học</h3>
        </div>
      </div>
      
      <div class="mb-6">
        <p class="text-sm text-gray-600">
          Bạn có chắc chắn muốn xóa khóa học 
          <span class="font-semibold text-gray-900">"{{ courseToDelete?.title }}"</span>?
        </p>
        <p class="text-sm text-red-600 mt-2">
          Hành động này không thể hoàn tác. Tất cả dữ liệu liên quan đến khóa học sẽ bị xóa vĩnh viễn.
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
          @click="handleDeleteCourse" 
          :disabled="isDeleting"
          class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
        >
          <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          {{ isDeleting ? 'Đang xóa...' : 'Xóa khóa học' }}
        </button>
      </div>
    </div>
  </div>

  <!-- Course Detail Modal -->
  <CourseDetailModal 
    :show="showCourseDetailModal"
    :course="selectedCourse"
    @close="closeCourseDetail"
    @save="saveCourseChanges"
    @edit="onEditCourse"
  />

  <!-- Create Course Modal -->
  <CreateCourseModal 
    :show="showCreateCourseModal"
    @close="closeCreateCourseModal"
    @created="handleCourseCreated"
  />
</template>

<script setup>
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue'
import { getAllCourses, getAdminCategories, deleteCourse, publishCourse, unpublishCourse } from '../../../services/courseService'
import { CoursePageResponse, AdminCategoryListResponse } from '../../../dto/responses/course/courseResponse'
import NotificationToast from '../../NotificationToast.vue'
import CourseDetailModal from '../modals/CourseDetailModal.vue'
import CreateCourseModal from '../modals/CreateCourseModal.vue'
import Icon from '../../icons/Icon.vue'
import { useRouter, useRoute } from 'vue-router'
import { useAdminStore } from '../../../stores/adminStore'

const searchQuery = ref('')
const statusFilter = ref('')
const themeFilter = ref('')
const isFilterOpen = ref(false)
const filterRef = ref(null)

// Data state
const courses = ref([])
const categories = ref([])
const isLoading = ref(false)
const error = ref(null)

// Delete confirmation state
const showDeleteModal = ref(false)
const courseToDelete = ref(null)
const isDeleting = ref(false)

// Course detail modal state
const showCourseDetailModal = ref(false)
const selectedCourse = ref(null)
const router = useRouter()
const route = useRoute()

// Create course modal state
const showCreateCourseModal = ref(false)
const adminStore = useAdminStore()

// Pagination state
const currentPage = ref(0)
const pageSize = ref(10)
const totalElements = ref(0)
const totalPages = ref(0)
const viewMode = ref('list') // 'list' or 'grid'

// Sorting state
const sort = ref('createdAt')
const direction = ref('desc')

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Fetch courses from API
const fetchCourses = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    const response = await getAllCourses()
    
    if (response.code === 0 && response.result) {
      const coursePage = new CoursePageResponse(response.result)
      courses.value = coursePage.content
      totalElements.value = coursePage.totalElements
      totalPages.value = coursePage.totalPages
      pageSize.value = coursePage.size
      currentPage.value = coursePage.number
      console.log('Courses loaded:', courses.value)
      console.log('Pagination info:', {
        totalElements: totalElements.value,
        totalPages: totalPages.value,
        pageSize: pageSize.value,
        currentPage: currentPage.value
      })
    } else {
      throw new Error(response.message || 'Không thể tải danh sách khóa học')
    }
  } catch (err) {
    console.error('Error fetching courses:', err)
    error.value = err.message || 'Có lỗi xảy ra khi tải danh sách khóa học'
  } finally {
    isLoading.value = false
  }
}

// Fetch categories from API
const fetchCategories = async () => {
  try {
    const response = await getAdminCategories()
    
    if (response.code === 0 && response.result) {
      const categoryList = new AdminCategoryListResponse(response.result)
      categories.value = categoryList.categories
      console.log('Categories loaded:', categories.value)
    } else {
      console.warn('Could not load categories, using fallback options')
      // Fallback to hardcoded options if API fails
      categories.value = [
        { theme: 'Grammar', count: 0 },
        { theme: 'Vocabulary', count: 0 },
        { theme: 'Listening', count: 0 },
        { theme: 'Speaking', count: 0 },
        { theme: 'Reading', count: 0 },
        { theme: 'Writing', count: 0 }
      ]
    }
  } catch (err) {
    console.error('Error fetching categories:', err)
    // Fallback to hardcoded options if API fails
    categories.value = [
      { theme: 'Grammar', count: 0 },
      { theme: 'Vocabulary', count: 0 },
      { theme: 'Listening', count: 0 },
      { theme: 'Speaking', count: 0 },
      { theme: 'Reading', count: 0 },
      { theme: 'Writing', count: 0 }
    ]
  }
}

// Pagination functions
const goToPage = (page) => {
  if (page >= 0 && page < totalPages.value) {
    currentPage.value = page
    // TODO: Implement API call for specific page
    console.log('Going to page:', page)
  }
}

// Handle image error
const handleImageError = (event) => {
  // Replace broken image with placeholder
  event.target.style.display = 'none'
  const placeholder = event.target.parentElement.querySelector('.image-placeholder')
  if (placeholder) {
    placeholder.style.display = 'flex'
  }
}

// Delete course functions
const confirmDeleteCourse = (course) => {
  courseToDelete.value = course
  showDeleteModal.value = true
}

const handleDeleteCourse = async () => {
  if (!courseToDelete.value) return
  
  try {
    isDeleting.value = true
    
    const response = await deleteCourse(courseToDelete.value.id)
    
    if (response.code === 0) {
      // Remove course from local state
      const index = courses.value.findIndex(c => c.id === courseToDelete.value.id)
      if (index > -1) {
        courses.value.splice(index, 1)
        totalElements.value--
      }
      
      // Show success notification
      notificationData.value = {
        type: 'success',
        title: 'Xóa khóa học thành công',
        message: `Khóa học "${courseToDelete.value.title}" đã được xóa.`
      }
      showNotification.value = true
      
      // Close modal
      showDeleteModal.value = false
      courseToDelete.value = null
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa khóa học')
    }
  } catch (err) {
    console.error('Error deleting course:', err)
    
    // Show error notification
    notificationData.value = {
      type: 'error',
      title: 'Lỗi xóa khóa học',
      message: err.message || 'Có lỗi xảy ra khi xóa khóa học'
    }
    showNotification.value = true
  } finally {
    isDeleting.value = false
  }
}

const cancelDelete = () => {
  showDeleteModal.value = false
  courseToDelete.value = null
}

// Course detail modal functions
const openCourseDetail = async (course, isEditMode = false) => {
  try {
    // Fetch full course details including sections, lessons, exercises
    const courseWithDetails = await fetchCourseDetails(course.id)
    selectedCourse.value = courseWithDetails
    selectedCourse.value.isEditMode = isEditMode // Add edit mode flag
    showCourseDetailModal.value = true
  } catch (error) {
    console.error('Error fetching course details:', error)
    // Fallback to basic course info
    selectedCourse.value = course
    selectedCourse.value.isEditMode = isEditMode // Add edit mode flag
    showCourseDetailModal.value = true
  }
}

const closeCourseDetail = () => {
  showCourseDetailModal.value = false
  selectedCourse.value = null
}

const onEditCourse = (courseId) => {
  showCourseDetailModal.value = false
  selectedCourse.value = null
  router.push({ 
    name: 'AdminCourseEdit', 
    params: { id: courseId },
    query: { edit: '1' }
  })
}

const navigateToCourseEdit = (courseId) => {
  router.push({ 
    name: 'AdminCourseEdit', 
    params: { id: courseId }
  })
}

const saveCourseChanges = async (updatedCourse) => {
  try {
    console.log('Course changes saved, refreshing course list...')
    
    // Show success notification
    notificationData.value = {
      type: 'success',
      title: 'Lưu thành công',
      message: 'Thông tin khóa học đã được cập nhật.'
    }
    showNotification.value = true
    
    // Refresh course list để hiển thị dữ liệu mới
    await fetchCourses()
    
  } catch (error) {
    console.error('Error handling course save:', error)
    
    // Show error notification
    notificationData.value = {
      type: 'error',
      title: 'Lỗi xử lý',
      message: 'Có lỗi xảy ra khi xử lý thay đổi khóa học.'
    }
    showNotification.value = true
  }
}

// Mock function to fetch course details (replace with actual API call)
const fetchCourseDetails = async (courseId) => {
  // Simulate API call delay
  await new Promise(resolve => setTimeout(resolve, 500))
  
  // Mock data structure
  return {
    ...courses.value.find(c => c.id === courseId),
    sections: [
      {
        id: 'section-1',
        title: 'Chương 1: Giới thiệu',
        description: 'Chương mở đầu về khóa học',
        order: 1,
        lessons: [
          {
            id: 'lesson-1',
            title: 'Bài 1: Tổng quan',
            content: 'Nội dung bài học đầu tiên...',
            order: 1,
            exercises: [
              {
                id: 'exercise-1',
                title: 'Bài tập 1',
                description: 'Mô tả bài tập',
                type: 'MULTIPLE_CHOICE',
                questions: [
                  {
                    id: 'question-1',
                    content: 'Câu hỏi 1?',
                    answers: [
                      { id: 'answer-1', content: 'Đáp án A', isCorrect: true },
                      { id: 'answer-2', content: 'Đáp án B', isCorrect: false },
                      { id: 'answer-3', content: 'Đáp án C', isCorrect: false }
                    ]
                  }
                ]
              }
            ]
          }
        ]
      }
    ]
  }
}

// Toggle course publish status
const toggleCourseStatus = async (course) => {
  if (course.isUpdating) return // Prevent multiple clicks
  
  try {
    // Add updating state to course
    course.isUpdating = true
    
    let response
    if (course.published) {
      // Unpublish course
      response = await unpublishCourse(course.id)
    } else {
      // Publish course
      response = await publishCourse(course.id)
    }
    
    if (response.code === 0) {
      // Toggle the published status
      course.published = !course.published
      
      // Show success notification
      notificationData.value = {
        type: 'success',
        title: course.published ? 'Xuất bản thành công' : 'Tạm dừng thành công',
        message: course.published 
          ? `Khóa học "${course.title}" đã được xuất bản.` 
          : `Khóa học "${course.title}" đã được tạm dừng.`
      }
      showNotification.value = true
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật trạng thái khóa học')
    }
    
  } catch (error) {
    console.error('Error toggling course status:', error)
    
    // Show error notification
    notificationData.value = {
      type: 'error',
      title: 'Lỗi cập nhật trạng thái',
      message: error.message || 'Có lỗi xảy ra khi cập nhật trạng thái khóa học.'
    }
    showNotification.value = true
  } finally {
    course.isUpdating = false
  }
}

// Computed properties for pagination
const paginationItems = computed(() => {
  const items = []
  const current = currentPage.value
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

// Size change functionality
const onSizeChange = () => {
  currentPage.value = 0
  // TODO: Implement API call with new page size
  console.log('Page size changed to:', pageSize.value)
}

// Sorting functionality
const onSort = (field) => {
  if (sort.value === field) {
    direction.value = direction.value === 'asc' ? 'desc' : 'asc'
  } else {
    sort.value = field
    direction.value = 'asc'
  }
  currentPage.value = 0
  // TODO: Implement API call with sorting
  console.log('Sorting by:', field, direction.value)
}

const showFeatureNotification = (feature) => {
  const notifications = {
    'add-course': {
      type: 'info',
      title: 'Tạo khóa học mới',
      message: 'Form tạo khóa học sẽ được mở trong cửa sổ popup.'
    },
    'edit-course': {
      type: 'info',
      title: 'Chỉnh sửa khóa học',
      message: 'Form chỉnh sửa khóa học sẽ được mở.'
    },
    'view-course': {
      type: 'info',
      title: 'Xem khóa học',
      message: 'Trang xem chi tiết khóa học sẽ được mở.'
    },
    'publish-course': {
      type: 'success',
      title: 'Xuất bản khóa học',
      message: 'Khóa học đã được xuất bản thành công!'
    },
    'pause-course': {
      type: 'warning',
      title: 'Tạm dừng khóa học',
      message: 'Khóa học đã được tạm dừng. Học viên sẽ không thể truy cập.'
    },
    'delete-course': {
      type: 'warning',
      title: 'Xóa khóa học',
      message: 'Bạn có chắc chắn muốn xóa khóa học này? Hành động này không thể hoàn tác.'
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

const closeNotification = () => {
  showNotification.value = false
}

const filteredCourses = computed(() => {
  let filtered = courses.value

  if (searchQuery.value) {
    filtered = filtered.filter(course => 
      course.title.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      course.description.toLowerCase().includes(searchQuery.value.toLowerCase())
    )
  }

  if (statusFilter.value !== '') {
    filtered = filtered.filter(course => course.published.toString() === statusFilter.value)
  }

  if (themeFilter.value) {
    filtered = filtered.filter(course => course.theme === themeFilter.value)
  }

  // Apply sorting
  if (sort.value && direction.value) {
    filtered = [...filtered].sort((a, b) => {
      let aValue = a[sort.value]
      let bValue = b[sort.value]

      // Handle different data types
      if (typeof aValue === 'string') {
        aValue = aValue.toLowerCase()
        bValue = bValue.toLowerCase()
      }

      if (aValue < bValue) {
        return direction.value === 'asc' ? -1 : 1
      }
      if (aValue > bValue) {
        return direction.value === 'asc' ? 1 : -1
      }
      return 0
    })
  }

  return filtered
})

const activeCoursesCount = computed(() => {
  return courses.value.filter(course => course.published).length
})

const draftCoursesCount = computed(() => {
  return courses.value.filter(course => !course.published).length
})

const setStatus = (value) => {
  statusFilter.value = value
}

const setTheme = (value) => {
  themeFilter.value = value
}

const resetFilters = () => {
  statusFilter.value = ''
  themeFilter.value = ''
}

// click outside to close
const handleClickOutside = (event) => {
  if (!filterRef.value) return
  if (!filterRef.value.contains(event.target)) {
    isFilterOpen.value = false
  }
}

// Create course modal functions
const openCreateCourseModal = () => {
  showCreateCourseModal.value = true
}

const closeCreateCourseModal = () => {
  showCreateCourseModal.value = false
}

const handleCourseCreated = async (newCourse) => {
  try {
    // Show success notification
    notificationData.value = {
      type: 'success',
      title: 'Tạo khóa học thành công',
      message: `Khóa học "${newCourse.title}" đã được tạo thành công.`
    }
    showNotification.value = true
    
    // Refresh course list
    await fetchCourses()
    
  } catch (error) {
    console.error('Error handling course creation:', error)
    
    // Show error notification
    notificationData.value = {
      type: 'error',
      title: 'Lỗi tạo khóa học',
      message: 'Có lỗi xảy ra khi tạo khóa học.'
    }
    showNotification.value = true
  }
}

onMounted(() => {
  fetchCourses()
  fetchCategories() // Fetch categories on mount
  document.addEventListener('click', handleClickOutside)
  // If navigated with ?create=1, open modal on mount
  if (route.query.create === '1') {
    openCreateCourseModal()
    // Clean query to avoid reopening on refresh
    router.replace({ path: route.path, query: { ...route.query, create: undefined } })
  }
})

onBeforeUnmount(() => {
  document.removeEventListener('click', handleClickOutside)
})

// Open modal if requested from other tabs
watch(adminStore.shouldOpenCreateCourseModal, (val) => {
  if (val) {
    openCreateCourseModal()
    adminStore.consumeOpenCreateCourseRequest()
  }
}, { immediate: true })
</script>
