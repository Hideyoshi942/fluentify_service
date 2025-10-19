<template>
  <div class="space-y-6">
    <!-- Header Section -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Quản lý bài kiểm tra</h1>
          <p class="text-gray-600 mt-1">Quản lý và theo dõi các bài kiểm tra trình độ của người dùng</p>
        </div>
        <button @click="openCreateModal" class="bg-teal-600 text-white px-4 py-2 rounded-lg hover:bg-teal-700 transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
          </svg>
          Tạo bài kiểm tra mới
        </button>
      </div>
    </div>

    <!-- Summary -->
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
      <div class="bg-white rounded-lg shadow-sm p-6">
        <div class="flex items-center">
          <div class="p-3 rounded-full bg-blue-100">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4M7.835 4.697a3.42 3.42 0 001.946-.806 3.42 3.42 0 014.438 0 3.42 3.42 0 001.946.806 3.42 3.42 0 013.138 3.138 3.42 3.42 0 00.806 1.946 3.42 3.42 0 010 4.438 3.42 3.42 0 00-.806 1.946 3.42 3.42 0 01-3.138 3.138 3.42 3.42 0 00-1.946.806 3.42 3.42 0 01-4.438 0 3.42 3.42 0 00-1.946-.806 3.42 3.42 0 01-3.138-3.138 3.42 3.42 0 00-.806-1.946 3.42 3.42 0 010-4.438 3.42 3.42 0 00.806-1.946 3.42 3.42 0 013.138-3.138z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng số bài kiểm tra</p>
            <p class="text-2xl font-bold text-gray-900">{{ totalItems }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Filters and View Toggle -->
    <div class="bg-white rounded-lg shadow-sm p-6">
      <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div class="flex flex-col sm:flex-row gap-4">
          <!-- Search -->
          <div class="relative">
            <svg class="absolute left-3 top-1/2 transform -translate-y-1/2 w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
            </svg>
            <input
              v-model="searchQuery"
              type="text"
              placeholder="Tìm kiếm bài kiểm tra..."
              class="pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent"
            />
          </div>
        </div>

        <!-- View Toggle -->
        <div class="flex items-center space-x-2">
          <span class="text-sm text-gray-600">Chế độ hiển thị:</span>
          <div class="flex border border-gray-300 rounded-lg overflow-hidden">
            <button
              @click="viewMode = 'grid'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'grid' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z" />
              </svg>
            </button>
            <button
              @click="viewMode = 'list'"
              :class="[
                'px-3 py-2 text-sm font-medium transition-colors',
                viewMode === 'list' 
                  ? 'bg-teal-600 text-white' 
                  : 'bg-white text-gray-700 hover:bg-gray-50'
              ]"
            >
              <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16" />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Data (server-driven) -->
    <div class="bg-white rounded-lg shadow-sm overflow-hidden">
      <!-- Grid View -->
      <div v-if="viewMode==='grid'" class="p-6">
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <div v-for="row in items" :key="row.id" 
            @click="navigateToDetail(row.id)"
            class="border border-gray-200 rounded-lg p-4 hover:shadow-sm transition-shadow cursor-pointer hover:border-teal-300">
            <div class="flex items-start justify-between">
              <h3 class="text-base font-semibold text-gray-900 line-clamp-2">{{ row.title }}</h3>
              <span class="text-xs px-2 py-0.5 rounded-full bg-gray-100 text-gray-700 ml-2">{{ row.language }}</span>
              </div>
            <div class="mt-2 text-sm text-gray-600 line-clamp-3" v-if="row.description">{{ row.description }}</div>
            <div class="mt-3 grid grid-cols-2 gap-2 text-sm">
              <div class="bg-gray-50 rounded p-2">
                <div class="text-gray-500">Thời lượng</div>
                <div class="font-medium text-gray-900">{{ row.duration }} phút</div>
            </div>
              <div class="bg-gray-50 rounded p-2">
                <div class="text-gray-500">Loại</div>
                <div class="font-medium text-gray-900">{{ row.placementType }}</div>
              </div>
              <div class="bg-gray-50 rounded p-2">
                <div class="text-gray-500">Cấp độ</div>
                <div class="font-medium text-gray-900">{{ row.levelTag || 'NONE' }}</div>
              </div>
              <div class="bg-gray-50 rounded p-2">
                <div class="text-gray-500">Ngày tạo</div>
                <div class="font-medium text-gray-900">{{ formatDate(row.createdAt) }}</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- List View -->
      <div v-else class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none">
                STT
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('title')">
                Tiêu đề
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='title' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('duration')">
                Thời lượng (phút)
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='duration' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('levelTag')">
                Cấp độ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='levelTag' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('language')">
                Ngôn ngữ
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='language' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('placementType')">
                Loại kiểm tra
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='placementType' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('createdAt')">
                Ngày tạo
                <span class="ml-1 inline-flex align-middle">
                  <Icon v-if="sortBy!=='createdAt' || !sortDir" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                  <Icon v-else-if="sortDir==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  <Icon v-else-if="sortDir==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
              </span>
              </th>
              <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none">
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
              @click="navigateToDetail(row.id)"
              class="hover:bg-gray-50 cursor-pointer">
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ (page - 1) * size + idx + 1 }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ row.title }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ row.duration }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ row.levelTag }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ row.language }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">{{ row.placementType }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDate(row.createdAt) }}</td>
              <td class="px-6 py-4 whitespace-nowrap text-sm font-medium" @click.stop>
                <button @click="confirmDelete(row)" 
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

    <!-- Create Placement Test Modal -->
    <div v-if="showCreateModal" class="fixed inset-0 z-50 flex items-center justify-center">
      <div class="absolute inset-0 bg-black/40" @click="closeCreateModal"></div>
      <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg p-6">
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-semibold text-gray-900">Tạo bài kiểm tra mới</h3>
          <button @click="closeCreateModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
        </svg>
          </button>
        </div>

        <form @submit.prevent="handleCreateSubmit" class="space-y-4">
          <!-- Title -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề</label>
            <input v-model.trim="createForm.title" type="text" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Nhập tiêu đề" />
            <p v-if="errors.title" class="mt-1 text-sm text-red-600">{{ errors.title }}</p>
          </div>

          <!-- Description -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <textarea v-model.trim="createForm.description" rows="3" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Mô tả ngắn..." />
            <p v-if="errors.description" class="mt-1 text-sm text-red-600">{{ errors.description }}</p>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Duration -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thời lượng (phút)</label>
              <input v-model.number="createForm.duration" @input="normalizeDuration" type="number" min="1" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500" placeholder="Ví dụ: 30" />
              <p v-if="errors.duration" class="mt-1 text-sm text-red-600">{{ errors.duration }}</p>
      </div>

            <!-- LevelTag -->
                <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ</label>
              <div class="relative">
                <select v-model="createForm.levelTag" :disabled="!createForm.language || !createForm.placementType || createForm.placementType==='FIRST_TEST'" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 disabled:bg-gray-100 disabled:text-gray-400 appearance-none pr-10">
                <option disabled value="">{{ !createForm.language ? 'Chọn ngôn ngữ trước' : (!createForm.placementType ? 'Chọn loại kiểm tra trước' : (createForm.placementType==='FIRST_TEST' ? 'Không cần chọn với First Test' : 'Chọn cấp độ')) }}</option>
                <option v-for="opt in levelTagOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
              </div>
              <p v-if="errors.levelTag" class="mt-1 text-sm text-red-600">{{ errors.levelTag }}</p>
                </div>

            <!-- Language -->
            <div>
              <div class="relative">
                <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ</label>
              <select v-model="createForm.language" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 appearance-none pr-10">
                <option disabled value="">Chọn ngôn ngữ</option>
                <option v-for="opt in languageOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
                    </div>
                  </div>
              <p v-if="errors.language" class="mt-1 text-sm text-red-600">{{ errors.language }}</p>
            </div>

            <!-- PlacementType -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Loại kiểm tra</label>
              <div class="relative">
                <select v-model="createForm.placementType" :disabled="!createForm.language" class="w-full px-3 py-2 border rounded-md focus:outline-none focus:ring-2 focus:ring-teal-500 disabled:bg-gray-100 disabled:text-gray-400 appearance-none pr-10">
                <option disabled value="">{{ createForm.language ? 'Chọn loại' : 'Chọn ngôn ngữ trước' }}</option>
                <option v-for="opt in placementTypeOptions" :key="opt.value" :value="opt.value">{{ opt.label }}</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                <svg class="h-3 w-3 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
        </svg>
                  </div>
                </div>

              <p v-if="errors.placementType" class="mt-1 text-sm text-red-600">{{ errors.placementType }}</p>
                </div>
      </div>

          <div class="flex items-center justify-end gap-3 pt-2">
            <button type="button" @click="closeCreateModal" class="px-4 py-2 border rounded-md text-gray-700 hover:bg-gray-50">Huỷ</button>
            <button type="submit" class="px-4 py-2 rounded-md bg-teal-600 text-white hover:bg-teal-700">Tạo mới</button>
          </div>
        </form>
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
            <span class="font-medium text-gray-900">"{{ selectedItem?.title }}"</span>?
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
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '../../icons/Icon.vue'
import { getPlacementTestsAdmin, createPlacementTest, deletePlacementTest } from '../../../services/placementService'

const router = useRouter()

// Table state
const items = ref([])
const loading = ref(false)
const page = ref(1)
const size = ref(10)
const totalItems = ref(0)
const totalPages = computed(() => Math.max(1, Math.ceil(totalItems.value / size.value)))
const sortBy = ref('createdAt')
const sortDir = ref('desc')

// Filters (optional search input at header section already exists)
const viewMode = ref('list')
const searchQuery = ref('')
const statusFilter = ref('') // not used in API params for now

// Create modal state
const showCreateModal = ref(false)
const createForm = ref({
  title: '',
  description: '',
    duration: 30,
  levelTag: 'NONE',
  language: '',
  placementType: ''
})
const errors = ref({})

// Delete modal state
const showDeleteModal = ref(false)
const isDeleting = ref(false)
const selectedItem = ref(null)

const languageOptions = [
  { value: 'ENGLISH', label: 'Tiếng Anh' },
  { value: 'JAPANESE', label: 'Tiếng Nhật' }
]

// Dynamic placement type options based on language
const placementTypeOptions = computed(() => {
  const lang = createForm.value.language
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
const levelTagOptions = computed(() => {
  const lang = createForm.value.language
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

const openCreateModal = () => {
  resetCreateForm()
  showCreateModal.value = true
}
const closeCreateModal = () => {
  showCreateModal.value = false
}
const resetCreateForm = () => {
  createForm.value = {
    title: '',
    description: '',
    duration: 30,
    levelTag: 'NONE',
    language: '',
    placementType: ''
  }
  errors.value = {}
}

// When language changes, reset levelTag
watch(() => createForm.value.language, () => {
  createForm.value.levelTag = 'NONE'
  createForm.value.placementType = ''
})

// When placement type changes, reset levelTag (order: Language -> PlacementType -> LevelTag)
watch(() => createForm.value.placementType, () => {
  if (createForm.value.placementType === 'FIRST_TEST') {
    createForm.value.levelTag = 'NONE'
  } else if (createForm.value.levelTag && createForm.value.levelTag !== 'NONE' && !levelTagOptions.value.some(opt => opt.value === createForm.value.levelTag)) {
    createForm.value.levelTag = ''
  }
})

const normalizeDuration = () => {
  const n = Number(createForm.value.duration)
  if (Number.isNaN(n) || n < 1) {
    createForm.value.duration = 1
  } else {
    createForm.value.duration = Math.floor(n)
  }
}

const validateCreateForm = () => {
  const e = {}
  if (!createForm.value.title?.trim()) e.title = 'Vui lòng nhập tiêu đề.'
  const d = Number(createForm.value.duration)
  if (!Number.isFinite(d) || d < 1) e.duration = 'Thời lượng phải là số nguyên >= 1.'
  if (!createForm.value.language) {
    e.language = 'Vui lòng chọn ngôn ngữ.'
  }
  if (!createForm.value.placementType) {
    e.placementType = 'Vui lòng chọn loại kiểm tra.'
  }
  // LevelTag defaults to 'NONE' if not selected; only validate when provided and not 'NONE'
  if (createForm.value.placementType === 'FIRST_TEST') {
    createForm.value.levelTag = 'NONE'
  } else if (createForm.value.levelTag && createForm.value.levelTag !== 'NONE' && !levelTagOptions.value.some(opt => opt.value === createForm.value.levelTag)) {
    e.levelTag = 'Cấp độ không hợp lệ với ngôn ngữ đã chọn.'
  }
  if (!createForm.value.placementType) {
    e.placementType = 'Vui lòng chọn loại kiểm tra.'
  } else if (!placementTypeOptions.value.some(opt => opt.value === createForm.value.placementType)) {
    e.placementType = 'Loại kiểm tra không hợp lệ với ngôn ngữ đã chọn.'
  }
  errors.value = e
  return Object.keys(e).length === 0
}

const handleCreateSubmit = async () => {
  normalizeDuration()
  if (!validateCreateForm()) return
  // Map display values to backend acceptable enums if needed
  const payload = {
    title: createForm.value.title.trim(),
    description: createForm.value.description.trim(),
    duration: createForm.value.duration,
    levelTag: createForm.value.levelTag || 'NONE',
    language: createForm.value.language,
    placementType: createForm.value.placementType
  }
  try {
    await createPlacementTest(payload)
    showCreateModal.value = false
    page.value = 1
    await fetchData()
  } catch (e) {
    errors.value = { submit: 'Tạo bài kiểm tra thất bại. Vui lòng thử lại.' }
  }
}

const fetchData = async () => {
  loading.value = true
  try {
    const res = await getPlacementTestsAdmin({
      page: page.value - 1,
      size: size.value,
      sortBy: sortBy.value || undefined,
      sortDir: sortDir.value || undefined,
      search: searchQuery.value || undefined,
    })
    // Expecting a standard page response { items/content, totalElements/total, page, size }
    const content = res?.result?.content || res?.result?.items || res?.content || res?.items || []
    const total = res?.result?.totalElements || res?.result?.total || res?.totalElements || res?.total || content.length
    items.value = content
    totalItems.value = total
  } finally {
    loading.value = false
  }
}

const onSort = (field) => {
  if (sortBy.value !== field) {
    // none -> asc
    sortBy.value = field
    sortDir.value = 'asc'
  } else if (sortDir.value === 'asc') {
    // asc -> desc
    sortDir.value = 'desc'
  } else if (sortDir.value === 'desc') {
    // desc -> none
    sortBy.value = ''
    sortDir.value = ''
  } else {
    // none -> asc
    sortDir.value = 'asc'
  }
  page.value = 1
  fetchData()
}

const goToPage = (p) => {
  if (p < 1 || p > totalPages.value) return
  page.value = p
  fetchData()
}

const onSizeChange = () => {
  page.value = 1
  fetchData()
}

const formatDate = (dateString) => {
  if (!dateString) return '-'
  const date = new Date(dateString)
  return date.toLocaleDateString('vi-VN', {
    year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', minute: '2-digit'
  })
}

// Navigation methods
const navigateToDetail = (placementTestId) => {
  if (!placementTestId) return
  try {
    router.push({ name: 'AdminPlacementTestDetail', params: { id: placementTestId } })
  } catch (e) {
    console.warn('Failed to navigate to placement test detail:', placementTestId, e)
  }
}

// Delete methods
const confirmDelete = (item) => {
  selectedItem.value = item
  showDeleteModal.value = true
}

const closeDeleteModal = () => {
  showDeleteModal.value = false
  selectedItem.value = null
}

const handleDelete = async () => {
  if (!selectedItem.value) return
  
  isDeleting.value = true
  try {
    await deletePlacementTest(selectedItem.value.id)
    
    // Refresh data
    await fetchData()
    
    closeDeleteModal()
  } catch (err) {
    console.error('Error deleting placement test:', err)
    alert('Xóa bài kiểm tra thất bại. Vui lòng thử lại.')
  } finally {
    isDeleting.value = false
  }
}

onMounted(fetchData)

watch(searchQuery, () => {
  page.value = 1
  fetchData()
})

// Build pagination items (numbers + ellipsis)
const paginationItems = computed(() => {
  const pages = totalPages.value
  if (pages <= 0) return []
  if (pages <= 2) {
    return Array.from({ length: pages }, (_, i) => i + 1)
  }
  if (pages < 5) {
    return Array.from({ length: pages }, (_, i) => i + 1)
  }
  // pages >= 5: show < 1 2 3 ... pages > with current page context
  const current = page.value
  // If current near start
  if (current <= 3) {
    return [1, 2, 3, '...', pages]
  }
  // If current near end
  if (current >= pages - 2) {
    return [1, '...', pages - 2, pages - 1, pages]
  }
  // Middle
  return [1, '...', current, '...', pages]
})

// No helper needed now; icons are conditionally rendered per column
</script>

