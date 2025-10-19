import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { getUserNotifications, getUnreadNotificationCount, getUnreadNotifications, markReadNotification } from '../services/notificationService'

export const useNotificationStore = defineStore('notifications', () => {
  // State
  const notifications = ref([])
  const page = ref(0)
  const size = ref(10)
  const total = ref(0)

  // Getters
  const unreadCount = ref(0)

  const totalCount = computed(() => {
    return notifications.value.length
  })

  const unreadNotifications = computed(() => {
    return notifications.value.filter(notification => !notification.read)
  })

  // Actions
  const markAsRead = async (notificationId) => {
    try {
      await markReadNotification(notificationId)
      const notification = notifications.value.find(n => n.id === notificationId)
      if (notification) notification.read = true
      await refreshUnreadCount()
    } catch {}
  }

  const markAllAsRead = () => {
    notifications.value.forEach(notification => { notification.read = true })
    // Optional: call backend batch mark read if available
  }

  const addNotification = (notification) => {
    const newNotification = {
      id: Date.now(),
      time: 'Vừa xong',
      read: false,
      ...notification
    }
    notifications.value.unshift(newNotification)
  }

  const removeNotification = (notificationId) => {
    const index = notifications.value.findIndex(n => n.id === notificationId)
    if (index > -1) {
      notifications.value.splice(index, 1)
    }
  }

  const clearAllNotifications = () => {
    notifications.value = []
  }

  const getNotificationById = (notificationId) => {
    return notifications.value.find(n => n.id === notificationId)
  }

  const loadUserNotifications = async (p = page.value, s = size.value) => {
    const resp = await getUserNotifications(p, s)
    const result = resp?.result || resp?.data || {}
    const content = result?.content || []
    notifications.value = content.map(n => ({
      id: n.id,
      title: n.title,
      message: n.body,
      type: String(n.type || '').toLowerCase(),
      read: !!n.readAt,
      createdAt: n.createdAt,
      time: new Date(n.createdAt).toLocaleString('vi-VN')
    }))
    total.value = result?.totalElements || notifications.value.length
    page.value = result?.number || p
    size.value = result?.size || s
    await refreshUnreadCount()
  }

  const loadUnreadNotifications = async (p = 0, s = 10) => {
    const resp = await getUnreadNotifications(p, s)
    const result = resp?.result || resp?.data || {}
    const content = result?.content || []
    return content.map(n => ({
      id: n.id,
      title: n.title,
      message: n.body,
      type: String(n.type || '').toLowerCase(),
      read: !!n.readAt,
      createdAt: n.createdAt,
      time: new Date(n.createdAt).toLocaleString('vi-VN')
    }))
  }

  const refreshUnreadCount = async () => {
    try {
      const resp = await getUnreadNotificationCount()
      const count = resp?.result ?? resp?.data ?? 0
      unreadCount.value = typeof count === 'number' ? count : (count?.count || 0)
    } catch {
      unreadCount.value = notifications.value.filter(n => !n.read).length
    }
  }

  return {
    notifications,
    unreadCount,
    totalCount,
    unreadNotifications,
    markAsRead,
    markAllAsRead,
    addNotification,
    removeNotification,
    clearAllNotifications,
    getNotificationById,
    loadUserNotifications,
    loadUnreadNotifications,
    refreshUnreadCount,
    page,
    size,
    total
  }
})
