<template>
  <div class="h-screen bg-gray-50 flex flex-col">
    <!-- Header -->
    <AdminHeader @toggleMobileMenu="adminStore.toggleMobileMenu" />

    <div class="flex flex-1 overflow-hidden">
      <!-- Sidebar -->
      <AdminSidebar 
        :activeTab="adminStore.activeTab" 
        :tabs="adminStore.tabs" 
        @tabNavigate="adminStore.navigateToTab" 
      />

      <!-- Mobile Sidebar -->
      <AdminMobileSidebar 
        :showMobileMenu="adminStore.showMobileMenu"
        :activeTab="adminStore.activeTab"
        :tabs="adminStore.tabs"
        @closeMobileMenu="adminStore.closeMobileMenu"
        @tabNavigate="adminStore.navigateToTab"
      />

      <!-- Main Content -->
      <main class="flex-1 overflow-y-auto p-4 md:p-8">
        <!-- Breadcrumb -->
        <AdminBreadcrumb 
          :activeTab="adminStore.activeTab" 
          :tabs="adminStore.tabs" 
        />

        <!-- Tab Content -->
        <SystemOverview v-if="adminStore.activeTab === 'overview'" :recentActivities="adminStore.recentActivities" />
        <UserManagement v-if="adminStore.activeTab === 'users'" />
        <CourseManagement v-if="adminStore.activeTab === 'courses'" />
        <AIWritingManagement v-if="adminStore.activeTab === 'ai-writing'" />
        <AISpeakingManagement v-if="adminStore.activeTab === 'ai-speaking'" />
        <AIPronounceManagement v-if="adminStore.activeTab === 'ai-pronounce'" />
        <PlacementTestManagement v-if="adminStore.activeTab === 'placement-test'" />
        <ActivityLogs v-if="adminStore.activeTab === 'logs'" :activityLogs="adminStore.activityLogs" :systemLogs="adminStore.systemLogs" />
        <AdminProfile v-if="adminStore.activeTab === 'profile'" />
      </main>
    </div>
  </div>
</template>

<script setup>
import { useAdminStore } from '../stores/adminStore'
import { useRoute } from 'vue-router'
import { watch } from 'vue'
import AdminHeader from '../components/admin/AdminHeader.vue'
import AdminSidebar from '../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../components/admin/AdminMobileSidebar.vue'
import AdminBreadcrumb from '../components/admin/AdminBreadcrumb.vue'
import SystemOverview from '../components/admin/tabs/SystemOverview.vue'
import UserManagement from '../components/admin/tabs/UserManagement.vue'
import CourseManagement from '../components/admin/tabs/CourseManagement.vue'
import AIWritingManagement from '../components/admin/tabs/AIWritingManagement.vue'
import AISpeakingManagement from '../components/admin/tabs/AISpeakingManagement.vue'
import AIPronounceManagement from '../components/admin/tabs/AIPronounceManagement.vue'
import PlacementTestManagement from '../components/admin/tabs/PlacementTestManagement.vue'
import ActivityLogs from '../components/admin/tabs/ActivityLogs.vue'
import AdminProfile from '../components/admin/tabs/AdminProfile.vue'

// Use admin store and route
const adminStore = useAdminStore()
const route = useRoute()

// Update active tab based on current route
const updateActiveTabFromRoute = () => {
  const currentPath = route.path
  const tab = adminStore.tabs.find(tab => tab.route === currentPath)
  if (tab) {
    adminStore.setActiveTab(tab.id)
  }
}

// Watch for route changes
watch(() => route.path, updateActiveTabFromRoute, { immediate: true })
</script>

<style scoped>
/* Ensure proper scrolling behavior */
.overflow-y-auto {
  scrollbar-width: thin;
  scrollbar-color: #cbd5e0 #f7fafc;
}

.overflow-y-auto::-webkit-scrollbar {
  width: 6px;
}

.overflow-y-auto::-webkit-scrollbar-track {
  background: #f7fafc;
}

.overflow-y-auto::-webkit-scrollbar-thumb {
  background-color: #cbd5e0;
  border-radius: 3px;
}

.overflow-y-auto::-webkit-scrollbar-thumb:hover {
  background-color: #a0aec0;
}
</style>
