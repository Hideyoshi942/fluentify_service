<template>
  <div class="bg-white/70 backdrop-blur-sm rounded-2xl shadow-lg p-6 border border-white/20">
    <!-- Header -->
    <div class="flex items-center gap-3 mb-6">
      <div class="w-10 h-10 bg-gradient-to-r from-orange-400 to-red-500 rounded-xl flex items-center justify-center">
        <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v10a2 2 0 002 2h8a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
        </svg>
      </div>
      <div>
        <h3 class="text-xl font-bold text-gray-800">{{ title }}</h3>
        <p class="text-sm text-gray-500">{{ subtitle }}</p>
      </div>
    </div>
    
    <!-- Goals List -->
    <div class="space-y-4">
      <div 
        v-for="goal in goals" 
        :key="goal.id" 
        class="flex items-center gap-4 p-4 bg-gray-50 rounded-xl hover:bg-gray-100 transition-colors"
      >
        <div class="flex-shrink-0">
          <div 
            :class="goal.completed ? 'bg-green-500' : 'bg-gray-300'" 
            class="w-8 h-8 rounded-full flex items-center justify-center transition-colors cursor-pointer"
            @click="toggleGoal(goal.id)"
          >
            <svg v-if="goal.completed" class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
            </svg>
          </div>
        </div>
        <div class="flex-1">
          <div class="flex items-center justify-between">
            <span 
              :class="goal.completed ? 'line-through text-gray-400' : 'text-gray-700'" 
              class="font-medium"
            >
              {{ goal.text }}
            </span>
            <span class="text-sm text-gray-500">{{ goal.xp }} XP</span>
          </div>
          <div class="text-xs text-gray-500 mt-1">{{ goal.description }}</div>
        </div>
        <button 
          @click="toggleGoal(goal.id)"
          :class="goal.completed ? 'bg-green-100 text-green-600' : 'bg-gray-100 text-gray-600'"
          class="px-3 py-1 rounded-lg text-sm font-medium transition-colors"
        >
          {{ goal.completed ? 'Hoàn thành' : 'Đánh dấu hoàn thành' }}
        </button>
      </div>
    </div>
    
    <!-- Streak Bonus -->
    <div v-if="showStreakBonus" class="mt-6 p-4 bg-gradient-to-r from-orange-50 to-red-50 rounded-xl border border-orange-200">
      <div class="flex items-center gap-3">
        <div class="w-8 h-8 bg-orange-500 rounded-lg flex items-center justify-center">
          <svg class="w-4 h-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
          </svg>
        </div>
        <div>
          <div class="font-semibold text-orange-800">{{ streakBonusTitle }}</div>
          <div class="text-sm text-orange-600">{{ streakBonusDescription }}</div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  title: {
    type: String,
    default: 'Mục tiêu hàng ngày'
  },
  subtitle: {
    type: String,
    default: 'Hoàn thành các mục tiêu này để duy trì chuỗi học tập của bạn'
  },
  goals: {
    type: Array,
    required: true
  },
  showStreakBonus: {
    type: Boolean,
    default: true
  },
  streakBonusTitle: {
    type: String,
    default: 'Phần thưởng chuỗi hàng ngày'
  },
  streakBonusDescription: {
    type: String,
    default: 'Hoàn thành tất cả các mục tiêu để nhận +50 XP phần thưởng!'
  }
})

const emit = defineEmits(['goal-toggle'])

const toggleGoal = (goalId) => {
  emit('goal-toggle', goalId)
}
</script>
