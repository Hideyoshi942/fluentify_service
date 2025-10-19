<template>
  <aside class="w-64 bg-white shadow-sm h-full hidden md:block flex-shrink-0">
    <nav class="mt-8 h-full overflow-y-auto">
      <div class="px-4 space-y-2 pb-8">
        <button
          v-for="tab in tabs"
          :key="tab.id"
          @click="$emit('tabNavigate', tab.id)"
          :class="[
            'w-full flex items-center justify-start px-4 py-3 text-sm font-medium rounded-lg transition-all duration-200',
            activeTab === tab.id
              ? 'bg-teal-50 text-teal-700 border-r-2 border-teal-500'
              : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'
          ]"
        >
          <AdminIcon :name="tab.id" class="w-5 h-5 mr-3" />
          <span class="flex-1 text-left leading-snug">{{ tab.name }}</span>
        </button>
      </div>
    </nav>
  </aside>
</template>

<script setup>
import AdminIcon from '../icons/AdminIcons.vue'

defineProps({
  activeTab: {
    type: String,
    required: true
  },
  tabs: {
    type: Array,
    required: true
  }
})

defineEmits(['tabNavigate'])
</script>
