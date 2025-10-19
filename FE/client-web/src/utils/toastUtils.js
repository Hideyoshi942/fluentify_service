// Toast utility functions with wait mechanism and Vietnamese messages

/**
 * Show a toast notification with wait mechanism
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {string} type - Toast type (success, error, warning, info)
 * @param {number} duration - Duration in milliseconds (default: 5000)
 * @param {boolean} showProgress - Whether to show progress bar (default: true)
 */
export const showToast = (title, message, type = 'success', duration = 5000, showProgress = true) => {
  // Create a custom event to trigger toast
  const toastEvent = new CustomEvent('show-toast', {
    detail: {
      title,
      message,
      type,
      duration: showProgress ? duration : 0, // 0 duration means no auto-close
      showProgress
    }
  })
  
  document.dispatchEvent(toastEvent)
}

/**
 * Show success toast
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {number} duration - Duration in milliseconds
 */
export const showSuccessToast = (title, message, duration = 5000) => {
  showToast(title, message, 'success', duration)
}

/**
 * Show error toast
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {number} duration - Duration in milliseconds
 */
export const showErrorToast = (title, message, duration = 5000) => {
  showToast(title, message, 'error', duration)
}

/**
 * Show warning toast
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {number} duration - Duration in milliseconds
 */
export const showWarningToast = (title, message, duration = 5000) => {
  showToast(title, message, 'warning', duration)
}

/**
 * Show info toast
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {number} duration - Duration in milliseconds
 */
export const showInfoToast = (title, message, duration = 5000) => {
  showToast(title, message, 'info', duration)
}

/**
 * Show toast with custom wait time
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 * @param {string} type - Toast type
 * @param {number} waitTime - Wait time in milliseconds
 */
export const showToastWithWait = (title, message, type = 'success', waitTime = 2000) => {
  setTimeout(() => {
    showToast(title, message, type, 5000)
  }, waitTime)
}

/**
 * Show loading toast (no auto-close)
 * @param {string} title - Toast title
 * @param {string} message - Toast message
 */
export const showLoadingToast = (title, message) => {
  showToast(title, message, 'info', 0, false)
}

/**
 * Close current toast
 */
export const closeToast = () => {
  const closeEvent = new CustomEvent('close-toast')
  document.dispatchEvent(closeEvent)
}

// Vietnamese toast messages
export const ToastMessages = {
  // Success messages
  SUCCESS: {
    REGISTRATION: 'Đăng ký thành công! Vui lòng đăng nhập để tiếp tục.',
    LOGIN: 'Đăng nhập thành công! Chào mừng bạn trở lại.',
    PROFILE_UPDATE: 'Cập nhật hồ sơ thành công!',
    PASSWORD_CHANGE: 'Đổi mật khẩu thành công!',
    COURSE_ENROLL: 'Đăng ký khóa học thành công!',
    LESSON_COMPLETE: 'Hoàn thành bài học! +{xp} XP',
    GOAL_COMPLETE: 'Hoàn thành mục tiêu! +{xp} XP',
    ACHIEVEMENT_UNLOCK: 'Mở khóa thành tích mới!',
    NOTIFICATION_READ: 'Đã đánh dấu tất cả thông báo',
    SESSION_START: 'Phiên học đã bắt đầu!',
    SESSION_RESUME: 'Tiếp tục phiên học...',
    EXAM_START: 'Bài thi đã bắt đầu!',
    PRACTICE_START: 'Bài luyện tập đã bắt đầu!',
    FILE_UPLOAD: 'Tải file thành công!',
    SETTINGS_SAVE: 'Lưu cài đặt thành công!'
  },

  // Error messages
  ERROR: {
    REGISTRATION: 'Đăng ký thất bại. Vui lòng thử lại.',
    LOGIN: 'Đăng nhập thất bại. Vui lòng kiểm tra thông tin.',
    NETWORK: 'Lỗi kết nối mạng. Vui lòng thử lại.',
    SERVER: 'Lỗi máy chủ. Vui lòng thử lại sau.',
    VALIDATION: 'Thông tin không hợp lệ. Vui lòng kiểm tra lại.',
    FILE_UPLOAD: 'Tải file thất bại. Vui lòng thử lại.',
    PERMISSION: 'Bạn không có quyền thực hiện hành động này.',
    SESSION_EXPIRED: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
    COURSE_NOT_FOUND: 'Không tìm thấy khóa học.',
    LESSON_NOT_FOUND: 'Không tìm thấy bài học.',
    EXAM_NOT_FOUND: 'Không tìm thấy bài thi.'
  },

  // Warning messages
  WARNING: {
    UNSAVED_CHANGES: 'Bạn có thay đổi chưa lưu. Bạn có chắc muốn rời đi?',
    LOW_BATTERY: 'Pin yếu. Vui lòng sạc pin để tiếp tục.',
    SLOW_CONNECTION: 'Kết nối chậm. Có thể ảnh hưởng đến trải nghiệm.',
    STORAGE_FULL: 'Bộ nhớ đầy. Vui lòng giải phóng dung lượng.',
    VERSION_UPDATE: 'Có phiên bản mới. Vui lòng cập nhật ứng dụng.'
  },

  // Info messages
  INFO: {
    LOADING: 'Đang tải...',
    PROCESSING: 'Đang xử lý...',
    SAVING: 'Đang lưu...',
    UPLOADING: 'Đang tải lên...',
    DOWNLOADING: 'Đang tải xuống...',
    SYNCING: 'Đang đồng bộ...',
    CONNECTING: 'Đang kết nối...',
    SEARCHING: 'Đang tìm kiếm...',
    CALCULATING: 'Đang tính toán...',
    GENERATING: 'Đang tạo...'
  }
}

// Common toast actions
export const ToastActions = {
  // Course actions
  courseEnroll: (courseName) => showSuccessToast('Đăng ký thành công!', `Bạn đã đăng ký ${courseName}`),
  courseResume: (courseName) => showSuccessToast('Tiếp tục khóa học', `Đang tiếp tục ${courseName}...`),
  coursePreview: (courseName) => showSuccessToast('Xem trước khóa học', `Đang mở xem trước cho ${courseName}...`),

  // Session actions
  sessionStart: (sessionType) => showSuccessToast('Bắt đầu phiên', `Phiên ${sessionType} đã bắt đầu!`),
  sessionResume: (sessionType) => showSuccessToast('Tiếp tục phiên', `Đang tiếp tục phiên ${sessionType}...`),

  // Exam actions
  examStart: (examType) => showSuccessToast('Bắt đầu thi', `Bài thi ${examType} đã sẵn sàng để bắt đầu!`),
  examPractice: (examType) => showSuccessToast('Bắt đầu luyện', `Phiên luyện ${examType} đã sẵn sàng!`),
  examResult: (examName) => showSuccessToast('Kết quả thi', `Đang mở kết quả chi tiết cho ${examName}...`),

  // Notification actions
  notificationRead: () => showSuccessToast('Đã đánh dấu tất cả thông báo', 'Bạn đã cập nhật tất cả!'),
  notificationView: () => showSuccessToast('Xem tất cả thông báo', 'Đang mở trang thông báo...'),

  // General actions
  featureOpen: (featureName) => showSuccessToast(featureName, 'Đang mở tính năng...'),
  contentLoad: (contentType) => showSuccessToast(`Bắt đầu ${contentType}`, 'Đang tải nội dung cá nhân hóa...'),
  statsView: (statLabel, statValue) => showSuccessToast(`Thống kê: ${statLabel}`, `Giá trị hiện tại: ${statValue}`)
}
