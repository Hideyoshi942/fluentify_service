import httpClient from '../configurations/httpClient'
import { API_CONFIG } from '../configurations/configuration'

// Fetch system notifications (admin)
// Params: { keyword?: string, page?: number, size?: number, sort?: string, direction?: 'asc'|'desc' }
export const getSystemNotifications = async (params = {}) => {
  const {
    keyword = '',
    page = 0,
    size = 10,
    sort = 'createdAt',
    direction = 'desc'
  } = params
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.GET_ALL_NOTIFICATION_SYSTEM,
    { params: { keyword, page, size, sort, direction } }
  )
  return resp.data
}

// Fetch system notifications for current user (same shape/UI)
export const getSystemNotificationsUser = async (params = {}) => {
  const {
    keyword = '',
    page = 0,
    size = 10,
    sort = 'createdAt',
    direction = 'desc'
  } = params
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.GET_ALL_NOTIFICATION_SYSTEM_USER,
    { params: { keyword, page, size, sort, direction } }
  )
  return resp.data
}

export default {
  getSystemNotifications
}

// User notifications (feed)
export const getUserNotifications = async (page = 0, size = 10) => {
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.GET_ALL_NOTIFICATION_USER,
    { params: { page, size } }
  )
  return resp.data
}

// Unread list
export const getUnreadNotifications = async (page = 0, size = 10) => {
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.GET_NOTIFICATION_UNREAD,
    { params: { page, size } }
  )
  return resp.data
}

// Unread count
export const getUnreadNotificationCount = async () => {
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.GET_COUNT_NOTIFICATION_UNREAD
  )
  return resp.data
}

// Mark read
export const markReadNotification = async (id) => {
  const url = `${API_CONFIG.MARK_READ_NOTIFICATION}/${id}`
  const resp = await httpClient.notificationServiceClient.post(url)
  return resp.data
}


// Create notification for selected/all users
export const createNotificationForAllUsers = async (requestBody) => {
  // requestBody should match CreateNotificationForAllUserRequest
  const resp = await httpClient.notificationServiceClient.post(
    API_CONFIG.CREATE_NOTIFICATION_FOR_ALL_USER,
    requestBody
  )
  return resp.data
}

// Export system notifications and return export response
export const exportSystemNotifications = async ({ keyword = '', sort = 'createdAt', direction = 'desc' } = {}) => {
  const resp = await httpClient.notificationServiceClient.get(
    API_CONFIG.EXPORT_NOTIFICATION_SYSTEM,
    { params: { keyword, sort, direction } }
  )
  return resp.data
}


