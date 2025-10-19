<template>
  <div class="exam-tip-card bg-white rounded-xl shadow-sm hover:shadow-lg transition-all duration-300 p-6 border border-gray-100 h-full flex flex-col">
    <!-- Tip Header -->
    <div class="flex items-start gap-4 mb-4 flex-shrink-0">
      <div class="w-12 h-12 rounded-xl flex items-center justify-center flex-shrink-0" :class="tip.bgColor">
        <!-- Fixed icons with consistent sizing -->
        <svg v-if="tip.icon === 'ClockIcon'" class="w-6 h-6" :class="tip.textColor" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
        </svg>
        <svg v-else-if="tip.icon === 'DocumentTextIcon'" class="w-6 h-6" :class="tip.textColor" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
        </svg>
        <svg v-else-if="tip.icon === 'BookOpenIcon'" class="w-6 h-6" :class="tip.textColor" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
        </svg>
        <svg v-else class="w-6 h-6" :class="tip.textColor" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
        </svg>
      </div>
      <div class="flex-1 min-w-0">
        <h3 class="text-lg font-semibold text-gray-800 mb-2 line-clamp-2 leading-tight">{{ tip.title }}</h3>
        <p class="text-sm text-gray-600 leading-relaxed line-clamp-3">{{ tip.description }}</p>
      </div>
    </div>

    <!-- Spacer to push actions to bottom -->
    <div class="flex-1"></div>

    <!-- Tip Actions -->
    <div class="flex items-center justify-between pt-4 border-t border-gray-100 mt-4 flex-shrink-0">
      <div class="flex items-center gap-2 text-sm text-gray-500">
        <svg class="w-4 h-4 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
        </svg>
        <span class="whitespace-nowrap">Mẹo thi</span>
      </div>
      <button class="text-purple-600 hover:text-purple-700 text-sm font-medium transition-colors whitespace-nowrap">
        Tìm hiểu thêm
      </button>
    </div>
  </div>
</template>

<script setup>
const props = defineProps({
  tip: {
    type: Object,
    required: true
  }
})
</script>

<style scoped>
/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}

/* Fixed card height and layout */
.exam-tip-card {
  min-height: 200px;
  max-height: 280px;
}

/* Line clamp utilities */
.line-clamp-2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.line-clamp-3 {
  display: -webkit-box;
  -webkit-line-clamp: 3;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

/* Ensure consistent spacing */
.exam-tip-card .flex-1 {
  min-height: 0;
}

/* Hover effects */
.exam-tip-card:hover {
  transform: translateY(-2px);
}

/* Icon container fixed size */
.exam-tip-card .w-12 {
  width: 3rem;
  height: 3rem;
}

/* Text overflow handling */
.exam-tip-card h3 {
  word-break: break-word;
  hyphens: auto;
}

.exam-tip-card p {
  word-break: break-word;
  hyphens: auto;
}
</style>
