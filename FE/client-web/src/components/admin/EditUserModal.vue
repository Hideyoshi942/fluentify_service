<template>
  <div v-if="show" class="fixed inset-0 z-50 flex items-center justify-center p-4">
    <div class="absolute inset-0 bg-black/60 backdrop-blur-sm" @click="onBackdropClick"></div>
    <div class="relative bg-white rounded-xl shadow-2xl w-full max-w-6xl mx-auto max-h-[90vh] flex flex-col">
      <!-- Header -->
      <div class="px-8 py-6 border-b border-gray-100 bg-gradient-to-r from-teal-50 to-blue-50">
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4">
            <!-- User Avatar -->
            <div class="relative group">
              <input
                ref="avatarFileInput"
                type="file"
                accept="image/*"
                @change="handleAvatarFileSelect"
                class="hidden"
              />
              <button 
                @click="handleAvatarClick"
                :disabled="isLoading || isUploadingAvatar"
                :class="[
                  'relative block w-16 h-16 rounded-full border-4 border-white shadow-lg transition-all duration-200 focus:outline-none focus:ring-2 focus:ring-teal-500 focus:ring-offset-2',
                  !isLoading && !isUploadingAvatar && 'hover:scale-105 hover:shadow-xl cursor-pointer',
                  (isLoading || isUploadingAvatar) && 'cursor-not-allowed opacity-75'
                ]"
              >
                <div v-if="isLoading" class="w-full h-full rounded-full bg-gray-200 flex items-center justify-center">
                  <svg class="animate-spin h-6 w-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                  </svg>
                </div>
                <img 
                  v-else-if="form.avatarUrl && !avatarError" 
                  :src="form.avatarUrl" 
                  :alt="form.username"
                  class="w-full h-full rounded-full object-cover"
                  @error="handleAvatarError"
                />
                <div v-else class="w-full h-full rounded-full bg-gradient-to-br from-teal-400 to-blue-500 flex items-center justify-center">
                  <span class="text-white text-xl font-bold">{{ getUserInitial() }}</span>
                </div>
              </button>
              
              <!-- Upload overlay -->
              <div v-if="isUploadingAvatar" class="absolute inset-0 bg-black bg-opacity-50 rounded-full flex items-center justify-center pointer-events-none">
                <svg class="animate-spin h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                </svg>
              </div>
              
              <!-- Hover overlay -->
              <div v-if="!isLoading && !isUploadingAvatar" class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-30 rounded-full flex items-center justify-center transition-all duration-200 pointer-events-none">
                <svg class="h-6 w-6 text-white opacity-0 group-hover:opacity-100 transition-opacity duration-200" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
                </svg>
              </div>
            </div>
            <div>
              <h3 class="text-2xl font-bold text-gray-900">Chỉnh sửa người dùng</h3>
              <p class="text-sm text-gray-600 mt-1">{{ form.email }}</p>
              <div class="flex items-center space-x-2 mt-2">
                <span class="text-xs text-gray-500">ID: {{ form.id }}</span>
                <span :class="[
                  'inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium',
                  form.emailVerified ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'
                ]">
                  {{ form.emailVerified ? 'Đã xác thực' : 'Chưa xác thực' }}
                </span>
              </div>
            </div>
          </div>
          

          
          <button class="text-gray-400 hover:text-gray-600 transition-colors duration-200 p-2 rounded-full hover:bg-gray-100" @click="$emit('close')">
            <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd"/>
            </svg>
          </button>
        </div>
      </div>

      <!-- Content -->
      <div class="px-8 py-6 space-y-6 overflow-y-auto flex-1">
        <!-- Loading State -->
        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <div class="flex items-center space-x-3">
            <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
            </svg>
            <span class="text-gray-600">Đang tải thông tin người dùng...</span>
          </div>
        </div>

        <!-- Form Content -->
        <div v-else class="space-y-6">
          <!-- User ID and Avatar Section -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-teal-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M10 9a3 3 0 100-6 3 3 0 000 6zm-7 9a7 7 0 1114 0H3z" clip-rule="evenodd"/>
              </svg>
              Thông tin tài khoản
            </h4>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Email</label>
                <input 
                  :value="form.email" 
                  type="email" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg bg-gray-50 text-gray-600"
                  disabled
                >
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Tên người dùng</label>
                <input 
                  v-model="form.username" 
                  type="text" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-white"
                  placeholder="Nhập tên người dùng"
                >
              </div>
              <div class="md:col-span-2 flex items-center space-x-4">
                <div class="flex items-center space-x-3">
                  <label for="emailVerified" class="text-sm font-medium text-gray-700">Email đã xác thực</label>
                  <button
                    @click="form.emailVerified = !form.emailVerified"
                    type="button"
                    :class="[
                      'relative inline-flex h-6 w-11 items-center rounded-full transition-colors focus:outline-none focus:ring-2 focus:ring-teal-500 focus:ring-offset-2',
                      form.emailVerified ? 'bg-teal-600' : 'bg-gray-200'
                    ]"
                  >
                    <span
                      :class="[
                        'inline-block h-4 w-4 transform rounded-full bg-white transition-transform',
                        form.emailVerified ? 'translate-x-6' : 'translate-x-1'
                      ]"
                    ></span>
                  </button>
                  <span class="text-sm text-gray-500">
                    {{ form.emailVerified ? 'Đã xác thực' : 'Chưa xác thực' }}
                  </span>
                </div>
              </div>
            </div>
          </div>



          <!-- Personal Information Section -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-blue-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M7 2a1 1 0 011 1v1h3a1 1 0 110 2H9.578a18.87 18.87 0 01-1.724 4.674c-.29.61-.373 1.25-.275 1.88a1.768 1.768 0 01-.174 1.196H9a1 1 0 110 2H8a1 1 0 01-1-1v-1H5a1 1 0 110-2h1.072c.295-.456.491-.948.607-1.442a.706.706 0 00-.149-.361C5.995 7.228 5.999 7.114 6 7v1a1 1 0 11-2 0V6a1 1 0 011-1z" clip-rule="evenodd"/>
              </svg>
              Thông tin cá nhân
            </h4>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Giới tính</label>
                <div class="relative">
                  <select 
                    v-model="form.gender" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="Male">Nam</option>
                    <option value="Female">Nữ</option>
                    <option value="Other">Khác</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngày sinh</label>
                <input 
                  v-model="form.birthday" 
                  type="date" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-white"
                >
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Quốc gia</label>
                <div class="relative">
                  <select 
                    v-model="form.country" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white" 
                    :disabled="isLoadingCountries"
                  >
                    <option value="">Chưa chọn</option>
                    <option v-if="isLoadingCountries" value="" disabled>Đang tải danh sách quốc gia...</option>
                    <option v-for="country in countries" :key="country.name" :value="country.name">
                      {{ country.name }}
                    </option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg v-if="isLoadingCountries" class="h-5 w-5 text-gray-400 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                    </svg>
                    <svg v-else class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngày tạo hồ sơ</label>
                <input 
                  :value="formattedCreatedAt" 
                  type="text" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg bg-gray-50 text-gray-600" 
                  disabled
                >
              </div>
            </div>
          </div>

          <!-- Language Information Section -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-purple-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M12.316 3.051a1 1 0 01.633 1.265l-4 12a1 1 0 11-1.898-.632l4-12a1 1 0 011.265-.633zM5.707 6.293a1 1 0 010 1.414L3.414 10l2.293 2.293a1 1 0 11-1.414 1.414l-3-3a1 1 0 010-1.414l3-3a1 1 0 011.414 0zm8.586 0a1 1 0 011.414 0l3 3a1 1 0 010 1.414l-3 3a1 1 0 11-1.414-1.414L16.586 10l-2.293-2.293a1 1 0 010-1.414z" clip-rule="evenodd"/>
              </svg>
              Thông tin ngôn ngữ
            </h4>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngôn ngữ mẹ đẻ</label>
                <div class="relative">
                  <select 
                    v-model="form.nativeLanguage" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="vi">Tiếng Việt</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Ngôn ngữ đang học</label>
                <div class="relative">
                  <select 
                    v-model="form.targetLanguage" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="en">English</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Learning Statistics Section -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-green-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path d="M2 10a8 8 0 018-8v8h8a8 8 0 11-16 0z"/>
                <path d="M12 2.252A8.014 8.014 0 0117.748 8H12V2.252z"/>
              </svg>
              Thống kê học tập
            </h4>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Trình độ</label>
                <div class="relative">
                  <select 
                    v-model="form.proficiencyLevel" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="A1">A1 - Sơ cấp</option>
                    <option value="A2">A2 - Sơ cấp</option>
                    <option value="B1">B1 - Trung cấp</option>
                    <option value="B2">B2 - Trung cấp</option>
                    <option value="C1">C1 - Cao cấp</option>
                    <option value="C2">C2 - Cao cấp</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Mục tiêu học tập</label>
                <div class="relative">
                  <select 
                    v-model="form.learningGoal" 
                    class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 appearance-none pr-10 bg-white"
                  >
                    <option value="">Chưa chọn</option>
                    <option value="Giao tiếp cơ bản">Giao tiếp cơ bản</option>
                    <option value="Thi lấy chứng chỉ">Thi lấy chứng chỉ</option>
                    <option value="Du lịch">Du lịch</option>
                    <option value="Công việc">Công việc</option>
                    <option value="Học tập">Học tập</option>
                    <option value="Sở thích cá nhân">Sở thích cá nhân</option>
                  </select>
                  <div class="absolute inset-y-0 right-0 flex items-center pr-3 pointer-events-none">
                    <svg class="h-5 w-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                    </svg>
                  </div>
                </div>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Giờ học tích lũy</label>
                <input 
                  v-model.number="form.totalLearningHours" 
                  type="number" 
                  min="0" 
                  step="0.1" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-white"
                  placeholder="0.0"
                >
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Điểm AI</label>
                <input 
                  v-model.number="form.aiProgressScore" 
                  type="number" 
                  step="0.01" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-white"
                  placeholder="0.00"
                >
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-2">Chuỗi ngày học</label>
                <input 
                  v-model.number="form.learningStreak" 
                  type="number" 
                  min="0" 
                  class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200 bg-white"
                  placeholder="0"
                >
              </div>
            </div>
          </div>

          <!-- Set Password Section -->
          <div class="bg-white rounded-lg border border-gray-200 p-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4 flex items-center">
              <svg class="h-5 w-5 text-red-600 mr-2" fill="currentColor" viewBox="0 0 20 20">
                <path fill-rule="evenodd" d="M5 9V7a5 5 0 0110 0v2a2 2 0 012 2v5a2 2 0 01-2 2H5a2 2 0 01-2-2v-5a2 2 0 012-2zm8-2v2H7V7a3 3 0 016 0z" clip-rule="evenodd" />
              </svg>
              Đặt mật khẩu cho người dùng
            </h4>
            <div class="space-y-4">
              <div class="bg-yellow-50 border border-yellow-200 rounded-lg p-4">
                <div class="flex items-start">
                  <svg class="h-5 w-5 text-yellow-600 mt-0.5 mr-2" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd" />
                  </svg>
                  <div>
                    <h5 class="text-sm font-medium text-yellow-800">Lưu ý quan trọng</h5>
                    <p class="text-sm text-yellow-700 mt-1">
                      Hành động này sẽ đặt lại mật khẩu của người dùng. Người dùng sẽ cần sử dụng mật khẩu mới này để đăng nhập.
                    </p>
                  </div>
                </div>
              </div>
              
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-2">Mật khẩu mới</label>
                  <div class="relative">
                    <input
                      v-model="passwordForm.newPassword"
                      :type="showNewPassword ? 'text' : 'password'"
                      class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                      :class="{ 'border-red-300 focus:ring-red-500': passwordErrors.newPassword }"
                      placeholder="Nhập mật khẩu mới"
                    />
                    <button
                      type="button"
                      @click="showNewPassword = !showNewPassword"
                      class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                    >
                      <svg v-if="showNewPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                        <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                        <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                      </svg>
                      <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                        <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                      </svg>
                    </button>
                  </div>
                  <p v-if="passwordErrors.newPassword" class="text-red-500 text-xs mt-1">{{ passwordErrors.newPassword }}</p>
                </div>

                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-2">Xác nhận mật khẩu mới</label>
                  <div class="relative">
                    <input
                      v-model="passwordForm.confirmPassword"
                      :type="showConfirmPassword ? 'text' : 'password'"
                      class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500 transition-all duration-200"
                      :class="{ 'border-red-300 focus:ring-red-500': passwordErrors.confirmPassword }"
                      placeholder="Nhập lại mật khẩu mới"
                    />
                    <button
                      type="button"
                      @click="showConfirmPassword = !showConfirmPassword"
                      class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                    >
                      <svg v-if="showConfirmPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                        <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                        <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                      </svg>
                      <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                        <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                      </svg>
                    </button>
                  </div>
                  <p v-if="passwordErrors.confirmPassword" class="text-red-500 text-xs mt-1">{{ passwordErrors.confirmPassword }}</p>
                </div>
              </div>

              <div class="flex justify-end">
                <button
                  @click="handleSetPassword"
                  :disabled="isSettingPassword || !passwordForm.newPassword || !passwordForm.confirmPassword"
                  class="px-6 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 disabled:bg-gray-400 disabled:cursor-not-allowed transition-colors flex items-center space-x-2"
                >
                  <svg v-if="isSettingPassword" class="animate-spin h-4 w-4" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  <span>{{ isSettingPassword ? 'Đang đặt mật khẩu...' : 'Đặt mật khẩu' }}</span>
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Footer -->
      <div class="px-8 py-6 border-t border-gray-100 bg-gray-50 flex justify-end space-x-3 flex-shrink-0">
        <button @click="$emit('cancel')" class="px-6 py-3 rounded-lg bg-white text-gray-700 hover:bg-gray-50 border border-gray-300 transition-all duration-200 font-medium flex items-center space-x-2">
          <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
          </svg>
          <span>Hủy</span>
        </button>
        <button 
          @click="onSave" 
          :disabled="isSaving || !hasUnsavedChanges"
          class="px-6 py-3 rounded-lg bg-gradient-to-r from-teal-600 to-blue-600 text-white hover:from-teal-700 hover:to-blue-700 transition-all duration-200 font-medium shadow-lg hover:shadow-xl flex items-center space-x-2 disabled:opacity-50 disabled:cursor-not-allowed"
        >
          <svg v-if="isSaving" class="h-5 w-5 animate-spin" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
          </svg>
          <svg v-else class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
          </svg>
          <span>{{ isSaving ? 'Đang lưu...' : 'Lưu thông tin' }}</span>
        </button>
      </div>
    </div>
  </div>
</template>

<script setup>
import { reactive, watch, computed, ref } from 'vue'
import { getProfileByAccountId, updateMyProfile, updateUserProfileAvatar, setUserPassword } from '../../services/userService'
import { UpdateUserProfileRequest } from '../../dto/requests/user/updateUserProfileRequest'
import { SetPasswordRequest } from '../../dto/requests/auth/setPasswordRequest'

const props = defineProps({
  show: { type: Boolean, default: false },
  user: { type: Object, default: null },
})

const emit = defineEmits(['save', 'cancel', 'close', 'avatar-updated'])

const isLoading = ref(false)
const isSaving = ref(false)
const isUploadingAvatar = ref(false)
const profileData = ref(null)
const countries = ref([])
const isLoadingCountries = ref(false)

// Password form state
const isSettingPassword = ref(false)
const passwordForm = reactive({
  newPassword: '',
  confirmPassword: ''
})
const showNewPassword = ref(false)
const showConfirmPassword = ref(false)
const passwordErrors = reactive({
  newPassword: '',
  confirmPassword: ''
})
const originalData = ref(null)
const avatarFileInput = ref(null)
const avatarError = ref(false)

const form = reactive({
  id: '',
  email: '',
  username: '',
  gender: '',
  avatarUrl: '',
  birthday: '',
  country: '',
  nativeLanguage: '',
  targetLanguage: '',
  proficiencyLevel: '',
  learningGoal: '',
  totalLearningHours: 0,
  aiProgressScore: null,
  learningStreak: 0,
  createdAt: '',
  emailVerified: false,
})

watch(() => props.user, async (u) => {
  if (u) {
    // Set basic account data first
    form.id = u.id || ''
    form.email = u.email || ''
    form.username = u.username || u.displayName || ''
    form.emailVerified = !!u.emailVerified
    avatarError.value = false
    
    // Fetch countries if not already loaded
    if (countries.value.length === 0) {
      await fetchCountries()
    }
    
    // Fetch detailed profile data from API
    try {
      isLoading.value = true
      const response = await getProfileByAccountId(u.id)
      
      if (response.code === 0 && response.result) {
        const profile = response.result
        profileData.value = profile
        
        // Update form with profile data
        form.gender = profile.gender || ''
        form.avatarUrl = profile.avatarUrl || ''
        form.birthday = profile.birthday || ''
        form.country = profile.country || ''
        form.nativeLanguage = profile.nativeLanguage || ''
        form.targetLanguage = profile.targetLanguage || ''
        form.proficiencyLevel = profile.proficiencyLevel || ''
        form.learningGoal = profile.learningGoal || ''
        form.totalLearningHours = Number(profile.totalLearningHours || 0)
        form.aiProgressScore = profile.aiProgressScore !== null ? Number(profile.aiProgressScore) : null
        form.learningStreak = Number(profile.learningStreak || 0)
        form.createdAt = profile.createdAt || ''
        
        // Store original data for comparison
        originalData.value = {
          gender: form.gender,
          avatarUrl: form.avatarUrl,
          birthday: form.birthday,
          country: form.country,
          nativeLanguage: form.nativeLanguage,
          targetLanguage: form.targetLanguage,
          proficiencyLevel: form.proficiencyLevel,
          learningGoal: form.learningGoal,
          totalLearningHours: form.totalLearningHours,
          aiProgressScore: form.aiProgressScore,
          learningStreak: form.learningStreak,
          emailVerified: form.emailVerified
        }
      } else {
        console.warn('Failed to fetch user profile:', response)
      }
    } catch (error) {
      console.error('Error fetching user profile:', error)
    } finally {
      isLoading.value = false
    }
  }
}, { immediate: true })

const formattedCreatedAt = computed(() => {
  if (!form.createdAt) return 'Chưa có'
  try {
    const d = typeof form.createdAt === 'string' ? new Date(form.createdAt) : form.createdAt
    return d.toLocaleString('vi-VN')
  } catch { 
    return 'Chưa có' 
  }
})

const hasUnsavedChanges = computed(() => hasChanges())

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
  } finally {
    isLoadingCountries.value = false
  }
}

const onBackdropClick = () => emit('close')

const hasChanges = () => {
  if (!originalData.value) return false
  
  return (
    form.gender !== originalData.value.gender ||
    form.birthday !== originalData.value.birthday ||
    form.country !== originalData.value.country ||
    form.nativeLanguage !== originalData.value.nativeLanguage ||
    form.targetLanguage !== originalData.value.targetLanguage ||
    form.proficiencyLevel !== originalData.value.proficiencyLevel ||
    form.learningGoal !== originalData.value.learningGoal ||
    form.totalLearningHours !== originalData.value.totalLearningHours ||
    form.aiProgressScore !== originalData.value.aiProgressScore ||
    form.learningStreak !== originalData.value.learningStreak ||
    form.emailVerified !== originalData.value.emailVerified
  )
}

const onSave = async () => {
  // Check if there are any changes to profile data (excluding avatar)
  if (!hasChanges()) {
    // No changes, just close the modal
    emit('cancel')
    return
  }
  
  try {
    isSaving.value = true
    
    // Create UpdateUserProfileRequest (excluding avatar - it's handled separately)
    const updateRequest = new UpdateUserProfileRequest({
      email: form.email,
      username: form.username,
      gender: form.gender,
      birthday: form.birthday,
      country: form.country,
      nativeLanguage: form.nativeLanguage,
      targetLanguage: form.targetLanguage,
      proficiencyLevel: form.proficiencyLevel,
      learningGoal: form.learningGoal,
      accountStatus: form.emailVerified ? 'ACTIVE' : 'INACTIVE',
      learningStreak: form.learningStreak,
      totalLearningHours: form.totalLearningHours,
      aiProgressScore: form.aiProgressScore,
    })
    
    // Call API to update user profile (avatar is already uploaded separately)
    const response = await updateMyProfile(updateRequest)
    
    if (response.code === 0) {
      // Success - emit save event with updated data
      emit('save', { ...form })
    } else {
      // Handle error
      console.error('Failed to update user profile:', response)
      // You can add toast notification here
    }
  } catch (error) {
    console.error('Error updating user profile:', error)
    // You can add toast notification here
  } finally {
    isSaving.value = false
  }
}

const getUserInitial = () => {
  const name = form.username || form.email || ''
  return name.charAt(0).toUpperCase()
}

const handleAvatarError = (event) => {
  avatarError.value = true
  event.target.style.display = 'none'
}

const handleAvatarClick = () => {
  console.log('Avatar clicked!', { 
    isLoading: isLoading.value, 
    isUploadingAvatar: isUploadingAvatar.value, 
    hasRef: !!avatarFileInput.value,
    avatarError: avatarError.value
  })
  
  if (isLoading.value || isUploadingAvatar.value) {
    console.log('Avatar click blocked - loading or uploading')
    return
  }
  
  if (!avatarFileInput.value) {
    console.log('Avatar click blocked - no file input ref')
    return
  }
  
  console.log('Triggering file input click')
  avatarFileInput.value.click()
}

const handleAvatarFileSelect = async (event) => {
  console.log('File selected:', event.target.files)
  const file = event.target.files[0]
  if (file) {
    // Validate file type
    if (!file.type.startsWith('image/')) {
      alert('Vui lòng chọn file ảnh hợp lệ')
      return
    }
    
    // Validate file size (5MB)
    if (file.size > 5 * 1024 * 1024) {
      alert('File ảnh không được lớn hơn 5MB')
      return
    }
    
    // Auto upload immediately
    try {
      isUploadingAvatar.value = true
      console.log('Auto uploading avatar:', file.name)
      
      // Call API to upload avatar with email and file
      const response = await updateUserProfileAvatar(form.email, file)
      
      console.log('Avatar upload response:', response)
      
      if (response.code === 0) {
        // Update avatar URL in form
        if (response.result && response.result.avatarUrl) {
          form.avatarUrl = response.result.avatarUrl
          avatarError.value = false // Reset error state
          
          // Emit event to update parent component
          emit('avatar-updated', {
            id: form.id,
            avatarUrl: response.result.avatarUrl
          })
          
          console.log('Avatar URL updated to:', response.result.avatarUrl)
          
          // Also reload user profile to ensure data consistency
          emit('reload-profile', form.id)
        } else {
          console.warn('No avatarUrl in response result:', response.result)
        }
        
        console.log('Avatar uploaded successfully')
      } else {
        console.error('Failed to upload avatar:', response)
        alert('Tải lên ảnh thất bại')
      }
    } catch (error) {
      console.error('Error uploading avatar:', error)
      alert('Có lỗi xảy ra khi tải lên ảnh')
    } finally {
      isUploadingAvatar.value = false
      // Clear file input
      if (avatarFileInput.value) {
        avatarFileInput.value.value = ''
      }
    }
  }
}

// Password functions
const validatePasswordForm = () => {
  let isValid = true
  
  // Reset errors
  passwordErrors.newPassword = ''
  passwordErrors.confirmPassword = ''
  
  // Validate new password
  if (!passwordForm.newPassword) {
    passwordErrors.newPassword = 'Vui lòng nhập mật khẩu mới'
    isValid = false
  } else if (passwordForm.newPassword.length < 8) {
    passwordErrors.newPassword = 'Mật khẩu phải có ít nhất 8 ký tự'
    isValid = false
  }
  
  // Validate confirm password
  if (!passwordForm.confirmPassword) {
    passwordErrors.confirmPassword = 'Vui lòng xác nhận mật khẩu mới'
    isValid = false
  } else if (passwordForm.newPassword !== passwordForm.confirmPassword) {
    passwordErrors.confirmPassword = 'Mật khẩu xác nhận không khớp'
    isValid = false
  }
  
  return isValid
}

const resetPasswordForm = () => {
  passwordForm.newPassword = ''
  passwordForm.confirmPassword = ''
  passwordErrors.newPassword = ''
  passwordErrors.confirmPassword = ''
  showNewPassword.value = false
  showConfirmPassword.value = false
}

const handleSetPassword = async () => {
  if (!validatePasswordForm()) {
    return
  }
  
  isSettingPassword.value = true
  
  try {
    const setPasswordRequest = new SetPasswordRequest(
      form.email,
      passwordForm.newPassword
    )
    
    const response = await setUserPassword(setPasswordRequest)
    
    if (response && response.code === 0) {
      // Show success message
      alert('Đặt mật khẩu thành công!')
      resetPasswordForm()
    } else {
      alert('Đặt mật khẩu thất bại: ' + (response?.message || 'Có lỗi xảy ra'))
    }
  } catch (error) {
    console.error('Set password error:', error)
    const errorMessage = error?.response?.data?.message || 'Có lỗi xảy ra. Vui lòng thử lại.'
    alert('Đặt mật khẩu thất bại: ' + errorMessage)
  } finally {
    isSettingPassword.value = false
  }
}

// Reset password form when modal opens/closes
watch(() => props.show, (newVal) => {
  if (newVal) {
    resetPasswordForm()
  }
})

</script>


