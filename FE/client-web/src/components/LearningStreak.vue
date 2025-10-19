<template>
  <div class="learning-streak">
    <div class="relative group">
      <div class="flex items-center gap-2 bg-gradient-to-r from-orange-400 to-red-500 text-white px-4 py-2 rounded-full text-sm font-semibold shadow-lg cursor-pointer hover:shadow-xl transition-all duration-300 transform hover:scale-105">
        <div class="relative">
          <svg class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
            <path fill-rule="evenodd" d="M11.3 1.046A1 1 0 0112 2v5h4a1 1 0 01.82 1.573l-7 10A1 1 0 018 18v-5H4a1 1 0 01-.82-1.573l7-10a1 1 0 011.12-.38z" clip-rule="evenodd" />
          </svg>
          <div v-if="isOnFire" class="absolute -top-1 -right-1 w-2 h-2 bg-yellow-300 rounded-full animate-ping"></div>
        </div>
        <span class="font-bold">{{ streak }} ngày</span>
        <span v-if="isOnFire" class="text-yellow-300 animate-pulse">🔥</span>
      </div>
      
      <!-- Tooltip -->
      <div class="absolute top-full right-0 mt-3 hidden group-hover:block bg-gray-800 text-white text-sm rounded-lg py-2 px-3 whitespace-nowrap z-50">
        <div class="flex items-center gap-2">
          <span>🔥 {{ streak }} ngày học liên tiếp!</span>
        </div>
        <div class="text-xs text-gray-300 mt-1">
          {{ getStreakMessage() }}
        </div>
        <div class="absolute bottom-full right-4 w-0 h-0 border-l-4 border-r-4 border-b-4 border-transparent border-b-gray-800"></div>
      </div>
    </div>
    
    <!-- Streak Calendar (shown on click) -->
    <div v-if="showCalendar" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50" @click="closeCalendar">
      <div class="bg-white rounded-2xl p-6 max-w-md w-full mx-4" @click.stop>
        <div class="flex items-center justify-between mb-4">
          <h3 class="text-lg font-bold text-gray-800">Ngày học liên tiếp</h3>
          <button @click="closeCalendar" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <div class="text-center mb-6">
          <div class="text-4xl font-bold text-orange-500 mb-2">{{ streak }}</div>
          <div class="text-gray-600">ngày học liên tiếp</div>
          <div v-if="isOnFire" class="text-yellow-500 text-2xl mt-2">🔥 ĐANG HỌC! 🔥</div>
        </div>
        
        <!-- Weekly Calendar -->
        <div class="grid grid-cols-7 gap-2 mb-4">
          <div v-for="day in weekDays" :key="day" class="text-center text-xs text-gray-500 py-1">
            {{ day }}
          </div>
          <div 
            v-for="(date, index) in last7Days" 
            :key="index"
            :class="getDayClass(date)"
            class="w-8 h-8 rounded-full flex items-center justify-center text-xs font-medium"
          >
            {{ date.getDate() }}
          </div>
        </div>
        
        <!-- Motivational Message -->
        <div class="bg-gradient-to-r from-orange-50 to-red-50 rounded-lg p-4 border border-orange-200">
          <div class="text-sm text-orange-800 font-medium mb-1">
            {{ getMotivationalTitle() }}
          </div>
          <div class="text-xs text-orange-600">
            {{ getMotivationalMessage() }}
          </div>
        </div>
        
        <!-- Next Milestone -->
        <div v-if="nextMilestone" class="mt-4 p-3 bg-gray-50 rounded-lg">
          <div class="text-sm text-gray-600">
            Mốc tiến bộ: <span class="font-semibold text-purple-600">{{ nextMilestone }} ngày</span>
          </div>
          <div class="w-full h-2 bg-gray-200 rounded-full mt-2">
            <div 
              class="h-2 bg-gradient-to-r from-purple-400 to-blue-500 rounded-full transition-all duration-500" 
              :style="'width:' + milestoneProgress + '%'"
            ></div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'

const props = defineProps({
  streak: {
    type: Number,
    required: true
  },
  lastStudyDate: {
    type: Date,
    default: () => new Date()
  }
})

const showCalendar = ref(false)

const isOnFire = computed(() => props.streak >= 7)

const weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S']

const last7Days = computed(() => {
  const days = []
  for (let i = 6; i >= 0; i--) {
    const date = new Date()
    date.setDate(date.getDate() - i)
    days.push(date)
  }
  return days
})

const nextMilestone = computed(() => {
  const milestones = [7, 14, 30, 60, 100, 365]
  return milestones.find(m => m > props.streak)
})

const milestoneProgress = computed(() => {
  if (!nextMilestone.value) return 100
  const currentMilestone = nextMilestone.value
  const previousMilestone = [7, 14, 30, 60, 100, 365].find(m => m < currentMilestone) || 0
  const progress = ((props.streak - previousMilestone) / (currentMilestone - previousMilestone)) * 100
  return Math.min(progress, 100)
})

const getStreakMessage = () => {
  if (props.streak >= 30) return "Tuyệt vời! Bạn là một máy học tập!"
  if (props.streak >= 14) return "Độc đáo! Bạn đang xây dựng thói quen học tập!"
  if (props.streak >= 7) return "Tuyệt vời! Bạn đang xây dựng thói quen học tập!"
  if (props.streak >= 3) return "Tuyệt vời! Bạn đang xây dựng thói quen học tập!"
  return "Mỗi ngày đếm! Tiếp tục!"
}

const getMotivationalTitle = () => {
  if (props.streak >= 30) return "🔥 Học giỏi"
  if (props.streak >= 14) return "🚀 Thói quen học tập"
  if (props.streak >= 7) return "⭐ Học liên tiếp"
  if (props.streak >= 3) return "🌱 Học tập"
  return "🌱 Getting Started"
}

const getMotivationalMessage = () => {
  if (props.streak >= 30) return "Bạn đã chứng minh rằng sự nhất quán dẫn đến thành công. Bạn là một truyền cảm hứng!"
  if (props.streak >= 14) return "Hai tuần đầu tiên! Bạn đang xây dựng thói quen học tập mạnh mẽ."
  if (props.streak >= 7) return "Một tuần mạnh mẽ! Bạn đang cháy và không thể dừng lại!"
  if (props.streak >= 3) return "Ba ngày trong! Bạn đang xây dựng momentum. Tiếp tục đẩy mạnh!"
  return "Mỗi hành trình bắt đầu với một bước đầu tiên. Bạn đang làm tốt!"
}

const getDayClass = (date) => {
  const today = new Date()
  const isToday = date.toDateString() === today.toDateString()
  const isStudied = date <= props.lastStudyDate && date >= new Date(props.lastStudyDate.getTime() - 24 * 60 * 60 * 1000)
  
  if (isToday) {
    return 'bg-orange-500 text-white'
  } else if (isStudied) {
    return 'bg-green-500 text-white'
  } else {
    return 'bg-gray-200 text-gray-600'
  }
}

const closeCalendar = () => {
  showCalendar.value = false
}

const openCalendar = () => {
  showCalendar.value = true
}

// Expose method to parent
defineExpose({
  openCalendar
})
</script>

<style scoped>
.learning-streak {
  @apply inline-block;
}

.animate-ping {
  animation: ping 1s cubic-bezier(0, 0, 0.2, 1) infinite;
}

@keyframes ping {
  75%, 100% {
    transform: scale(2);
    opacity: 0;
  }
}
</style>
