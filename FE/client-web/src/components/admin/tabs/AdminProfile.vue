<template>
  <div class="space-y-6">
    <!-- Page Header -->
    <div class="flex justify-between items-center">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Hồ sơ quản trị viên</h1>
        <p class="text-gray-600">Quản lý thông tin cá nhân và cài đặt tài khoản</p>
      </div>
             <button @click="saveProfile" :disabled="isSaving || !hasChanges()" class="bg-teal-600 hover:bg-teal-700 disabled:bg-gray-400 text-white px-4 py-2 rounded-lg font-medium transition-colors">
        <svg v-if="isSaving" class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <svg v-else class="w-5 h-5 inline mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
        </svg>
        {{ isSaving ? 'Đang lưu...' : 'Lưu thay đổi' }}
      </button>
    </div>

    <!-- Profile Overview -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Thông tin cá nhân</h2>
      </div>
      <div class="p-6">
        <div class="flex items-start space-x-6">
          <!-- Avatar Section -->
          <div class="flex-shrink-0">
            <div class="relative group">
              <!-- Avatar Image or Fallback -->
              <div v-if="profile.avatarUrl && !avatarError" class="h-24 w-24 rounded-full overflow-hidden border-2 border-gray-200">
                <img 
                  :src="profile.avatarUrl" 
                  :alt="profile.name"
                  class="h-full w-full object-cover"
                  @error="handleAvatarError"
                />
              </div>
              <div v-else class="h-24 w-24 rounded-full bg-gradient-to-br from-teal-400 to-teal-600 flex items-center justify-center">
                <span class="text-white text-2xl font-bold">{{ getUserInitial(profile.name) }}</span>
              </div>
              
              <!-- Upload Overlay -->
              <div v-if="!isUploadingAvatar" class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-30 rounded-full flex items-center justify-center transition-all duration-200 cursor-pointer" @click="handleAvatarClick">
                <svg class="h-8 w-8 text-white opacity-0 group-hover:opacity-100 transition-opacity duration-200" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12"></path>
                </svg>
              </div>
              
              <!-- Loading Overlay -->
              <div v-if="isUploadingAvatar" class="absolute inset-0 bg-black bg-opacity-50 rounded-full flex items-center justify-center">
                <svg class="animate-spin h-8 w-8 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15"></path>
                </svg>
              </div>
            </div>
            
            <!-- Hidden File Input -->
            <input 
              ref="avatarFileInput"
              type="file" 
              accept="image/*" 
              class="hidden" 
              @change="handleAvatarFileSelect"
            />
            
            <p class="text-xs text-gray-500 mt-2 text-center">Nhấp để thay đổi</p>
          </div>

          <!-- Profile Form -->
          <div class="flex-1 space-y-4">
            <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Họ và tên</label>
                <input 
                  v-model="profile.name" 
                  type="text" 
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  placeholder="Nhập họ và tên"
                />
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Email</label>
                                 <input 
                   v-model="profile.email" 
                   type="email" 
                   class="w-full px-3 py-2 border border-gray-300 rounded-lg bg-gray-100 text-gray-600"
                   placeholder="Nhập email"
                   disabled
                 />
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Ngày sinh</label>
                <input 
                  v-model="profile.birthday" 
                  type="date" 
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  placeholder="Nhập ngày sinh"
                  :max="new Date().toISOString().split('T')[0]"
                />
                <p class="text-xs text-gray-500 mt-1">Để trống nếu không muốn cập nhật ngày sinh</p>
              </div>
              <div>
                <label class="block text-sm font-medium text-gray-700 mb-1">Quốc gia</label>
                <select 
                  v-model="profile.country" 
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                >
                  <option value="">Chọn quốc gia</option>
                  <option v-for="country in countries" :key="country.code" :value="country.name">
                    {{ country.name }}
                  </option>
                </select>
              </div>
            </div>
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Ngày tham gia</label>
              <input 
                v-model="profile.createdAt" 
                type="date" 
                class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập ngày tham gia" 
                disabled
              ></input>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Security Settings -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Bảo mật</h2>
      </div>
      <div class="p-6 space-y-4">
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Đổi mật khẩu</h3>
            <p class="text-sm text-gray-500">Cập nhật mật khẩu để bảo vệ tài khoản</p>
          </div>
          <button @click="openChangePasswordModal" class="text-teal-600 hover:text-teal-700 text-sm font-medium">
            Thay đổi
          </button>
        </div>
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Xác thực hai yếu tố</h3>
            <p class="text-sm text-gray-500">Bảo mật tài khoản với mã xác thực</p>
          </div>
          <button @click="showFeatureNotification('two-factor')" class="text-teal-600 hover:text-teal-700 text-sm font-medium">
            Thiết lập
          </button>
        </div>
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Phiên đăng nhập</h3>
            <p class="text-sm text-gray-500">Quản lý các thiết bị đã đăng nhập</p>
          </div>
          <button @click="showFeatureNotification('sessions')" class="text-teal-600 hover:text-teal-700 text-sm font-medium">
            Xem tất cả
          </button>
        </div>
      </div>
    </div>

    <!-- Notification Preferences -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Thông báo</h2>
      </div>
      <div class="p-6 space-y-4">
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Thông báo email</h3>
            <p class="text-sm text-gray-500">Nhận thông báo qua email</p>
          </div>
          <label class="relative inline-flex items-center cursor-pointer">
            <input v-model="notifications.email" type="checkbox" class="sr-only peer">
            <div class="w-11 h-6 bg-gray-200 peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-teal-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-teal-600"></div>
          </label>
        </div>
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Thông báo hệ thống</h3>
            <p class="text-sm text-gray-500">Thông báo trong ứng dụng</p>
          </div>
          <label class="relative inline-flex items-center cursor-pointer">
            <input v-model="notifications.system" type="checkbox" class="sr-only peer">
            <div class="w-11 h-6 bg-gray-200 peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-teal-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-teal-600"></div>
          </label>
        </div>
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Thông báo khẩn cấp</h3>
            <p class="text-sm text-gray-500">Thông báo quan trọng và khẩn cấp</p>
          </div>
          <label class="relative inline-flex items-center cursor-pointer">
            <input v-model="notifications.urgent" type="checkbox" class="sr-only peer">
            <div class="w-11 h-6 bg-gray-200 peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-teal-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-teal-600"></div>
          </label>
        </div>
      </div>
    </div>

    <!-- Account Settings -->
    <div class="bg-white rounded-lg shadow-sm border border-gray-200">
      <div class="px-6 py-4 border-b border-gray-200">
        <h2 class="text-lg font-semibold text-gray-900">Cài đặt tài khoản</h2>
      </div>
      <div class="p-6 space-y-4">
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-gray-900">Chế độ tối</h3>
            <p class="text-sm text-gray-500">Chuyển đổi giao diện tối/sáng</p>
          </div>
          <label class="relative inline-flex items-center cursor-pointer">
            <input v-model="settings.darkMode" type="checkbox" class="sr-only peer">
            <div class="w-11 h-6 bg-gray-200 peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-teal-300 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-teal-600"></div>
          </label>
        </div>
      </div>
    </div>

    <!-- Danger Zone -->
    <div class="bg-white rounded-lg shadow-sm border border-red-200">
      <div class="px-6 py-4 border-b border-red-200">
        <h2 class="text-lg font-semibold text-red-900">Khu vực nguy hiểm</h2>
      </div>
      <div class="p-6 space-y-4">
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-red-900">Xóa tài khoản</h3>
            <p class="text-sm text-red-600">Xóa vĩnh viễn tài khoản và tất cả dữ liệu</p>
          </div>
          <button @click="showFeatureNotification('delete-account')" class="text-red-600 hover:text-red-700 text-sm font-medium">
            Xóa tài khoản
          </button>
        </div>
        <div class="flex items-center justify-between">
          <div>
            <h3 class="text-sm font-medium text-red-900">Xuất dữ liệu</h3>
            <p class="text-sm text-red-600">Tải xuống tất cả dữ liệu cá nhân</p>
          </div>
          <button @click="showFeatureNotification('export-data')" class="text-red-600 hover:text-red-700 text-sm font-medium">
            Xuất dữ liệu
          </button>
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

    <!-- Change Password Modal -->
    <div v-if="showChangePasswordModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg shadow-xl w-full max-w-md mx-4">
        <!-- Modal Header -->
        <div class="px-6 py-4 border-b border-gray-200">
          <div class="flex items-center justify-between">
            <h3 class="text-lg font-semibold text-gray-900">Đổi mật khẩu</h3>
            <button 
              @click="closeChangePasswordModal"
              class="text-gray-400 hover:text-gray-600 transition-colors"
            >
              <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
              </svg>
            </button>
          </div>
        </div>

        <!-- Modal Body -->
        <div class="px-6 py-4">
          <form @submit.prevent="handleChangePassword" class="space-y-4">
            <!-- Current Password -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Mật khẩu hiện tại</label>
              <div class="relative">
                <input
                  v-model="passwordForm.currentPassword"
                  :type="showCurrentPassword ? 'text' : 'password'"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  :class="{ 'border-red-300 focus:ring-red-500': passwordErrors.currentPassword }"
                  placeholder="Nhập mật khẩu hiện tại"
                />
                <button
                  type="button"
                  @click="showCurrentPassword = !showCurrentPassword"
                  class="absolute right-3 top-1/2 transform -translate-y-1/2 text-gray-400 hover:text-gray-600"
                >
                  <svg v-if="showCurrentPassword" class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M10 12a2 2 0 100-4 2 2 0 000 4z" />
                    <path fill-rule="evenodd" d="M.458 10C1.732 5.943 5.522 3 10 3s8.268 2.943 9.542 7c-1.274 4.057-5.064 7-9.542 7S1.732 14.057.458 10zM14 10a4 4 0 11-8 0 4 4 0 018 0z" clip-rule="evenodd" />
                  </svg>
                  <svg v-else class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M3.707 2.293a1 1 0 00-1.414 1.414l14 14a1 1 0 001.414-1.414l-1.473-1.473A10.014 10.014 0 0019.542 10C18.268 5.943 14.478 3 10 3a9.958 9.958 0 00-4.512 1.074l-1.78-1.781zm4.261 4.26l1.514 1.515a2.003 2.003 0 012.45 2.45l1.514 1.514a4 4 0 00-5.478-5.478z" clip-rule="evenodd" />
                    <path d="M12.454 16.697L9.75 13.992a4 4 0 01-3.742-3.741L2.335 6.578A9.98 9.98 0 00.458 10c1.274 4.057 5.065 7 9.542 7 .847 0 1.669-.105 2.454-.303z" />
                  </svg>
                </button>
              </div>
              <p v-if="passwordErrors.currentPassword" class="text-red-500 text-xs mt-1">{{ passwordErrors.currentPassword }}</p>
            </div>

            <!-- New Password -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Mật khẩu mới</label>
              <div class="relative">
                <input
                  v-model="passwordForm.newPassword"
                  :type="showNewPassword ? 'text' : 'password'"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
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

            <!-- Confirm Password -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Xác nhận mật khẩu mới</label>
              <div class="relative">
                <input
                  v-model="passwordForm.confirmPassword"
                  :type="showConfirmPassword ? 'text' : 'password'"
                  required
                  class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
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
          </form>
        </div>

        <!-- Modal Footer -->
        <div class="px-6 py-4 border-t border-gray-200 flex justify-end space-x-3">
          <button
            @click="closeChangePasswordModal"
            class="px-4 py-2 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors"
          >
            Hủy
          </button>
          <button
            @click="handleChangePassword"
            :disabled="isChangingPassword"
            class="px-4 py-2 bg-teal-600 text-white rounded-lg hover:bg-teal-700 disabled:bg-gray-400 disabled:cursor-not-allowed transition-colors flex items-center space-x-2"
          >
            <svg v-if="isChangingPassword" class="animate-spin h-4 w-4" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            <span>{{ isChangingPassword ? 'Đang cập nhật...' : 'Cập nhật mật khẩu' }}</span>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import NotificationToast from '../../NotificationToast.vue'
import { getMyProfile, updateMyProfile, updateMyProfileAvatar } from '../../../services/userService.js'
import { changePassword } from '../../../services/authenticationService.js'
import { ChangePasswordRequest } from '../../../dto/requests/auth/changePasswordRequest.js'
import { API_CONFIG } from '../../../configurations/configuration.js'

// Profile data
const profile = reactive({
  id: '',
  name: '',
  email: '',
  birthday: '',
  country: '',
  createdAt: '',
  avatarUrl: ''
})

// Original data for change detection
const originalData = ref(null)

// UI state
const isSaving = ref(false)
const isLoading = ref(false)
const isUploadingAvatar = ref(false)
const avatarError = ref(false)
const avatarFileInput = ref(null)

// Countries data
const countries = ref([])
const isLoadingCountries = ref(false)

// Notification preferences
const notifications = reactive({
  email: true,
  system: true,
  urgent: true
})

// Account settings
const settings = reactive({
  language: 'vi',
  timezone: 'Asia/Ho_Chi_Minh',
  darkMode: false
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Change Password Modal State
const showChangePasswordModal = ref(false)
const isChangingPassword = ref(false)
const passwordForm = reactive({
  currentPassword: '',
  newPassword: '',
  confirmPassword: ''
})
const showCurrentPassword = ref(false)
const showNewPassword = ref(false)
const showConfirmPassword = ref(false)
const passwordErrors = reactive({
  currentPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// Load profile data
const loadProfile = async () => {
  try {
    isLoading.value = true
    const response = await getMyProfile()
    
    if (response.code === 0 && response.result) {
      const data = response.result
      
      // Update profile data
      profile.id = data.id || ''
      profile.name = data.name || data.username || ''
      profile.email = data.email || ''
      profile.birthday = data.birthday || ''
      profile.country = data.country || ''
      profile.createdAt = data.createdAt || ''
      profile.avatarUrl = data.avatarUrl || ''
      
      // Store original data for change detection
      originalData.value = { ...profile }
      
      console.log('Profile loaded successfully:', data)
    } else {
      console.warn('Failed to load profile:', response)
    }
  } catch (error) {
    console.error('Error loading profile:', error)
    showErrorNotification('Lỗi tải dữ liệu', 'Không thể tải thông tin hồ sơ.')
  } finally {
    isLoading.value = false
  }
}

// Fetch countries from API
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

// Check if there are changes (excluding email since it's read-only)
const hasChanges = () => {
  if (!originalData.value) return false
  
  // Normalize empty strings to null for comparison
  const currentBirthday = profile.birthday && profile.birthday.trim() !== '' ? profile.birthday : null
  const originalBirthday = originalData.value.birthday && originalData.value.birthday.trim() !== '' ? originalData.value.birthday : null
  
  return (
    profile.name !== originalData.value.name ||
    currentBirthday !== originalBirthday ||
    profile.country !== originalData.value.country
  )
}

// Get complete update request with original values for unchanged fields
const getUpdateRequest = () => {
  if (!originalData.value) return {}
  
  const updateRequest = {
    email: profile.email, // Always include email
  }
  
  // For each field, use new value if changed, otherwise use original value
  if (profile.name !== originalData.value.name) {
    updateRequest.username = profile.name
  } else {
    updateRequest.username = originalData.value.name
  }
  
  // Handle birthday with proper null/empty checking
  const currentBirthday = profile.birthday && profile.birthday.trim() !== '' ? profile.birthday : null
  const originalBirthday = originalData.value.birthday && originalData.value.birthday.trim() !== '' ? originalData.value.birthday : null
  
  if (currentBirthday !== originalBirthday) {
    updateRequest.birthday = currentBirthday
  } else {
    updateRequest.birthday = originalBirthday
  }
  
  if (profile.country !== originalData.value.country) {
    updateRequest.country = profile.country
  } else {
    updateRequest.country = originalData.value.country
  }
  
  console.log('Complete update request with original values:', updateRequest)
  return updateRequest
}

// Avatar handling
const handleAvatarClick = () => {
  if (isLoading.value || isUploadingAvatar.value) {
    return
  }
  
  if (avatarFileInput.value) {
    avatarFileInput.value.click()
  }
}

const handleAvatarFileSelect = async (event) => {
  const file = event.target.files[0]
  if (file) {
    // Validate file type
    if (!file.type.startsWith('image/')) {
      showErrorNotification('Lỗi', 'Vui lòng chọn file ảnh hợp lệ')
      return
    }
    
    // Validate file size (5MB)
    if (file.size > 5 * 1024 * 1024) {
      showErrorNotification('Lỗi', 'File ảnh không được lớn hơn 5MB')
      return
    }
    
    // Auto upload immediately
    try {
      isUploadingAvatar.value = true
      avatarError.value = false
      
      console.log('Uploading avatar:', file.name)
      
      const response = await updateMyProfileAvatar(file)
      
      console.log('Avatar upload response:', response)
      
      if (response.code === 0) {
        if (response.result && response.result.avatarUrl) {
          profile.avatarUrl = response.result.avatarUrl
          console.log('Avatar URL updated to:', response.result.avatarUrl)
          
          showSuccessNotification('Thành công', 'Ảnh đại diện đã được cập nhật!')
        } else {
          console.warn('No avatarUrl in response result:', response.result)
          showErrorNotification('Lỗi', 'Không nhận được URL ảnh từ server')
        }
      } else {
        console.error('Failed to upload avatar:', response)
        showErrorNotification('Lỗi', 'Tải lên ảnh thất bại')
      }
    } catch (error) {
      console.error('Error uploading avatar:', error)
      showErrorNotification('Lỗi', 'Có lỗi xảy ra khi tải lên ảnh')
    } finally {
      isUploadingAvatar.value = false
      // Reset file input
      if (avatarFileInput.value) {
        avatarFileInput.value.value = ''
      }
    }
  }
}

const handleAvatarError = () => {
  avatarError.value = true
}

// Save profile
const saveProfile = async () => {
  // Check if there are any changes
  if (!hasChanges()) {
    showInfoNotification('Thông báo', 'Không có thay đổi nào để lưu')
    return
  }
  
  try {
    isSaving.value = true
    
    // Get complete update request with original values for unchanged fields
    const updateRequest = getUpdateRequest()
    
    // Validate birthday format if provided
    if (updateRequest.birthday) {
      const birthdayDate = new Date(updateRequest.birthday)
      if (isNaN(birthdayDate.getTime())) {
        showErrorNotification('Lỗi', 'Định dạng ngày sinh không hợp lệ')
        return
      }
    }
    
    console.log('Complete update request with original values:', updateRequest)
    
    const response = await updateMyProfile(updateRequest)
    
    console.log('Update profile response:', response)
    
    if (response.code === 0) {
      // Update original data
      originalData.value = { ...profile }
      
      showSuccessNotification('Thành công', 'Thông tin hồ sơ đã được cập nhật thành công!')
    } else {
      console.error('Failed to update profile:', response)
      showErrorNotification('Lỗi', 'Không thể cập nhật thông tin hồ sơ')
    }
  } catch (error) {
    console.error('Error updating profile:', error)
    showErrorNotification('Lỗi', 'Có lỗi xảy ra khi cập nhật hồ sơ')
  } finally {
    isSaving.value = false
  }
}

// Notification helpers
const showSuccessNotification = (title, message) => {
  notificationData.value = { type: 'success', title, message }
  showNotification.value = true
}

const showErrorNotification = (title, message) => {
  notificationData.value = { type: 'error', title, message }
  showNotification.value = true
}

const showInfoNotification = (title, message) => {
  notificationData.value = { type: 'info', title, message }
  showNotification.value = true
}

// Change Password Modal Functions
const openChangePasswordModal = () => {
  showChangePasswordModal.value = true
  resetPasswordForm()
}

const closeChangePasswordModal = () => {
  showChangePasswordModal.value = false
  resetPasswordForm()
}

const resetPasswordForm = () => {
  passwordForm.currentPassword = ''
  passwordForm.newPassword = ''
  passwordForm.confirmPassword = ''
  passwordErrors.currentPassword = ''
  passwordErrors.newPassword = ''
  passwordErrors.confirmPassword = ''
  showCurrentPassword.value = false
  showNewPassword.value = false
  showConfirmPassword.value = false
}

const validatePasswordForm = () => {
  let isValid = true
  
  // Reset errors
  passwordErrors.currentPassword = ''
  passwordErrors.newPassword = ''
  passwordErrors.confirmPassword = ''
  
  // Validate current password
  if (!passwordForm.currentPassword) {
    passwordErrors.currentPassword = 'Vui lòng nhập mật khẩu hiện tại'
    isValid = false
  }
  
  // Validate new password
  if (!passwordForm.newPassword) {
    passwordErrors.newPassword = 'Vui lòng nhập mật khẩu mới'
    isValid = false
  } else if (passwordForm.newPassword.length < 8) {
    passwordErrors.newPassword = 'Mật khẩu phải có ít nhất 8 ký tự'
    isValid = false
  } else if (passwordForm.newPassword === passwordForm.currentPassword) {
    passwordErrors.newPassword = 'Mật khẩu mới không được trùng với mật khẩu hiện tại'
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

const handleChangePassword = async () => {
  if (!validatePasswordForm()) {
    return
  }
  
  isChangingPassword.value = true
  
  try {
    const changePasswordRequest = new ChangePasswordRequest(
      passwordForm.currentPassword,
      passwordForm.newPassword
    )
    
    const response = await changePassword(changePasswordRequest)
    
    if (response && response.code === 0) {
      showSuccessNotification('Cập nhật thành công', 'Mật khẩu của bạn đã được thay đổi.')
      closeChangePasswordModal()
    } else {
      showErrorNotification('Cập nhật thất bại', response?.message || 'Có lỗi xảy ra. Vui lòng thử lại.')
    }
  } catch (error) {
    console.error('Change password error:', error)
    const errorMessage = error?.response?.data?.message || 'Có lỗi xảy ra. Vui lòng thử lại.'
    showErrorNotification('Cập nhật thất bại', errorMessage)
  } finally {
    isChangingPassword.value = false
  }
}

const showFeatureNotification = (feature) => {
  const notifications = {
    'change-avatar': {
      type: 'info',
      title: 'Thay đổi ảnh đại diện',
      message: 'Nhấp vào ảnh đại diện để thay đổi.'
    },
    'change-password': {
      type: 'info',
      title: 'Đổi mật khẩu',
      message: 'Form đổi mật khẩu sẽ được mở trong cửa sổ popup.'
    },
    'two-factor': {
      type: 'info',
      title: 'Xác thực hai yếu tố',
      message: 'Thiết lập xác thực hai yếu tố để bảo mật tài khoản.'
    },
    'sessions': {
      type: 'info',
      title: 'Quản lý phiên đăng nhập',
      message: 'Xem và quản lý các thiết bị đã đăng nhập vào tài khoản.'
    },
    'delete-account': {
      type: 'warning',
      title: 'Xóa tài khoản',
      message: 'Bạn có chắc chắn muốn xóa tài khoản? Hành động này không thể hoàn tác.'
    },
    'export-data': {
      type: 'info',
      title: 'Xuất dữ liệu',
      message: 'Dữ liệu cá nhân sẽ được tải xuống trong vài phút.'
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

const getUserInitial = (name) => {
  return name ? name.charAt(0).toUpperCase() : 'A'
}

// Load profile on mount
onMounted(() => {
  loadProfile()
  fetchCountries()
})
</script>
