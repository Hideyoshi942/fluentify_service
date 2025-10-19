<template>
  <div v-if="showMobileMenu" class="fixed inset-0 z-40 md:hidden">
    <div class="fixed inset-0 bg-gray-600 bg-opacity-75" @click="$emit('closeMobileMenu')"></div>
    <div class="relative flex-1 flex flex-col max-w-xs w-full bg-white">
      <div class="absolute top-0 right-0 -mr-12 pt-2">
        <button @click="$emit('closeMobileMenu')" class="ml-1 flex items-center justify-center h-10 w-10 rounded-full focus:outline-none focus:ring-2 focus:ring-inset focus:ring-white">
          <svg class="h-6 w-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
          </svg>
        </button>
      </div>
      <div class="flex-1 h-0 pt-5 pb-4 overflow-y-auto">
        <nav class="mt-5 px-2 space-y-1">
          <button
            v-for="tab in tabs"
            :key="tab.id"
            @click="handleTabClick(tab.id)"
            :class="[
              'w-full flex items-center px-4 py-3 text-sm font-medium rounded-lg transition-all duration-200',
              activeTab === tab.id
                ? 'bg-teal-50 text-teal-700 border-r-2 border-teal-500'
                : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'
            ]"
          >
            <AdminIcon :name="tab.id" class="w-5 h-5 mr-3" />
            {{ tab.name }}
          </button>
        </nav>
      </div>
    </div>
  </div>
</template>

<script setup>
import AdminIcon from '../icons/AdminIcons.vue'

const props = defineProps({
  showMobileMenu: {
    type: Boolean,
    required: true
  },
  activeTab: {
    type: String,
    required: true
  },
  tabs: {
    type: Array,
    required: true
  }
})

const emit = defineEmits(['closeMobileMenu', 'tabNavigate'])

const handleTabClick = (tabId) => {
  emit('tabNavigate', tabId)
  emit('closeMobileMenu')
}
</script>
