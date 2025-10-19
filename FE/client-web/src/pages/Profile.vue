<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Loading Overlay -->
    <div v-if="isLoading" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 flex items-center space-x-3">
        <svg class="animate-spin h-6 w-6 text-teal-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span class="text-gray-700">Đang tải thông tin hồ sơ...</span>
      </div>
    </div>

    <!-- Error Message -->
    <div v-if="profileError" class="fixed top-4 right-4 bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded z-50">
      <div class="flex items-center">
        <svg class="w-5 h-5 mr-2" fill="currentColor" viewBox="0 0 20 20">
          <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
        </svg>
        {{ profileError }}
      </div>
    </div>

    <!-- Navigation -->
    <DashboardHeader
      :user="{
        name: userProfile.username,
        level: userProfile.proficiencyLevel,
        xp: Math.round(userProfile.aiProgressScore * 10),
        avatar: userProfile.avatarUrl
      }"
              :streak="userProfile.learningStreak"
      :last-study-date="new Date()"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />
    
    <!-- Profile Header -->
    <div class="bg-white shadow-sm border-b border-gray-100">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div class="flex flex-col md:flex-row items-start md:items-center space-y-4 md:space-y-0 md:space-x-6">
          <!-- Profile Avatar -->
          <div class="relative">
            <div class="w-24 h-24 md:w-32 md:h-32 rounded-full overflow-hidden bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center group">
              <img 
                v-if="userProfile.avatarUrl" 
                :src="userProfile.avatarUrl" 
                :alt="userProfile.username"
                class="w-full h-full object-cover"
              />
              <div v-else class="text-white text-3xl md:text-4xl font-bold">
                {{ userProfile.username ? userProfile.username.slice(0, 1) : 'U' }}
              </div>

              <!-- Avatar change overlay (always clickable) -->
              <label class="absolute inset-0 bg-black/40 opacity-0 group-hover:opacity-100 transition-opacity cursor-pointer flex items-center justify-center">
                <input type="file" accept="image/*" class="hidden" @change="onAvatarSelected" :disabled="isUploadingAvatar" />
                <span class="text-white text-sm bg-black/30 px-3 py-1 rounded-full">{{ isUploadingAvatar ? 'Đang tải...' : 'Đổi ảnh' }}</span>
              </label>
            </div>
            <div class="absolute -bottom-2 -right-2 w-8 h-8 bg-green-500 rounded-full border-4 border-white flex items-center justify-center">
              <svg class="w-4 h-4 text-white" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
              </svg>
            </div>
          </div>
          
          <!-- Profile Info -->
          <div class="flex-1">
            <h1 class="text-2xl md:text-3xl font-bold text-gray-900 mb-2">
              {{ userProfile.username || 'Chưa có tên' }}
            </h1>
            <p class="text-gray-600 mb-3">{{ userProfile.email || 'Chưa có email' }}</p>
            <div class="flex flex-wrap items-center space-x-4 text-sm text-gray-500">
              <div class="flex items-center space-x-1">
                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm1-12a1 1 0 10-2 0v4a1 1 0 00.293.707l2.828 2.829a1 1 0 101.415-1.415L11 9.586V6z" clip-rule="evenodd" />
                </svg>
                <span>Thành viên từ {{ formatDateOnly(userProfile.createdAt) }}</span>
              </div>
              <div class="flex items-center space-x-1">
                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                  <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                </svg>
                <span>{{ completedCoursesCount }} khóa học hoàn thành</span>
              </div>
              <div class="flex items-center space-x-1">
                <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M12.395 2.553a1 1 0 00-1.45-.385c-.345.23-.614.558-.822.88-.214.33-.403.713-.57 1.116-.334.804-.614 1.768-.84 2.734a31.365 31.365 0 00-.613 3.58 2.64 2.64 0 01-.945-1.067c-.328-.68-.398-1.534-.398-2.654A1 1 0 005.05 6.05 6.981 6.981 0 003 11a7 7 0 1011.95-4.95c-.592-.591-.98-.985-1.348-1.467-.363-.476-.724-1.063-1.207-2.03zM12.12 15.12A3 3 0 017 13s.879.5 2.5.5c0-1 .5-4 1.25-4.5.5 1 .786 1.293 1.371 1.879A2.99 2.99 0 0113 13a2.99 2.99 0 01-.879 2.121z" clip-rule="evenodd" />
                </svg>
                <span>{{ userProfile.learningStreak || 0 }} ngày học liên tiếp</span>
              </div>
            </div>
          </div>
          
          <!-- Edit/Save Profile Button -->
          <button 
            @click="handleEditOrSave"
            :disabled="isSaving"
            class="bg-teal-500 hover:bg-teal-600 disabled:bg-teal-400 text-white px-6 py-3 rounded-full font-medium transition-all duration-200 transform hover:scale-105 shadow-md"
          >
            <span v-if="isSaving" class="inline-flex items-center">
              <svg class="animate-spin -ml-1 mr-2 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Đang lưu...
            </span>
            <span v-else>
              {{ editMode ? 'Lưu thay đổi' : 'Chỉnh sửa hồ sơ' }}
            </span>
          </button>
        </div>
      </div>
    </div>

    <!-- Main Content -->
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
        <!-- Left Column - Profile Details -->
        <div class="lg:col-span-2 space-y-6">
          <!-- Personal Information -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h2 class="text-xl font-bold text-gray-900 mb-6 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M10 9a3 3 0 100-6 3 3 0 000 6zm-7 9a7 7 0 1114 0H3z" clip-rule="evenodd" />
              </svg>
              Thông tin cá nhân
            </h2>
            
            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Họ và tên</label>
                <input 
                  v-model="userProfile.username" 
                  :disabled="!editMode"
                  type="text" 
                  class="w-full px-4 py-3 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                  :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  placeholder="Chưa có thông tin"
                />
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                <input 
                  v-model="userProfile.email" 
                  disabled
                  type="email" 
                  class="w-full px-4 py-3 border border-gray-200 rounded-xl transition-all duration-200 bg-gray-50 cursor-not-allowed"
                  placeholder="Email không thể chỉnh sửa"
                />
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Giới tính</label>
                <div class="relative">
                  <select 
                    v-model="userProfile.gender" 
                    :disabled="!editMode"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="Male">Nam</option>
                    <option value="Female">Nữ</option>
                    <option value="Other">Khác</option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngày sinh</label>
                <input 
                  v-model="userProfile.birthday" 
                  :disabled="!editMode"
                  type="date" 
                  class="w-full px-4 py-3 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                  :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  placeholder="Chưa có thông tin"
                />
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Quốc gia</label>
                <div v-if="editMode" class="relative">
                  <select 
                    v-model="userProfile.country" 
                    :disabled="!editMode || isLoadingCountries"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">
                      {{ isLoadingCountries ? 'Đang tải danh sách quốc gia...' : 'Chọn quốc gia' }}
                    </option>
                    <option v-for="country in countries" :key="country.code" :value="country.name">
                      {{ country.name }}
                    </option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg v-if="isLoadingCountries" class="animate-spin h-4 w-4 text-gray-400" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                      <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                      <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                    </svg>
                    <svg v-else class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
                <input 
                  v-else
                  v-model="userProfile.country" 
                  disabled
                  type="text" 
                  class="w-full px-4 py-3 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-gray-50"
                  placeholder="Chưa có thông tin"
                />
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngôn ngữ mẹ đẻ</label>
                <div class="relative">
                  <select 
                    v-model="userProfile.nativeLanguage" 
                    :disabled="!editMode"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="VIETNAMESE">Tiếng Việt</option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngôn ngữ đang học</label>
                <div class="relative">
                  <select 
                    v-model="userProfile.targetLanguage" 
                    :disabled="!editMode"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="ENGLISH">Tiếng Anh</option>
                    <option value="JAPANESE">Tiếng Nhật (日本語)</option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Trình độ hiện tại</label>
                <div class="relative">
                  <select 
                    v-model="userProfile.proficiencyLevel" 
                    :disabled="!editMode"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">Chưa chọn</option>
                    <option v-for="opt in proficiencyOptions" :key="opt.value" :value="opt.value">
                      {{ opt.label }}
                    </option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Mục tiêu học tập</label>
                <div class="relative">
                  <select 
                    v-model="userProfile.learningGoal" 
                    :disabled="!editMode"
                    class="w-full px-4 py-3 pr-12 border border-gray-200 rounded-xl focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none"
                    :class="editMode ? 'bg-white' : 'bg-gray-50'"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="Giao tiếp cơ bản">Giao tiếp cơ bản</option>
                    <option value="Thi lấy chứng chỉ">Thi lấy chứng chỉ</option>
                    <option value="Du lịch">Du lịch</option>
                    <option value="Công việc">Công việc</option>
                    <option value="Học tập">Học tập</option>
                    <option value="Sở thích cá nhân">Sở thích cá nhân</option>
                  </select>
                  
                  <!-- Custom Dropdown Arrow -->
                  <div class="absolute right-4 top-1/2 transform -translate-y-1/2 pointer-events-none">
                    <svg class="h-4 w-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Learning Statistics -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h2 class="text-xl font-bold text-gray-900 mb-6 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
              Thống kê học tập
            </h2>
            
            <div class="grid grid-cols-2 md:grid-cols-4 gap-6">
              <div class="text-center">
                <div class="text-3xl font-bold text-teal-600 mb-2">{{ enrollmentStats.completed }}</div>
                <div class="text-sm text-gray-600">Khóa học hoàn thành</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-teal-600 mb-2">{{ userProfile.totalLearningHours || 0 }}</div>
                <div class="text-sm text-gray-600">Giờ học tích lũy</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-teal-600 mb-2">{{ enrollmentStats.inProgress }}</div>
                <div class="text-sm text-gray-600">Khóa học đang học</div>
              </div>
              <div class="text-center">
                <div class="text-3xl font-bold text-teal-600 mb-2">{{ enrollmentStats.avgProgress }}%</div>
                <div class="text-sm text-gray-600">Tiến độ trung bình</div>
              </div>
            </div>
          </div>

          <!-- Recent Courses -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h2 class="text-xl font-bold text-gray-900 mb-6 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path d="M10.394 2.08a1 1 0 00-.788 0l-7 3a1 1 0 000 1.84L5.25 8.051a.999.999 0 01.356-.257l4-1.714a1 1 0 11.788 1.838l-2.727 1.17 1.94.831a1 1 0 00.787 0l7-3a1 1 0 000-1.838l-7-3zM3.31 9.397L5 10.12v4.102a8.969 8.969 0 00-1.05-.174 1 1 0 01-.89-.89 11.115 11.115 0 01.25-3.762zM9.3 16.573A9.026 9.026 0 007 14.935v-3.957l1.818.78a3 3 0 002.364 0l5.508-2.361a11.026 11.026 0 01.25 3.762 1 1 0 01-.89.89 8.968 8.968 0 00-5.35 2.524 1 1 0 01-1.4 0zM6 18a1 1 0 001-1v-2.065a8.935 8.935 0 00-2-.712V17a1 1 0 001 1z" />
              </svg>
              Khóa học của tôi
            </h2>
            
            <!-- Course Tabs -->
            <div class="border-b border-gray-200 mb-6">
              <nav class="-mb-px flex space-x-8">
                <button 
                  @click="activeCourseTab = 'all'"
                  :class="[
                    'py-2 px-1 border-b-2 font-medium text-sm transition-colors',
                    activeCourseTab === 'all' 
                      ? 'border-teal-500 text-teal-600' 
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  ]"
                >
                  Tất cả
                  <span class="ml-2 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                    {{ courseTabStats.all }}
                  </span>
                </button>
                <button 
                  @click="activeCourseTab = 'in-progress'"
                  :class="[
                    'py-2 px-1 border-b-2 font-medium text-sm transition-colors',
                    activeCourseTab === 'in-progress' 
                      ? 'border-teal-500 text-teal-600' 
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  ]"
                >
                  Đang học
                  <span class="ml-2 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                    {{ courseTabStats.inProgress }}
                  </span>
                </button>
                <button 
                  @click="activeCourseTab = 'completed'"
                  :class="[
                    'py-2 px-1 border-b-2 font-medium text-sm transition-colors',
                    activeCourseTab === 'completed' 
                      ? 'border-teal-500 text-teal-600' 
                      : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                  ]"
                >
                  Đã hoàn thành
                  <span class="ml-2 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                    {{ courseTabStats.completed }}
                  </span>
                </button>
              </nav>
            </div>
            
            <!-- Loading State -->
            <div v-if="isLoadingEnrolledCourses" class="flex items-center justify-center py-8">
              <svg class="animate-spin h-6 w-6 text-teal-500 mr-2" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              <span class="text-gray-600">Đang tải khóa học...</span>
            </div>

            <!-- Courses List -->
            <div v-else-if="filteredCourses && filteredCourses.length > 0" class="space-y-4">
              <div 
                v-for="course in filteredCourses" 
                :key="course.id"
                @click="navigateToCourseDetail(course)"
                class="flex items-center space-x-4 p-4 bg-gray-50 rounded-xl hover:bg-gray-100 transition-colors cursor-pointer group"
              >
                <div class="w-12 h-12 bg-gradient-to-br from-teal-400 to-teal-600 rounded-lg flex items-center justify-center group-hover:from-teal-500 group-hover:to-teal-700 transition-colors">
                  <svg class="w-6 h-6 text-white" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M10.394 2.08a1 1 0 00-.788 0l-7 3a1 1 0 000 1.84L5.25 8.051a.999.999 0 01.356-.257l4-1.714a1 1 0 11.788 1.838l-2.727 1.17 1.94.831a1 1 0 00.787 0l7-3a1 1 0 000-1.838l-7-3zM3.31 9.397L5 10.12v4.102a8.969 8.969 0 00-1.05-.174 1 1 0 01-.89-.89 11.115 11.115 0 01.25-3.762zM9.3 16.573A9.026 9.026 0 007 14.935v-3.957l1.818.78a3 3 0 002.364 0l5.508-2.361a11.026 11.026 0 01.25 3.762 1 1 0 01-.89.89 8.968 8.968 0 00-5.35 2.524 1 1 0 01-1.4 0zM6 18a1 1 0 001-1v-2.065a8.935 8.935 0 00-2-.712V17a1 1 0 001 1z" />
                  </svg>
                </div>
                <div class="flex-1">
                  <h3 class="font-medium text-gray-900 group-hover:text-teal-600 transition-colors">{{ course.title }}</h3>
                  <p class="text-sm text-gray-600">{{ course.instructor }}</p>
                  <p v-if="course.enrolledAt" class="text-xs text-gray-500 mt-1">
                    Đăng ký: {{ formatDateOnly(course.enrolledAt) }}
                  </p>
                  <p v-if="course.completedAt" class="text-xs text-green-600 mt-1">
                    Hoàn thành: {{ formatDateOnly(course.completedAt) }}
                  </p>
                </div>
                <div class="w-40 ml-auto text-right flex flex-col items-end">
                <div class="text-sm font-medium text-teal-600">{{ course.progress }}%</div>
                  <div class="mt-1 w-full bg-gray-200 rounded-full h-2 overflow-hidden">
                    <div class="bg-teal-500 h-2 rounded-full" :style="{ width: (course.progress || 0) + '%' }"></div>
                </div>
                  <div class="text-xs text-gray-500 mt-2">
                    {{ course.status === 'In Progress' ? 'Đang học' : course.status === 'Completed' ? 'Hoàn thành' : course.status === 'Enrolled' ? 'Đã đăng ký' : course.status }}
              </div>
                  <div class="mt-2 self-end">
                    <svg class="w-5 h-5 text-gray-400 group-hover:text-teal-500 transition-colors" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                    </svg>
              </div>
                </div>
              </div>
            </div>

            <!-- Empty State -->
            <div v-else class="text-center py-8">
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">
                {{ activeCourseTab === 'all' ? 'Chưa có khóa học' : 
                   activeCourseTab === 'in-progress' ? 'Chưa có khóa học đang học' : 
                   'Chưa có khóa học hoàn thành' }}
              </h3>
              <p class="mt-1 text-sm text-gray-500">
                {{ activeCourseTab === 'all' ? 'Bạn chưa đăng ký khóa học nào.' : 
                   activeCourseTab === 'in-progress' ? 'Bạn chưa có khóa học nào đang trong quá trình học.' : 
                   'Bạn chưa hoàn thành khóa học nào.' }}
              </p>
            </div>
          </div>
        </div>

        <!-- Right Column - Sidebar -->
        <div class="space-y-6">
          <!-- Membership Status -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h3 class="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M5 9V7a5 5 0 0110 0v2a2 2 0 012 2v5a2 2 0 01-2 2H5a2 2 0 01-2-2v-5a2 2 0 012-2zm8-2v2H7V7a3 3 0 016 0z" clip-rule="evenodd" />
              </svg>
              Tư cách thành viên
            </h3>
            
            <div class="text-center">
              <div class="w-16 h-16 bg-gradient-to-br from-teal-400 to-teal-600 rounded-full flex items-center justify-center mx-auto mb-4">
                <svg class="w-8 h-8 text-white" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M6.267 3.455a3.066 3.066 0 001.745-.723 3.066 3.066 0 013.976 0 3.066 3.066 0 001.745.723 3.066 3.066 0 012.812 2.812c.051.643.304 1.254.723 1.745a3.066 3.066 0 010 3.976 3.066 3.066 0 00-.723 1.745 3.066 3.066 0 01-2.812 2.812 3.066 3.066 0 00-1.745.723 3.066 3.066 0 01-3.976 0 3.066 3.066 0 00-1.745-.723 3.066 3.066 0 01-2.812-2.812 3.066 3.066 0 00-.723-1.745 3.066 3.066 0 010-3.976 3.066 3.066 0 00.723-1.745 3.066 3.066 0 012.812-2.812zm7.44 5.252a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                </svg>
              </div>
              <h4 class="text-lg font-bold text-gray-900 mb-2">{{ userProfile.membership.type }}</h4>
              <p class="text-sm text-gray-600 mb-4">{{ userProfile.membership.description }}</p>
              <div class="text-xs text-gray-500">
                Hết hạn: {{ userProfile.membership.expiryDate }}
              </div>
            </div>
          </div>

          <!-- Exercise Results -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h3 class="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M6.267 3.455a3.066 3.066 0 001.745-.723 3.066 3.066 0 013.976 0 3.066 3.066 0 001.745.723 3.066 3.066 0 012.812 2.812c.051.643.304 1.254.723 1.745a3.066 3.066 0 010 3.976 3.066 3.066 0 00-.723 1.745 3.066 3.066 0 01-2.812 2.812 3.066 3.066 0 00-1.745.723 3.066 3.066 0 01-3.976 0 3.066 3.066 0 00-1.745-.723 3.066 3.066 0 01-2.812-2.812 3.066 3.066 0 00-.723-1.745 3.066 3.066 0 010-3.976 3.066 3.066 0 00.723-1.745 3.066 3.066 0 012.812-2.812zm7.44 5.252a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
              </svg>
              Kết quả bài tập gần đây
            </h3>
            
            <!-- Loading State -->
            <div v-if="isLoadingExerciseResults" class="flex items-center justify-center py-8">
              <div class="animate-spin rounded-full h-6 w-6 border-b-2 border-teal-600"></div>
              <span class="ml-2 text-gray-600">Đang tải...</span>
            </div>
            
            <!-- Exercise Results List -->
            <div v-else-if="exerciseResults.length > 0" class="space-y-3">
              <div 
                v-for="result in exerciseResults" 
                :key="result.id"
                class="flex items-center justify-between p-3 bg-gray-50 rounded-lg hover:bg-gray-100 transition-colors"
              >
                <div class="flex items-center space-x-3">
                  <div class="w-8 h-8 bg-gradient-to-br from-teal-400 to-teal-600 rounded-full flex items-center justify-center">
                    <svg class="w-4 h-4 text-white" fill="currentColor" viewBox="0 0 20 20">
                      <path fill-rule="evenodd" d="M6.267 3.455a3.066 3.066 0 001.745-.723 3.066 3.066 0 013.976 0 3.066 3.066 0 001.745.723 3.066 3.066 0 012.812 2.812c.051.643.304 1.254.723 1.745a3.066 3.066 0 010 3.976 3.066 3.066 0 00-.723 1.745 3.066 3.066 0 01-2.812 2.812 3.066 3.066 0 00-1.745.723 3.066 3.066 0 01-3.976 0 3.066 3.066 0 00-1.745-.723 3.066 3.066 0 01-2.812-2.812 3.066 3.066 0 00-.723-1.745 3.066 3.066 0 010-3.976 3.066 3.066 0 00.723-1.745 3.066 3.066 0 012.812-2.812zm7.44 5.252a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                    </svg>
                  </div>
                  <div>
                    <div class="text-sm font-medium text-gray-900">Bài tập #{{ result.exerciseId?.substring(0, 8) || 'N/A' }}</div>
                    <div class="text-xs text-gray-500">{{ formatDate(result.submittedAt) }}</div>
                  </div>
                </div>
                <div class="text-right">
                  <div :class="['text-sm font-bold', getScoreColor(result.score)]">
                    {{ result.score || 'N/A' }}/100
                  </div>
                  <div v-if="result.feedBackText" class="text-xs text-gray-500 max-w-32 truncate" :title="result.feedBackText">
                    {{ result.feedBackText }}
                  </div>
                </div>
              </div>
            </div>
            
            <!-- Empty State -->
            <div v-else class="text-center py-8">
              <svg class="w-12 h-12 text-gray-400 mx-auto mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
              <p class="text-gray-500 text-sm">Chưa có kết quả bài tập nào</p>
            </div>
          </div>

          <!-- Quick Actions -->
          <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6">
            <h3 class="text-lg font-bold text-gray-900 mb-4 flex items-center">
              <svg class="w-5 h-5 mr-2 text-teal-500" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M3 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1z" clip-rule="evenodd" />
              </svg>
              Thao tác nhanh
            </h3>
            
            <div class="space-y-3">
              <button @click="router.push('/account-settings')" class="w-full flex items-center justify-between p-3 text-left bg-gray-50 hover:bg-gray-100 rounded-lg transition-colors">
                <span class="text-sm font-medium text-gray-900">Cài đặt tài khoản</span>
                <svg class="w-4 h-4 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M11.49 3.17c-.38-1.56-2.6-1.56-2.98 0a1.532 1.532 0 01-2.286.948c-1.372-.836-2.942.734-2.106 2.106.54.886.061 2.042-.947 2.287-1.561.379-1.561 2.6 0 2.978a1.532 1.532 0 01.947 2.287c-.836 1.372.734 2.942 2.106 2.106a1.532 1.532 0 012.287.947c.379 1.561 2.6 1.561 2.978 0a1.533 1.533 0 012.287-.947c1.372.836 2.942-.734 2.106-2.106a1.533 1.533 0 01.947-2.287c1.561-.379 1.561-2.6 0-2.978a1.532 1.532 0 01-.947-2.287c.836-1.372-.734-2.942-2.106-2.106a1.532 1.532 0 01-2.287-.947zM10 13a3 3 0 100-6 3 3 0 000 6z" clip-rule="evenodd" />
                </svg>
              </button>
              
              <button 
                @click="handleLogout"
                class="w-full flex items-center justify-between p-3 text-left bg-red-50 hover:bg-red-100 rounded-lg transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <span class="text-sm font-medium text-red-700">
                  Đăng xuất
                </span>
                <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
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
  </div>
</template>

<script setup>
import { ref, reactive, onMounted, watch, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import NotificationToast from '../components/NotificationToast.vue'
import { getMyProfile, updateMyProfile } from '../services/userService'
import { updateAvatar } from '../services/avatarService'
import { getMyExerciseResults, getMyEnrolledCourses } from '../services/courseService'
import { removeToken } from '../stores/localStorage'
import { getToken } from '../stores/localStorage'

const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()
const editMode = ref(false)
const isLoading = ref(false)
const profileError = ref('')
const isSaving = ref(false)
const isUploadingAvatar = ref(false)
const countries = ref([])
const isLoadingCountries = ref(false)
const originalProfile = ref(null)
const enrolledCourses = ref([])
const isLoadingEnrolledCourses = ref(false)
const activeCourseTab = ref('all')

// Exercise results
const exerciseResults = ref([])
const isLoadingExerciseResults = ref(false)

// Completed courses
const completedCourses = ref([])
const isLoadingCompletedCourses = ref(false)

// Dynamic proficiency by language
const proficiencyOptions = computed(() => {
  const lang = userProfile.value?.targetLanguage || ''
  
  // Japanese proficiency levels
  if (lang === 'JAPANESE') {
    return [
      { value: 'N5', label: 'N5 - Cơ bản' },
      { value: 'N4', label: 'N4 - Sơ cấp' },
      { value: 'N3', label: 'N3 - Trung cấp' },
      { value: 'N2', label: 'N2 - Trung cao cấp' },
      { value: 'N1', label: 'N1 - Cao cấp' },
    ]
  }
  
  // English proficiency levels (CEFR + BEGINNER)
  if (lang === 'ENGLISH') {
    return [
      { value: 'BEGINNER', label: 'Người mới bắt đầu' },
      { value: 'A1', label: 'A1 - Cơ bản' },
      { value: 'A2', label: 'A2 - Sơ cấp' },
      { value: 'B1', label: 'B1 - Trung cấp' },
      { value: 'B2', label: 'B2 - Trung cao cấp' },
      { value: 'C1', label: 'C1 - Cao cấp' },
      { value: 'C2', label: 'C2 - Thành thạo' },
    ]
  }
  
  // Default (no language selected or other languages)
  return [
    { value: 'BEGINNER', label: 'Người mới bắt đầu' },
    { value: 'A1', label: 'A1 - Cơ bản' },
    { value: 'A2', label: 'A2 - Sơ cấp' },
    { value: 'B1', label: 'B1 - Trung cấp' },
    { value: 'B2', label: 'B2 - Trung cao cấp' },
    { value: 'C1', label: 'C1 - Cao cấp' },
    { value: 'C2', label: 'C2 - Thành thạo' },
  ]
})

// Format helpers
const formatDateOnly = (value) => {
  if (!value) return 'N/A'
  try {
    const date = new Date(value)
    if (isNaN(date.getTime())) return 'N/A'
    // format dd/MM/yyyy
    return date.toLocaleDateString('vi-VN', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric'
    })
  } catch {
    return 'N/A'
  }
}

const formatDate = (value) => {
  if (!value) return 'N/A'
  try {
    const date = new Date(value)
    if (isNaN(date.getTime())) return 'N/A'
    return date.toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit'
    })
  } catch {
    return 'N/A'
  }
}

const getScoreColor = (score) => {
  const numScore = parseInt(score) || 0
  if (numScore >= 80) return 'text-green-600'
  if (numScore >= 60) return 'text-yellow-600'
  return 'text-red-600'
}

// Computed properties
const completedCoursesCount = computed(() => {
  return completedCourses.value.length
})

// Computed properties for course filtering
const filteredCourses = computed(() => {
  if (!enrolledCourses.value || enrolledCourses.value.length === 0) return []
  
  switch (activeCourseTab.value) {
    case 'completed':
      return enrolledCourses.value.filter(course => course.status === 'Completed')
    case 'in-progress':
      return enrolledCourses.value.filter(course => 
        course.status === 'In Progress' || course.status === 'Enrolled'
      )
    case 'all':
    default:
      return enrolledCourses.value
  }
})

// Enrollment-based statistics
const enrollmentStats = computed(() => {
  const list = Array.isArray(enrolledCourses.value) ? enrolledCourses.value : []
  const total = list.length
  const completed = list.filter(c => c.status === 'Completed').length
  const inProgress = list.filter(c => c.status === 'In Progress' || c.status === 'Enrolled').length
  const avgProgress = total > 0
    ? Math.round(list.reduce((sum, c) => sum + (c.progress || 0), 0) / total)
    : 0
  return { total, completed, inProgress, avgProgress }
})

const courseTabStats = computed(() => {
  if (!enrolledCourses.value || enrolledCourses.value.length === 0) {
    return { all: 0, completed: 0, inProgress: 0 }
  }

  const completed = enrolledCourses.value.filter(course => course.status === 'Completed').length
  const inProgress = enrolledCourses.value.filter(course => 
    course.status === 'In Progress' || course.status === 'Enrolled'
  ).length

  return { all: enrolledCourses.value.length, completed, inProgress }
})

// Local cache keys and helpers
const PROFILE_CACHE_KEY = 'user_profile'
const saveCachedProfile = (profile) => {
  try {
    localStorage.setItem(PROFILE_CACHE_KEY, JSON.stringify(profile))
  } catch (error) {
    console.error('Failed to cache profile:', error)
  }
}
const loadCachedProfile = () => {
  try {
    const raw = localStorage.getItem(PROFILE_CACHE_KEY)
    return raw ? JSON.parse(raw) : null
  } catch (error) {
    console.error('Failed to load cached profile:', error)
    return null
  }
}
const clearCachedProfile = () => {
  try {
    localStorage.removeItem(PROFILE_CACHE_KEY)
  } catch (error) {
    console.error('Failed to clear cached profile:', error)
  }
}

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Mock data for DashboardHeader
const learningStreak = ref(12)

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  notificationStore.markAsRead(notification.id)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read')
  notificationStore.markAllAsRead()
}

const handleViewAllNotifications = () => {
  console.log('View all notifications')
}

const toggleNotifications = () => {
  console.log('Toggle notifications')
}

// Course navigation
const navigateToCourseDetail = (course) => {
  console.log('Navigating to course detail:', course)
  if (course.courseId) {
    console.log('Using courseId:', course.courseId)
    router.push(`/course/${course.courseId}`)
  } else {
    console.warn('Course ID not available for navigation:', course)
    showErrorNotification('Lỗi điều hướng', 'Không thể tìm thấy ID khóa học')
  }
}

// Fetch countries from REST Countries API
const fetchCountries = async () => {
  isLoadingCountries.value = true
  try {
    const response = await fetch('https://restcountries.com/v3.1/all?fields=name,cca2')
    if (!response.ok) {
      throw new Error('Failed to fetch countries')
    }
    const data = await response.json()
    
    // Sort countries by name and format them
    countries.value = data
      .sort((a, b) => a.name.common.localeCompare(b.name.common))
      .map(country => ({
        code: country.cca2,
        name: country.name.common,
      }))
  } catch (error) {
    console.error('Error fetching countries:', error)
    showErrorNotification('Lỗi tải danh sách quốc gia', 'Vui lòng thử lại sau.')
  } finally {
    isLoadingCountries.value = false
  }
}

const getUserProfile = async () => {
  isLoading.value = true
  profileError.value = ''
  
  try {
    const response = await getMyProfile()
    console.log('Profile API response:', response)
    
  if (response.code === 0 && response.result) {
      // Create a clean profile object with proper defaults for null values
      const apiData = response.result
      userProfile.value = {
        // Real data from API
        email: apiData.email || '',
        username: apiData.username || '',
        gender: apiData.gender || '',
        birthday: apiData.birthday || '',
        country: apiData.country || '',
        nativeLanguage: apiData.nativeLanguage || '',
        targetLanguage: apiData.targetLanguage || '',
        proficiencyLevel: apiData.proficiencyLevel || '',
        learningGoal: apiData.learningGoal || '',
        totalLearningHours: apiData.totalLearningHours || 0,
        aiProgressScore: apiData.aiProgressScore || 0,
        learningStreak: apiData.learningStreak || 0,
        avatarUrl: apiData.avatarUrl || '',
        createdAt: apiData.createdAt || '',
        coursesCompleted: apiData.coursesCompleted || 0,
        
        // Keep mock data for features not yet implemented in API
        membership: {
          type: 'Tư cách thành viên',
          description: 'Truy cập không giới hạn khóa học và tính năng',
          expiryDate: 'Ngày 31 tháng 12 năm 2026'
        },
        stats: {
          coursesCompleted: apiData.coursesCompleted || 0,
          totalHours: apiData.totalLearningHours || 0,
          currentStreak: apiData.learningStreak || 0,
          certificates: 0
        },
        recentCourses: [], // Will be populated by getMyEnrolledCourses
      }
      
      console.log('Updated userProfile with API data:', userProfile.value)
      // Set originalProfile snapshot from latest server data
      originalProfile.value = JSON.parse(JSON.stringify(userProfile.value))
      // Cache latest profile for reload persistence
      saveCachedProfile(userProfile.value)
      // Sync user store with latest server data
      try { userStore.updateUserProfile(userProfile.value) } catch (e) {}
    } else {
      console.warn('Profile API returned no data or error:', response)
      profileError.value = 'Không thể tải thông tin hồ sơ'
    }
  } catch (error) {
    console.error('Error fetching user profile:', error)
    profileError.value = 'Lỗi khi tải thông tin hồ sơ'
    // Keep existing mock data if API fails
  } finally {
    isLoading.value = false
  }
}

const getMyEnrolledCoursesData = async () => {
  isLoadingEnrolledCourses.value = true
  
  try {
    const response = await getMyEnrolledCourses()
    console.log('Enrolled courses API response:', response)
    
    if (response.code === 0 && response.result) {
      const coursesData = Array.isArray(response.result) ? response.result : [response.result]
      
      // Transform API data to match the expected format
      enrolledCourses.value = coursesData.map(course => ({
        id: course.id,
        title: course.courseTitle,
        instructor: 'Giảng viên', // Not provided in API response
        progress: course.status === 'COMPLETED' ? 100 : 0, // Calculate based on status
        status: course.status === 'COMPLETED' ? 'Completed' : 
                course.status === 'IN_PROGRESS' ? 'In Progress' : 
                course.status === 'ENROLLED' ? 'Enrolled' : course.status,
        enrolledAt: course.enrolledAt,
        completedAt: course.completedAt,
        courseId: course.courseId,
        userId: course.userId,
        userName: course.userName
      }))
      
      // Keep enrolledCourses separate from userProfile for better tab management
      // userProfile.value.recentCourses will be handled by filteredCourses computed property
      
      console.log('Updated enrolled courses:', enrolledCourses.value)
    } else {
      console.warn('Enrolled courses API returned no data or error:', response)
      // Keep mock data if API fails
    }
  } catch (error) {
    console.error('Error fetching enrolled courses:', error)
    // Keep mock data if API fails
  } finally {
    isLoadingEnrolledCourses.value = false
  }
}

// Mock user profile data
const userProfile = ref({
  coursesCompleted: 12,
  membership: {
    type: 'Thành viên',
    description: 'Truy cập không giới hạn khóa học và tính năng',
    expiryDate: 'December 31, 2025'
  },
  achievements: [
    {
      id: 1,
      title: 'First Steps',
      description: 'Completed your first course'
    },
    {
      id: 2,
      title: 'Week Warrior',
      description: '7-day learning streak'
    },
    {
      id: 3,
      title: 'Polyglot',
      description: 'Learning 3+ languages'
    },
    {
      id: 4,
      title: 'Perfect Score',
      description: '100% on 5 assessments'
    },
    {
      id: 5,
      title: 'Social Butterfly',
      description: 'Joined 10 study groups'
    }
  ]
})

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

const closeNotification = () => {
  showNotification.value = false
}

// Info toast helper for not-yet-available features
const showInfoNotification = (title, message) => {
  notificationData.value = {
    type: 'info',
    title,
    message
  }
  showNotification.value = true
}

const handleLogout = async () => {
  console.log('Logout clicked from Profile page')
  
  try {
    removeToken()
    clearCachedProfile()
    userStore.clearUser()
    showSuccessNotification('Đăng xuất thành công!', 'Bạn đã đăng xuất khỏi hệ thống.')
    
    // Redirect to login page after a short delay
    setTimeout(() => {
      router.push('/login')
    }, 1000)
  } catch (error) {
    console.error('Logout error:', error)
    showErrorNotification('Đăng xuất thất bại', 'Vui lòng thử lại.')
  }
}

// Build payload: use changed value; otherwise keep old/original value
const buildProfileUpdatePayload = () => {
  const current = userProfile.value || {}
  const original = originalProfile.value || {}

  const fields = [
    'email',
    'username',
    'gender',
    'birthday',
    'country',
    'nativeLanguage',
    'targetLanguage',
    'proficiencyLevel',
    'learningGoal',
    'accountStatus',
    'learningStreak',
  ]

  const payload = {}
  fields.forEach((key) => {
    const newVal = current[key]
    const oldVal = original[key]
    payload[key] = newVal !== undefined && newVal !== oldVal ? newVal : (oldVal !== undefined ? oldVal : newVal)
  })

  return payload
}

// Detect if any personal information fields have changed
const hasProfileChanges = () => {
  const current = userProfile.value || {}
  const original = originalProfile.value || {}

  const fields = [
    'email',
    'username',
    'gender',
    'birthday',
    'country',
    'nativeLanguage',
    'targetLanguage',
    'proficiencyLevel',
    'learningGoal',
    'accountStatus',
    'learningStreak',
  ]

  return fields.some((key) => {
    const newVal = current[key]
    const oldVal = original[key]
    return newVal !== oldVal
  })
}

const handleEditOrSave = async () => {
  if (!editMode.value) {
    // Enter edit mode
    editMode.value = true
    // Preload countries list when entering edit mode
    if (countries.value.length === 0) fetchCountries()
    return
  }

  // Save changes
  isSaving.value = true
  try {
    // Validation: If user updates target language, they must choose proficiency level
    const current = userProfile.value || {}
    const original = originalProfile.value || {}
    const targetLanguageChanged = current.targetLanguage !== original.targetLanguage
    const hasTargetLanguage = !!(current.targetLanguage && current.targetLanguage.trim())

    if (targetLanguageChanged && !hasTargetLanguage) {
      showErrorNotification('Thiếu thông tin bắt buộc', 'Vui lòng chọn ngôn ngữ đang học.')
      isSaving.value = false
      return
    }
    
    if ((targetLanguageChanged || hasTargetLanguage) && !current.proficiencyLevel) {
      showErrorNotification('Thiếu thông tin bắt buộc', 'Vui lòng chọn trình độ khi thay đổi ngôn ngữ đang học.')
      isSaving.value = false
      return
    }

    // If nothing changed, do not call API and revert values
    if (!hasProfileChanges()) {
      userProfile.value = JSON.parse(JSON.stringify(originalProfile.value))
      editMode.value = false
      isSaving.value = false
      return
    }

    const payload = buildProfileUpdatePayload()
    const response = await updateMyProfile(payload)
    if (response && response.code === 0) {
      showSuccessNotification('Đã lưu thay đổi', 'Hồ sơ của bạn đã được cập nhật.')
      // Update local state/original snapshot and cache
      // Merge server result if present, otherwise rely on current edited state
      if (response.result) {
        userProfile.value = { ...userProfile.value, ...response.result }
        // Update user store with new profile data
        userStore.updateUserProfile(response.result)
      }
      originalProfile.value = JSON.parse(JSON.stringify(userProfile.value))
      saveCachedProfile(userProfile.value)
      editMode.value = false
    } else {
      showErrorNotification('Lưu thay đổi thất bại', 'Vui lòng thử lại.')
    }
  } catch (error) {
    console.error('Update profile error:', error)
    showErrorNotification('Lưu thay đổi thất bại', 'Vui lòng thử lại.')
  } finally {
    isSaving.value = false
  }
}

// Avatar upload handler
const onAvatarSelected = async (event) => {
  const file = event?.target?.files?.[0]
  if (!file) return
  isUploadingAvatar.value = true
  try {
    const res = await updateAvatar(file)
    if (res && res.code === 0) {
      const newUrl = res?.result?.avatarUrl || res?.result?.url || res?.result
      if (newUrl) {
        userProfile.value.avatarUrl = newUrl
        // Update user store with new avatar
        userStore.updateUserProfile({ avatarUrl: newUrl })
      }
      saveCachedProfile(userProfile.value)
      originalProfile.value = JSON.parse(JSON.stringify(userProfile.value))
      showSuccessNotification('Cập nhật ảnh đại diện', 'Ảnh đại diện đã được thay đổi.')
    } else {
      showErrorNotification('Cập nhật ảnh đại diện thất bại', 'Vui lòng thử lại.')
    }
  } catch (e) {
    console.error('Upload avatar error:', e)
    showErrorNotification('Cập nhật ảnh đại diện thất bại', 'Vui lòng thử lại.')
  } finally {
    isUploadingAvatar.value = false
    // clear input value so selecting same file again triggers change
    if (event?.target) event.target.value = ''
  }
}

// Watch for edit mode changes to fetch countries when needed
watch(editMode, (newValue) => {
  if (newValue && countries.value.length === 0) {
    fetchCountries()
  }
})

// Ensure proficiency value stays valid when language changes
watch(() => userProfile.value?.targetLanguage, (newLanguage, oldLanguage) => {
  // Reset proficiency level when language changes
  if (newLanguage !== oldLanguage && userProfile.value) {
    userProfile.value.proficiencyLevel = ''
  }
  
  // Also check if current proficiency is valid for new language
  const current = userProfile.value?.proficiencyLevel || ''
  const valid = proficiencyOptions.value.some(o => o.value === current)
  if (!valid && userProfile.value) {
    userProfile.value.proficiencyLevel = ''
  }
})

// Initialize auth on mount
// Load exercise results
const loadExerciseResults = async () => {
  try {
    isLoadingExerciseResults.value = true
    const response = await getMyExerciseResults()
    
    // Handle API response structure: { code: 0, result: [...] }
    if (response && response.code === 0 && response.result) {
      exerciseResults.value = Array.isArray(response.result) ? response.result.slice(0, 5) : [response.result]
    } else if (response && response.data) {
      exerciseResults.value = Array.isArray(response.data) ? response.data.slice(0, 5) : [response.data]
    } else if (Array.isArray(response)) {
      exerciseResults.value = response.slice(0, 5)
    } else {
      console.warn('Unexpected response structure:', response)
      exerciseResults.value = []
    }
    
  } catch (error) {
    console.error('Error loading exercise results:', error)
    exerciseResults.value = []
  } finally {
    isLoadingExerciseResults.value = false
  }
}

// Load completed courses
const loadCompletedCourses = async () => {
  try {
    isLoadingCompletedCourses.value = true
    const response = await getMyEnrolledCourses()
    
    // Handle API response structure: { code: 0, result: [...] }
    if (response && response.code === 0 && response.result) {
      const allCourses = Array.isArray(response.result) ? response.result : [response.result]
      // Filter only completed courses
      completedCourses.value = allCourses.filter(course => course.status === 'COMPLETED')
    } else if (response && response.data) {
      const allCourses = Array.isArray(response.data) ? response.data : [response.data]
      completedCourses.value = allCourses.filter(course => course.status === 'COMPLETED')
    } else if (Array.isArray(response)) {
      completedCourses.value = response.filter(course => course.status === 'COMPLETED')
    } else {
      console.warn('Unexpected response structure:', response)
      completedCourses.value = []
    }
    
  } catch (error) {
    console.error('Error loading completed courses:', error)
    completedCourses.value = []
  } finally {
    isLoadingCompletedCourses.value = false
  }
}

onMounted(async () => {
  console.log('Profile page mounted')
  
  // Always fetch latest profile from API when authenticated to ensure UI reflects server data
  if (getToken()) {
    // Prefill with store data (non-blocking), then fetch authoritative data
    if (userStore.user) {
      userProfile.value = { ...userProfile.value, ...userStore.user }
      originalProfile.value = JSON.parse(JSON.stringify(userProfile.value))
    }
    console.log('Fetching user profile...')
    await getUserProfile()
  } else {
    console.log('User not authenticated, skipping profile fetch')
  }
  
  // Always fetch enrolled courses, completed courses and exercise results if user is authenticated
  if (getToken()) {
    console.log('Fetching enrolled courses...')
    await getMyEnrolledCoursesData()
    
    console.log('Fetching completed courses...')
    await loadCompletedCourses()
    
    console.log('Fetching exercise results...')
    await loadExerciseResults()
  }
})
</script>

<style scoped>
/* Custom animations */
@keyframes fade-in {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slide-up {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.animate-fade-in {
  animation: fade-in 0.6s ease-out;
}

.animate-slide-up {
  animation: slide-up 0.6s ease-out;
}
</style>
