<template>
  <div class="space-y-6">
    <!-- Page Header -->
    <div class="flex justify-between items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Theo dõi hoạt động & Nhật ký hệ thống</h1>
        <p class="text-gray-600">Theo dõi hoạt động người dùng và nhật ký hệ thống</p>
      </div>
      <div class="flex space-x-2">
        <button @click="onExport" class="px-4 py-2 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg transition-colors">
          <svg class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 10v6m0 0l-3-3m3 3l3-3m2 8H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
          </svg>
          Xuất báo cáo
        </button>
        <button @click="onRefresh" :disabled="isRefreshing" class="px-4 py-2 bg-teal-600 hover:bg-teal-700 text-white rounded-lg transition-colors disabled:opacity-60 disabled:cursor-not-allowed">
          <svg v-if="isRefreshing" class="w-5 h-5 inline mr-2 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
          </svg>
          <svg v-else class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
          </svg>
          {{ isRefreshing ? 'Đang làm mới...' : 'Làm mới' }}
        </button>
      </div>
    </div>

    <!-- Stats Cards -->
    <div class="grid grid-cols-1 md:grid-cols-4 gap-6">
      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-blue-100 rounded-lg">
            <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 17v-2a2 2 0 012-2h2a2 2 0 012 2v2m-6 4h6a2 2 0 002-2v-6a2 2 0 00-2-2h-1l-1-2h-4l-1 2H9a2 2 0 00-2 2v6a2 2 0 002 2z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Tổng thông báo</p>
            <p class="text-2xl font-bold text-gray-900">{{ totalCount }}</p>
          </div>
        </div>
      </div>

      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-red-100 rounded-lg">
            <svg class="w-6 h-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">Ưu tiên cao</p>
            <p class="text-2xl font-bold text-gray-900">{{ highCount }}</p>
          </div>
        </div>
      </div>

      <div class="bg-white p-6 rounded-lg shadow-sm border border-gray-200">
        <div class="flex items-center">
          <div class="p-2 bg-green-100 rounded-lg">
            <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 17h5l-1.405-1.405A2.032 2.032 0 0118 14.158V11a6 6 0 10-12 0v3.159c0 .538-.214 1.055-.595 1.436L4 17h5m6 0v1a3 3 0 11-6 0v-1m6 0H9" />
            </svg>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-600">In-App</p>
            <p class="text-2xl font-bold text-gray-900">{{ inAppCount }}</p>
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
            <p class="text-sm font-medium text-gray-600">Trong ngày</p>
            <p class="text-2xl font-bold text-gray-900">{{ todayCount }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Tabs -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="border-b border-gray-200">
        <nav class="flex space-x-8 px-6">
          <button 
            @click="activeTab = 'activity'"
            :class="[
              'py-4 px-1 border-b-2 font-medium text-sm',
              activeTab === 'activity'
                ? 'border-teal-500 text-teal-600'
                : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
            ]"
          >
            Hoạt động người dùng
          </button>
          <button 
            @click="activeTab = 'system'"
            :class="[
              'py-4 px-1 border-b-2 font-medium text-sm',
              activeTab === 'system'
                ? 'border-teal-500 text-teal-600'
                : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
            ]"
          >
            Nhật ký hệ thống
          </button>
        </nav>
      </div>

      <!-- Activity Logs Tab -->
      <div v-if="activeTab === 'activity'" class="p-6">
        <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 mb-4">
          <h2 class="text-lg font-semibold text-gray-900">Hoạt động người dùng</h2>
          <div class="flex flex-wrap items-center gap-2">
            <input
              v-model="activitySearch"
              type="text"
              placeholder="Tìm kiếm tiêu đề, nội dung, người nhận..."
              class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
            />
            <!-- Type filter -->
            <div class="relative">
              <select v-model="typeFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả loại</option>
                <option value="COURSE_REMINDER">COURSE_REMINDER</option>
                <option value="STREAK">STREAK</option>
                <option value="ASSIGNMENT_DUE">ASSIGNMENT_DUE</option>
                <option value="AI_FEEDBACK">AI_FEEDBACK</option>
                <option value="VOCAB_REVIEW">VOCAB_REVIEW</option>
                <option value="SPEAKING_SCORE">SPEAKING_SCORE</option>
                <option value="SYSTEM">SYSTEM</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <!-- Priority filter -->
            <div class="relative">
              <select v-model="priorityFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả ưu tiên</option>
                <option value="HIGH">HIGH</option>
                <option value="NORMAL">NORMAL</option>
                <option value="LOW">LOW</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <!-- Channel filter -->
            <div class="relative">
              <select v-model="channelFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả kênh</option>
                <option value="IN_APP">IN_APP</option>
                <option value="EMAIL">EMAIL</option>
                <option value="PUSH">PUSH</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>
        </div>

        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">STT</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('title')">
                  Tiêu đề
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='title' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Nội dung</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('type')">
                  Loại
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='type' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('priority')">
                  Ưu tiên
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='priority' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('channel')">
                  Kênh
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='channel' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('recipient')">
                  Người nhận
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='recipient' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('createdAt')">
                  Ngày tạo
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='createdAt' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-if="filteredActivityLogs.length === 0">
                <td colspan="8" class="px-6 py-6 text-center text-sm text-gray-500">Không có dữ liệu</td>
              </tr>
              <tr v-else v-for="(log, idx) in filteredActivityLogs" :key="log.id" class="hover:bg-gray-50">
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900 text-center">{{ idx + 1 }}</td>
                <td class="px-4 py-4 text-sm text-gray-900 font-medium max-w-[260px] truncate overflow-hidden" :title="log.action">{{ log.action }}</td>
                <td class="px-4 py-4 text-sm text-gray-600 max-w-[380px] truncate overflow-hidden" :title="log.details">{{ log.details }}</td>
                <td class="px-4 py-4 whitespace-nowrap text-sm">
                  <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">{{ log.type || '—' }}</span>
                </td>
                <td class="px-4 py-4 whitespace-nowrap text-sm">
                  <span :class="['inline-flex items-center px-2 py-1 rounded-full text-xs font-medium',
                    (log.priority==='HIGH') ? 'bg-red-100 text-red-800' : (log.priority==='NORMAL') ? 'bg-yellow-100 text-yellow-800' : 'bg-green-100 text-green-800']">
                    {{ log.priority || 'LOW' }}
                  </span>
                </td>
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-700">{{ log.channel || '—' }}</td>
                <td class="px-4 py-4 text-sm text-gray-700 max-w-[220px] truncate overflow-hidden" :title="log.recipient">{{ log.recipient || 'SYSTEM' }}</td>
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDateTime(log.createdAt) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
        <!-- Pagination (style like AI Writing Management) -->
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

      <!-- System Logs Tab -->
      <div v-if="activeTab === 'system'" class="p-6">
        <div class="flex justify-between items-center mb-4">
          <h2 class="text-lg font-semibold text-gray-900">Nhật ký hệ thống</h2>
          <div class="flex space-x-2 items-center">
            <input
              v-model="systemSearch"
              type="text"
              placeholder="Tìm kiếm nhật ký..."
              class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
            />
            <!-- Type filter -->
            <div class="relative">
              <select v-model="sysTypeFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả loại</option>
                <option value="SYSTEM">SYSTEM</option>
                <option value="COURSE">COURSE</option>
                <option value="REMINDER">REMINDER</option>
                <option value="AI_FEEDBACK">AI_FEEDBACK</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <!-- Priority filter -->
            <div class="relative">
              <select v-model="sysPriorityFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả ưu tiên</option>
                <option value="HIGH">HIGH</option>
                <option value="NORMAL">NORMAL</option>
                <option value="LOW">LOW</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <!-- Channel filter -->
            <div class="relative">
              <select v-model="sysChannelFilter" class="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
                <option value="">Tất cả kênh</option>
                <option value="IN_APP">IN_APP</option>
                <option value="EMAIL">EMAIL</option>
                <option value="PUSH">PUSH</option>
                <option value="SYSTEM">SYSTEM</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
            <button @click="onOpenAdd" class="px-3 py-2 bg-teal-600 hover:bg-teal-700 text-white rounded-lg text-sm transition-colors">
              <svg class="w-4 h-4 inline mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4" />
              </svg>
              Thêm thông báo
            </button>
          </div>
        </div>

        <div class="overflow-x-auto">
          <table class="min-w-full divide-y divide-gray-200">
            <thead class="bg-gray-50">
              <tr>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider select-none w-16">STT</th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('title')">
                  Tiêu đề
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='title' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('body')">
                  Nội dung
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='body' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('type')">
                  Loại
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='type' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('priority')">
                  Ưu tiên
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='priority' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('channel')">
                  Kênh
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='channel' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('recipientUserId')">
                  Người nhận
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='recipientUserId' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider cursor-pointer select-none" @click="onSort('createdAt')">
                  Ngày tạo
                  <span class="ml-1 inline-flex align-middle">
                    <Icon v-if="sort!=='createdAt' || !direction" name="SortUpDownIcon" iconClass="w-3.5 h-3.5 text-gray-300" />
                    <Icon v-else-if="direction==='desc'" name="SortDownIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                    <Icon v-else-if="direction==='asc'" name="SortUpIcon" iconClass="w-3.5 h-3.5 text-teal-600" />
                  </span>
                </th>
              </tr>
            </thead>
            <tbody class="bg-white divide-y divide-gray-200">
              <tr v-if="filteredSystemUserRows.length === 0">
                <td colspan="8" class="px-6 py-6 text-center text-sm text-gray-500">Không có dữ liệu</td>
              </tr>
              <tr v-else v-for="(row, idx) in filteredSystemUserRows" :key="row.id" class="hover:bg-gray-50">
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-900 text-center">{{ idx + 1 }}</td>
                <td class="px-4 py-4 text-sm text-gray-900 font-medium max-w-[260px] truncate overflow-hidden" :title="row.action">{{ row.action }}</td>
                <td class="px-4 py-4 text-sm text-gray-600 max-w-[380px] truncate overflow-hidden" :title="row.details">{{ row.details }}</td>
                <td class="px-4 py-4 whitespace-nowrap text-sm">
                  <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-gray-100 text-gray-700">{{ row.type || '—' }}</span>
                </td>
                <td class="px-4 py-4 whitespace-nowrap text-sm">
                  <span :class="['inline-flex items-center px-2 py-1 rounded-full text-xs font-medium',
                    (row.priority==='HIGH') ? 'bg-red-100 text-red-800' : (row.priority==='NORMAL') ? 'bg-yellow-100 text-yellow-800' : 'bg-green-100 text-green-800']">
                    {{ row.priority || 'LOW' }}
                  </span>
                </td>
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-700">{{ row.channel || '—' }}</td>
                <td class="px-4 py-4 text-sm text-gray-700 max-w-[220px] truncate overflow-hidden" :title="row.recipient">{{ row.recipient || 'SYSTEM' }}</td>
                <td class="px-4 py-4 whitespace-nowrap text-sm text-gray-500">{{ formatDateTime(row.createdAt) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
        <!-- Pagination (same style as Activity) -->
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
            <template v-for="it in paginationItems" :key="`sys-p-${it}-${page}-${totalPages}`">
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
    </div>

    <!-- Pagination -->
    
  </div>

  <!-- Notification Toast -->
  <NotificationToast 
    :show="showNotification"
    :type="notificationData.type"
    :title="notificationData.title"
    :message="notificationData.message"
    @close="closeNotification"
  />

  <!-- Add Notification Modal -->
  <div v-if="showAddModal" class="fixed inset-0 z-50 flex items-center justify-center">
    <div class="absolute inset-0 bg-black bg-opacity-40" @click="onCloseAdd"></div>
    <div class="relative bg-white w-full max-w-2xl rounded-lg shadow-lg border border-gray-200">
      <div class="px-5 py-4 border-b border-gray-200 flex items-center justify-between">
        <h3 class="text-lg font-semibold text-gray-900">Tạo thông báo mới</h3>
        <button @click="onCloseAdd" class="p-2 rounded hover:bg-gray-100">
          <svg class="w-5 h-5 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/></svg>
        </button>
      </div>
      <div class="p-5 space-y-4">
        <!-- Users Multi-select Dropdown (top of modal) -->
        <div class="relative w-full" @keydown.escape.stop.prevent="usersDropdownOpen = false">
          <label class="block text-sm font-medium text-gray-700 mb-1">Người dùng</label>
          <div class="flex items-center gap-2 w-full">
            <button type="button" @click="usersDropdownOpen = !usersDropdownOpen" class="w-full justify-between px-3 py-2 border border-gray-300 rounded-lg text-sm bg-white hover:bg-gray-50 flex items-center gap-2">
              <svg class="w-4 h-4 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 8h14M5 12h14M5 16h14"/></svg>
              <span class="text-gray-700">Chọn người dùng</span>
              <span v-if="selectedUserIds.length" class="px-1.5 py-0.5 text-xs rounded bg-teal-100 text-teal-700">{{ selectedUserIds.length }}</span>
              <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
            </button>
          </div>
          <div v-if="usersDropdownOpen" class="absolute z-10 mt-2 left-0 right-0 bg-white border border-gray-200 rounded-lg shadow-lg">
            <div class="p-2 border-b border-gray-200 flex items-center gap-2">
              <input v-model.trim="userSearch" type="text" placeholder="Tìm người dùng..." class="flex-1 px-2 py-1.5 border border-gray-300 rounded text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500" />
              <button @click="loadUsers" class="px-2 py-1 text-xs border border-gray-300 rounded hover:bg-gray-50">Tải lại</button>
            </div>
            <div class="max-h-72 overflow-auto">
              <div v-if="isLoadingUsers" class="p-3 text-sm text-gray-500">Đang tải người dùng...</div>
              <template v-else>
                <label class="flex items-center gap-2 px-3 py-2 text-sm hover:bg-gray-50 cursor-pointer select-none">
                  <input type="checkbox" :checked="isAllUsersChecked" @change="toggleAllUsers($event)" />
                  <span class="font-medium text-gray-700">Chọn tất cả</span>
                </label>
                <div v-for="u in filteredUserOptions" :key="u.id" class="px-1">
                  <label class="flex items-center gap-3 px-2.5 py-1.5 rounded hover:bg-gray-50 cursor-pointer select-none">
                    <input type="checkbox" :value="u.id" v-model="selectedUserIds" />
                    <div class="w-8 h-8 rounded-full overflow-hidden bg-gray-100 border border-gray-200 flex-shrink-0">
                      <img v-if="u.avatar" :src="u.avatar" alt="avatar" class="w-full h-full object-cover" @error="$event.target.style.display='none'" />
                      <div v-else class="w-full h-full flex items-center justify-center text-xs font-semibold text-gray-600 select-none">
                        {{ getUserInitial(u.name || u.email || '') }}
                      </div>
                    </div>
                    <div class="min-w-0">
                      <div class="flex items-center gap-2">
                        <p class="text-sm text-gray-900 truncate">{{ u.name || u.email || u.id }}</p>
                        <span v-if="u.emailVerified" class="inline-flex items-center px-1.5 py-0.5 rounded text-[10px] bg-green-100 text-green-700">Verified</span>
                      </div>
                      <p v-if="u.email" class="text-xs text-gray-500 truncate">{{ u.email }}</p>
                    </div>
                    <div class="ml-auto text-[10px] text-gray-400 whitespace-nowrap" :title="u.createdAt">{{ u.createdAt ? new Date(u.createdAt).toLocaleString('vi-VN') : '' }}</div>
                  </label>
                </div>
              </template>
            </div>
            <div class="p-2 border-t border-gray-200 flex items-center justify-end gap-2">
              <button @click="usersDropdownOpen = false" class="px-2.5 py-1.5 text-xs border border-gray-300 rounded hover:bg-gray-50">Đóng</button>
            </div>
          </div>
        </div>
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề</label>
          <input v-model.trim="addForm.title" type="text" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="Nhập tiêu đề" />
        </div>
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung</label>
          <textarea v-model.trim="addForm.body" rows="4" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="Nhập nội dung"></textarea>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div class="relative">
            <label class="block text-sm font-medium text-gray-700 mb-1">Loại</label>
            <div class="relative">
              <select v-model="addForm.type" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
              <option value="SYSTEM">SYSTEM</option>
              <option value="COURSE">COURSE</option>
              <option value="REMINDER">REMINDER</option>
              <option value="AI_FEEDBACK">AI_FEEDBACK</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
              <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
            </div>
          </div>
          <div class="relative">
            <label class="block text-sm font-medium text-gray-700 mb-1">Kênh</label>
            <div class="relative">
              <select v-model="addForm.channel" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
              <option value="IN_APP">IN_APP</option>
              <option value="EMAIL">EMAIL</option>
              <option value="PUSH">PUSH</option>
              <option value="SYSTEM">SYSTEM</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
              <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
            </div>
          </div>
          <div class="relative">
            <label class="block text-sm font-medium text-gray-700 mb-1">Ưu tiên</label>
            <div class="relative">
              <select v-model="addForm.priority" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10">
              <option value="LOW">LOW</option>
              <option value="NORMAL">NORMAL</option>
              <option value="HIGH">HIGH</option>
            </select>
            <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
              <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
              </svg>
            </div>
            </div>
          </div>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Liên kết (linkUrl)</label>
            <input v-model.trim="addForm.linkUrl" type="url" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="https://..." />
          </div>
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">TTL (giây)</label>
            <input v-model.number="addForm.ttlSeconds" type="number" min="0" class="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-teal-500 focus:border-teal-500" placeholder="VD: 3600" />
          </div>
        </div>
      </div>
      <div class="px-5 py-4 border-t border-gray-200 flex items-center justify-end gap-2">
        <button @click="onCloseAdd" class="px-3 py-2 rounded-lg text-sm border border-gray-300 hover:bg-gray-50">Hủy</button>
        <button @click="onSubmitAdd" :disabled="isSubmittingAdd" class="px-3 py-2 rounded-lg text-sm text-white bg-teal-600 hover:bg-teal-700 disabled:opacity-60 disabled:cursor-not-allowed flex items-center gap-2">
          <svg v-if="isSubmittingAdd" class="w-4 h-4 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" /></svg>
          <span>{{ isSubmittingAdd ? 'Đang tạo...' : 'Tạo thông báo' }}</span>
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import NotificationToast from '../../NotificationToast.vue'

const props = defineProps({
  activityLogs: {
    type: Array,
    default: () => []
  },
  systemLogs: {
    type: Array,
    default: () => []
  }
})

import { onMounted } from 'vue'
import { getSystemNotifications, getSystemNotificationsUser, createNotificationForAllUsers, exportSystemNotifications } from '../../../services/notificationService'
import Icon from '../../icons/Icon.vue'
import { getListAllAccounts, getProfileByAccountId } from '../../../services/userService'

const activeTab = ref('activity')
const activitySearch = ref('')
const activityFilter = ref('')
const systemSearch = ref('')
const levelFilter = ref('')
const sysTypeFilter = ref('')
const sysPriorityFilter = ref('')
const sysChannelFilter = ref('')
const typeFilter = ref('')
const priorityFilter = ref('')
const channelFilter = ref('')
const sort = ref('createdAt')
const direction = ref('desc')

// Add Notification modal state
const showAddModal = ref(false)
const isSubmittingAdd = ref(false)
const addForm = ref({
  title: '',
  body: '',
  type: 'SYSTEM',
  channel: 'IN_APP',
  priority: 'NORMAL',
  linkUrl: '',
  ttlSeconds: null
})

// Users multi-select state for Add Modal
const usersDropdownOpen = ref(false)
const isLoadingUsers = ref(false)
const userSearch = ref('')
const userOptions = ref([]) // { id, name, email }
const selectedUserIds = ref([])

const filteredUserOptions = computed(() => {
  const q = (userSearch.value || '').toLowerCase()
  if (!q) return userOptions.value
  return userOptions.value.filter(u =>
    String(u.name || '').toLowerCase().includes(q) ||
    String(u.email || '').toLowerCase().includes(q) ||
    String(u.id || '').toLowerCase().includes(q)
  )
})

const isAllUsersChecked = computed(() => {
  const opts = filteredUserOptions.value
  if (opts.length === 0) return false
  return opts.every(u => selectedUserIds.value.includes(u.id))
})

function toggleAllUsers(event) {
  const checked = event?.target?.checked
  const ids = filteredUserOptions.value.map(u => u.id)
  if (checked) {
    const set = new Set([...selectedUserIds.value, ...ids])
    selectedUserIds.value = Array.from(set)
  } else {
    selectedUserIds.value = selectedUserIds.value.filter(id => !ids.includes(id))
  }
}

async function loadUsers() {
  isLoadingUsers.value = true
  try {
    const resp = await getListAllAccounts()
    const list = resp?.result || resp?.data || resp || []
    const baseUsers = (Array.isArray(list) ? list : []).map(u => ({
      id: u.id,
      name: u.username || '',
      email: u.email || '',
      emailVerified: !!u.emailVerified,
      createdAt: u.createAt || u.createdAt,
      avatar: ''
    }))

    // Fetch profile avatars in parallel (best-effort)
    const withAvatars = await Promise.all(baseUsers.map(async (u) => {
      try {
        const prof = await getProfileByAccountId(u.id)
        const p = prof?.result || prof?.data || prof || {}
        const avatar = p.avatarUrl || p.avatar || p.imageUrl || ''
        return { ...u, avatar }
      } catch (e) {
        return u
      }
    }))
    userOptions.value = withAvatars
  } catch (e) {
    userOptions.value = []
  } finally {
    isLoadingUsers.value = false
  }
}

function onOpenAdd() {
  showAddModal.value = true
  // Preload users when opening modal
  if (userOptions.value.length === 0 && !isLoadingUsers.value) {
    loadUsers()
  }
}

function onCloseAdd() {
  showAddModal.value = false
}

function buildAddPayload() {
  return {
    title: (addForm.value.title || '').trim(),
    body: (addForm.value.body || '').trim(),
    type: addForm.value.type, // NotificationType
    channel: addForm.value.channel, // Channel
    priority: addForm.value.priority, // Priority
    linkUrl: (addForm.value.linkUrl || '').trim() || null,
    ttlSeconds: Number.isFinite(addForm.value.ttlSeconds) ? Number(addForm.value.ttlSeconds) : null,
    recipientUserIds: Array.isArray(selectedUserIds.value) && selectedUserIds.value.length ? selectedUserIds.value : null
  }
}

async function onSubmitAdd() {
  if (isSubmittingAdd.value) return

  // basic validation
  const errors = []
  if (!Array.isArray(selectedUserIds.value) || selectedUserIds.value.length === 0) {
    errors.push('Vui lòng chọn ít nhất 1 người dùng')
  }
  if (!addForm.value.title || !addForm.value.title.trim()) {
    errors.push('Tiêu đề không được để trống')
  }
  if (!addForm.value.body || !addForm.value.body.trim()) {
    errors.push('Nội dung không được để trống')
  }
  if (errors.length) {
    notificationData.value = { type: 'error', title: 'Thiếu thông tin', message: errors.join('\n') }
    showNotification.value = true
    return
  }

  isSubmittingAdd.value = true
  try {
    const payload = buildAddPayload()
    await createNotificationForAllUsers(payload)
    notificationData.value = { type: 'success', title: 'Thành công', message: 'Đã tạo thông báo mới.' }
    showNotification.value = true
    showAddModal.value = false

    // Optional: refresh list
    await loadNotifications()
  } catch (e) {
    notificationData.value = { type: 'error', title: 'Lỗi', message: 'Không thể tạo thông báo. Vui lòng thử lại.' }
    showNotification.value = true
  } finally {
    isSubmittingAdd.value = false
  }
}

// Helper: get first letter for avatar fallback
function getUserInitial(nameOrEmail) {
  const s = String(nameOrEmail || '').trim()
  if (!s) return '-'
  const letter = s[0].toUpperCase()
  // Ensure it's a letter/number; otherwise fallback '-'
  return /[A-Z0-9]/.test(letter) ? letter : '-'
}

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

const showFeatureNotification = (feature) => {
  const notifications = {
    'export-report': {
      type: 'info',
      title: 'Xuất báo cáo',
      message: 'Báo cáo sẽ được tải xuống trong vài giây. Vui lòng chờ...'
    },
    'refresh': {
      type: 'success',
      title: 'Làm mới dữ liệu',
      message: 'Dữ liệu đã được cập nhật thành công!'
    },
    'add-notification': {
      type: 'success',
      title: 'Thêm thông báo',
      message: 'Chức năng thêm thông báo được kích hoạt.'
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

// Local state for system notifications (displayed in user activity table)
const systemNotifications = ref([])
const isRefreshing = ref(false)
const page = ref(1)
const size = ref(20)
const totalItems = ref(0)
const totalPages = ref(0)
const totalCount = ref(0)
const highCount = ref(0)
const inAppCount = ref(0)
const todayCount = ref(0)

const filteredActivityLogs = computed(() => {
  // Map system notifications to the activity table schema
  let rows = systemNotifications.value.map(n => ({
    id: n.id,
    createdAt: n.createdAt,
    action: n.title || '—',
    details: n.body || '—',
    type: n.type || '',
    priority: n.priority || 'LOW',
    channel: n.channel || '',
    recipient: n.recipientUserId || (n.roleRecipient ? `${n.roleRecipient}` : 'SYSTEM')
  }))

  if (activitySearch.value) {
    const q = activitySearch.value.toLowerCase()
    rows = rows.filter(r =>
      (r.user || '').toLowerCase().includes(q) ||
      (r.action || '').toLowerCase().includes(q) ||
      (r.details || '').toLowerCase().includes(q)
    )
  }

  if (typeFilter.value) {
    rows = rows.filter(r => (r.type || '') === typeFilter.value)
  }
  if (priorityFilter.value) {
    rows = rows.filter(r => (r.priority || '') === priorityFilter.value)
  }
  if (channelFilter.value) {
    rows = rows.filter(r => (r.channel || '') === channelFilter.value)
  }

  // client sort
  rows.sort((a, b) => {
    const dir = direction.value === 'asc' ? 1 : -1
    switch (sort.value) {
      case 'title': return dir * String(a.action||'').localeCompare(String(b.action||''))
      case 'type': return dir * String(a.type||'').localeCompare(String(b.type||''))
      case 'priority': return dir * String(a.priority||'').localeCompare(String(b.priority||''))
      case 'channel': return dir * String(a.channel||'').localeCompare(String(b.channel||''))
      case 'recipient': return dir * String(a.recipient||'').localeCompare(String(b.recipient||''))
      case 'createdAt': default:
        return dir * (new Date(a.createdAt||0) - new Date(b.createdAt||0))
    }
  })

  if (activityFilter.value) {
    rows = rows.filter(r => (r.recipient || '').includes(activityFilter.value))
  }

  return rows
})

// Map system notifications (user) to activity-like rows
const filteredSystemUserRows = computed(() => {
  const resp = systemNotifications.value
  // Already normalized in loadNotifications to array of items
  let rows = resp.map(n => ({
    id: n.id,
    createdAt: n.createdAt || n.deliveredAt || n.readAt,
    action: n.title || '—',
    details: n.body || '—',
    type: n.type || '',
    priority: n.priority || 'LOW',
    channel: n.channel || '',
    recipient: n.recipientUserId || (n.roleRecipient ? `${n.roleRecipient}` : 'SYSTEM')
  }))

  if (systemSearch.value) {
    const q = systemSearch.value.toLowerCase()
    rows = rows.filter(r =>
      (r.action || '').toLowerCase().includes(q) ||
      (r.details || '').toLowerCase().includes(q) ||
      (r.recipient || '').toLowerCase().includes(q)
    )
  }

  if (sysTypeFilter.value) {
    rows = rows.filter(r => (r.type || '') === sysTypeFilter.value)
  }
  if (sysPriorityFilter.value) {
    rows = rows.filter(r => (r.priority || '') === sysPriorityFilter.value)
  }
  if (sysChannelFilter.value) {
    rows = rows.filter(r => (r.channel || '') === sysChannelFilter.value)
  }

  return rows
})

const formatDateTime = (dateString) => {
  return new Date(dateString).toLocaleString('vi-VN')
}

const paginationItems = computed(() => {
  const current = page.value
  const total = totalPages.value
  const items = []
  if (total <= 7) {
    for (let i = 1; i <= total; i++) items.push(i)
  } else {
    items.push(1)
    if (current > 4) items.push('...')
    const start = Math.max(2, current - 1)
    const end = Math.min(total - 1, current + 1)
    for (let i = start; i <= end; i++) items.push(i)
    if (current < total - 3) items.push('...')
    items.push(total)
  }
  return items
})

async function loadNotifications() {
  isRefreshing.value = true
  try {
    // Use user-scoped system notifications API (same shape)
    const resp = await getSystemNotificationsUser({
      keyword: activitySearch.value || '',
      page: page.value - 1,
      size: size.value,
      sort: sort.value || 'createdAt',
      direction: direction.value || 'desc'
    })
    const result = resp?.result || resp?.data || {}
    const content = result?.content || result || []
    systemNotifications.value = Array.isArray(content) ? content : []
    totalItems.value = result?.totalElements || 0
    totalPages.value = result?.totalPages || (systemNotifications.value.length ? 1 : 0)

    // compute overview stats from current page + total elements where possible
    totalCount.value = totalItems.value || systemNotifications.value.length
    highCount.value = systemNotifications.value.filter(n => n.priority === 'HIGH').length
    inAppCount.value = systemNotifications.value.filter(n => n.channel === 'IN_APP').length
    const startOfDay = new Date(); startOfDay.setHours(0,0,0,0)
    todayCount.value = systemNotifications.value.filter(n => {
      const t = new Date(n.createdAt || n.deliveredAt || n.readAt)
      return !isNaN(t) && t >= startOfDay
    }).length
  } catch (e) {
    systemNotifications.value = []
    totalItems.value = 0
    totalPages.value = 0
    totalCount.value = 0
    highCount.value = 0
    inAppCount.value = 0
    todayCount.value = 0
  } finally {
    isRefreshing.value = false
  }
}

onMounted(loadNotifications)

function onSort(field) {
  if (sort.value === field) {
    direction.value = direction.value === 'asc' ? 'desc' : 'asc'
  } else {
    sort.value = field
    direction.value = 'asc'
  }
}

function onSizeChange() {
  page.value = 1
  loadNotifications()
}

function goToPage(newPage) {
  if (newPage >= 1 && newPage <= totalPages.value) {
    page.value = newPage
    loadNotifications()
  }
}

async function onRefresh() {
  if (isRefreshing.value) return
  await loadNotifications()
}

async function onExport() {
  try {
    const resp = await exportSystemNotifications({
      keyword: systemSearch.value || '',
      sort: sort.value || 'createdAt',
      direction: direction.value || 'desc'
    })
    const result = resp?.result || resp?.data || resp || {}
    const link = result.linkUrl || result.url || ''
    if (link) {
      window.open(link, '_blank')
    } else {
      notificationData.value = { type: 'error', title: 'Xuất báo cáo', message: 'Không tìm thấy link tải xuống.' }
      showNotification.value = true
    }
  } catch (e) {
    notificationData.value = { type: 'error', title: 'Xuất báo cáo', message: 'Xuất báo cáo thất bại.' }
    showNotification.value = true
  }
}
</script>
