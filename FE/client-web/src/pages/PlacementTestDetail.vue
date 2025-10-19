<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Loading Overlay -->
    <div v-if="isLoading" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 flex items-center space-x-3">
        <svg class="animate-spin h-6 w-6 text-blue-500" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
          <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
          <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span class="text-gray-700">Đang tải bài thi...</span>
      </div>
    </div>

    <!-- Header -->
    <DashboardHeader
      :user="userProfile"
      :streak="learningStreak"
      :last-study-date="userProfile.lastStudyDate"
      :notification-count="notificationStore.unreadCount"
      :notifications="notificationStore.notifications"
      @logout="handleLogout"
      @notifications-toggle="toggleNotifications"
      @notification-click="handleNotificationClick"
      @mark-all-read="handleMarkAllRead"
      @view-all="handleViewAllNotifications"
    />

    <!-- Test Header -->
    <div class="bg-white shadow-sm border-b border-gray-100">
      <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4">
            <button 
              @click="goBack"
              class="p-2 hover:bg-gray-100 rounded-full transition-colors"
            >
              <svg class="w-6 h-6 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
              </svg>
            </button>
            <div>
              <h1 class="text-2xl font-bold text-gray-900">{{ testDetail.title }}</h1>
              <p class="text-gray-600">{{ testDetail.description || 'Bài thi đánh giá trình độ' }}</p>
            </div>
          </div>
          
          <div class="flex items-center space-x-4">
            <!-- Show countdown timer when test started, otherwise show total duration -->
            <div class="text-right">
              <div class="text-sm text-gray-500">{{ testStarted ? 'Thời gian còn lại' : 'Thời gian' }}</div>
              <div class="text-lg font-semibold" :class="testStarted && timeRemaining < 300 ? 'text-red-600' : 'text-gray-900'">
                {{ testStarted ? timeDisplay : `${testDetail.duration} giây` }}
              </div>
            </div>
            <div class="text-right">
              <div class="text-sm text-gray-500">Số câu hỏi</div>
              <div class="text-lg font-semibold text-gray-900">{{ questionsCount }}</div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Main Content -->
    <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
      <!-- Test Instructions -->
      <div class="bg-white rounded-lg shadow-sm border border-gray-200 p-6 mb-6">
        <h2 class="text-lg font-semibold text-gray-900 mb-4">Hướng dẫn làm bài</h2>
        <div class="space-y-3 text-gray-700">
          <div class="flex items-start space-x-3">
            <div class="w-6 h-6 bg-blue-100 rounded-full flex items-center justify-center flex-shrink-0 mt-0.5">
              <span class="text-blue-600 text-sm font-medium">1</span>
            </div>
            <p>Đọc kỹ câu hỏi và các lựa chọn trả lời</p>
          </div>
          <div class="flex items-start space-x-3">
            <div class="w-6 h-6 bg-blue-100 rounded-full flex items-center justify-center flex-shrink-0 mt-0.5">
              <span class="text-blue-600 text-sm font-medium">2</span>
            </div>
            <p>Chọn đáp án đúng nhất cho mỗi câu hỏi</p>
          </div>
          <div class="flex items-start space-x-3">
            <div class="w-6 h-6 bg-blue-100 rounded-full flex items-center justify-center flex-shrink-0 mt-0.5">
              <span class="text-blue-600 text-sm font-medium">3</span>
            </div>
            <p>Bạn có thể thay đổi đáp án trước khi nộp bài</p>
          </div>
          <div class="flex items-start space-x-3">
            <div class="w-6 h-6 bg-blue-100 rounded-full flex items-center justify-center flex-shrink-0 mt-0.5">
              <span class="text-blue-600 text-sm font-medium">4</span>
            </div>
            <p>Nhấn "Nộp bài" khi hoàn thành tất cả câu hỏi</p>
          </div>
        </div>
      </div>

      <!-- Test Questions -->
      <div v-if="!testStarted" class="text-center py-12">
        <div class="w-24 h-24 mx-auto mb-6 bg-blue-100 rounded-full flex items-center justify-center">
          <svg class="w-12 h-12 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
          </svg>
        </div>
        <h3 class="text-xl font-semibold text-gray-900 mb-2">Sẵn sàng bắt đầu?</h3>
        <p class="text-gray-600 mb-6">Bài thi sẽ bắt đầu ngay khi bạn nhấn nút bên dưới</p>
        <button 
          @click="startTest"
          class="bg-blue-600 hover:bg-blue-700 text-white px-8 py-3 rounded-lg font-medium transition-colors"
        >
          Bắt đầu làm bài
        </button>
      </div>

      <!-- Test Interface -->
      <div v-else class="space-y-6">
        <!-- Progress Bar -->
        <div class="bg-white rounded-lg shadow-sm border border-gray-200 p-4">
          <div class="flex items-center justify-between mb-2">
            <span class="text-sm font-medium text-gray-700">Tiến độ</span>
            <span class="text-sm text-gray-500">{{ currentQuestionIndex + 1 }} / {{ questionsCount }}</span>
          </div>
          <div class="w-full bg-gray-200 rounded-full h-2">
            <div 
              class="bg-blue-600 h-2 rounded-full transition-all duration-300"
              :style="{ width: (questionsCount > 0 ? ((currentQuestionIndex + 1) / questionsCount) * 100 : 0) + '%' }"
            ></div>
          </div>
        </div>

        <!-- Current Question -->
        <div class="bg-white rounded-lg shadow-sm border border-gray-200 p-6">
          <div class="mb-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-4">
              Câu {{ currentQuestionIndex + 1 }}: {{ currentQuestion.stem }}
            </h3>
            
            <!-- Question Type Badge -->
            <div class="inline-flex items-center px-3 py-1 rounded-full text-sm font-medium bg-blue-100 text-blue-800 mb-4">
              {{ getQuestionTypeLabel(currentQuestion.type) }}
            </div>
          </div>

          <!-- Answer Options -->
          <div class="space-y-3">
            <label 
              v-for="(answer, index) in currentQuestion.answers" 
              :key="answer.id"
              class="flex items-center p-4 border rounded-lg cursor-pointer transition-colors"
              :class="{
                'border-blue-500 bg-blue-50': !showExamResults && selectedAnswers[currentQuestionIndex] === answer.id,
                'border-green-500 bg-green-50': showExamResults && isAnswerCorrect(answer),
                'border-red-300 bg-red-50': showExamResults && selectedAnswers[currentQuestionIndex] === answer.id && !isAnswerCorrect(answer),
                'border-gray-200 hover:bg-gray-50': !showExamResults
              }"
            >
              <input 
                type="radio" 
                :name="`question-${currentQuestionIndex}`"
                :value="answer.id"
                v-model="selectedAnswers[currentQuestionIndex]"
                class="sr-only"
                :disabled="showExamResults"
              />
              <div class="flex items-center space-x-3 w-full">
                <div 
                  class="w-6 h-6 rounded-full border-2 flex items-center justify-center"
                  :class="{
                    'border-blue-500 bg-blue-500': !showExamResults && selectedAnswers[currentQuestionIndex] === answer.id,
                      'border-green-500 bg-green-500': showExamResults && isAnswerCorrect(answer),
                      'border-red-500 bg-red-500': showExamResults && selectedAnswers[currentQuestionIndex] === answer.id && !isAnswerCorrect(answer),
                      'border-gray-300': !(showExamResults && (isAnswerCorrect(answer) || (selectedAnswers[currentQuestionIndex] === answer.id && !isAnswerCorrect(answer))))
                  }"
                >
                    <div 
                      v-if="showExamResults && isAnswerCorrect(answer)"
                    class="w-2 h-2 bg-white rounded-full"
                  ></div>
                  <div 
                    v-else-if="selectedAnswers[currentQuestionIndex] === answer.id"
                    class="w-2 h-2 bg-white rounded-full"
                  ></div>
                </div>
                <span class="text-gray-900">{{ answer.answer }}</span>
              </div>
            </label>
          </div>
        </div>

        <!-- Navigation -->
        <div class="flex items-center justify-between">
          <button 
            @click="previousQuestion"
            :disabled="currentQuestionIndex === 0"
            class="px-6 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
          >
            Câu trước
          </button>
          
          <div class="flex items-center space-x-3">
            <button 
              v-if="currentQuestionIndex < questionsCount - 1"
              @click="nextQuestion"
              class="px-6 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-colors"
            >
              Câu tiếp theo
            </button>
            <button 
              v-else
              @click="submitTest()"
              class="px-6 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors"
            >
              Nộp bài
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Practice Result Modal -->
    <div v-if="isPracticeMode && showResults" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg shadow-lg w-full max-w-md p-6">
        <h3 class="text-xl font-semibold text-gray-900 mb-4">Kết quả luyện tập</h3>
        <div class="space-y-2 text-gray-700 mb-4">
          <div class="flex justify-between"><span>Tổng câu hỏi</span><span>{{ questionsCount }}</span></div>
          <div class="flex justify-between"><span>Trả lời đúng</span><span>{{ correctCount }}</span></div>
          <div class="flex justify-between"><span>Điểm</span><span>{{ Math.round((correctCount / (questionsCount || 1)) * 100) }}%</span></div>
        </div>
        <div class="flex justify-end gap-2">
          <button @click="goBack" class="px-4 py-2 border rounded-lg text-gray-700 hover:bg-gray-50">Quay lại</button>
          <button @click="resetPractice" class="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">Làm lại</button>
        </div>
      </div>
    </div>

    <!-- Exam Result Modal -->
    <div v-if="!isPracticeMode && showExamResults" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg shadow-lg w-full max-w-md p-6">
        <h3 class="text-xl font-semibold text-gray-900 mb-4">Kết quả bài thi</h3>
        <div class="space-y-2 text-gray-700 mb-4">
          <div class="flex justify-between"><span>Tổng câu hỏi</span><span>{{ questionsCount }}</span></div>
          <div class="flex justify-between"><span>Trả lời đúng</span><span>{{ examCorrectAnswers }}</span></div>
          <div class="flex justify-between"><span>Điểm</span><span>{{ examScore }}%</span></div>
        </div>
        <div class="mb-4 p-3 bg-blue-50 rounded-lg">
          <p class="text-sm text-blue-800">
            <span class="font-medium">Lưu ý:</span> Đáp án đúng được hiển thị màu xanh, đáp án sai được hiển thị màu đỏ.
          </p>
        </div>
        <div class="flex justify-end gap-2">
          <button @click="goBack" class="px-4 py-2 border rounded-lg text-gray-700 hover:bg-gray-50">Quay lại</button>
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
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import NotificationToast from '../components/NotificationToast.vue'
import { getPlacementById, createPlacementAttempt, updatePlacementAttempt, createPlacementDetail } from '../services/placementService'
import { introspectToken } from '../services/userService'
import { removeToken } from '../stores/localStorage'

const router = useRouter()
const route = useRoute()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

// State
const isLoading = ref(false)
const testDetail = ref({})
const testStarted = ref(false)
const currentQuestionIndex = ref(0)
const selectedAnswers = ref({})
const timeRemaining = ref(0)
const timerInterval = ref(null)
const showResults = ref(false)
const correctCount = ref(0)
const placementAttemptId = ref(null)
const showExamResults = ref(false)
const examScore = ref(0)
const examCorrectAnswers = ref(0)
const isPracticeMode = computed(() => (route.query?.mode === 'practice'))

// User profile data
const userProfile = computed(() => {
  if (userStore.user) {
    return {
      name: userStore.userName || 'User',
      level: userStore.userLevel || 'Beginner',
      xp: userStore.userProgress || 0,
      avatar: userStore.userAvatar || null,
      lastStudyDate: new Date()
    }
  }
  return {
    name: 'User',
    level: 'Beginner',
    xp: 0,
    avatar: null,
    lastStudyDate: new Date()
  }
})

const learningStreak = computed(() => userStore.userStreak || 12)

// Timer display
const timeDisplay = computed(() => {
  const minutes = Math.floor(timeRemaining.value / 60)
  const seconds = timeRemaining.value % 60
  return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
})

const calculatePracticeScore = () => {
  let correct = 0
  const questions = testDetail.value?.questions || []
  questions.forEach((q, qIndex) => {
    const selected = selectedAnswers.value[qIndex]
    const answers = q?.answers || []
  const correctAnswer = answers.find(a => isAnswerCorrect(a))
    // Normalize ids to string to avoid type mismatch between number/string ids
    const selectedId = selected !== undefined && selected !== null ? String(selected) : null
    const correctId = correctAnswer ? String(correctAnswer.id) : null
    if (correctId && selectedId && selectedId === correctId) {
      correct += 1
    }
  })
  correctCount.value = correct
}

const calculateCorrectAnswers = () => {
  let correct = 0
  const questions = testDetail.value?.questions || []
  questions.forEach((q, qIndex) => {
    const selected = selectedAnswers.value[qIndex]
    const answers = q?.answers || []
  const correctAnswer = answers.find(a => isAnswerCorrect(a))
    const selectedId = selected !== undefined && selected !== null ? String(selected) : null
    const correctId = correctAnswer ? String(correctAnswer.id) : null
    if (correctId && selectedId && selectedId === correctId) {
      correct += 1
    }
  })
  return correct
}

// Get userId from introspect API
const getUserIdFromIntrospect = async () => {
  try {
    const response = await introspectToken()
    console.log('Introspect response:', response)
    
    if (response && response.code === 0 && response.result) {
      const introspectData = response.result
      const userId = introspectData.sub || introspectData.userId || introspectData.id || introspectData.accountId || null
      console.log('User ID from introspect:', userId)
      return userId
    }
    return null
  } catch (error) {
    console.error('Error getting userId from introspect:', error)
    return null
  }
}

const resetPractice = async () => {
  try {
    // Get userId from introspect API
    const userId = await getUserIdFromIntrospect()
    if (!userId) {
      showErrorNotification('Lỗi', 'Không thể lấy thông tin người dùng. Vui lòng đăng nhập lại.')
      return
    }
    
    // Create new placement attempt for practice reset
    const attemptData = {
      userId: userId,
      status: 'IN_PROGRESS',
      score: 0,
      estimatedLevel: userStore.userLevel || 'NONE',
      totalQuestions: questionsCount.value,
      answered: 0,
      correct: 0,
      startedAt: new Date().toISOString(),
      grammarScore: 0,
      vocabScore: 0,
      readingScore: 0,
      listeningScore: 0
    }
    
    const attemptResponse = await createPlacementAttempt(attemptData)
    console.log('New placement attempt created for practice reset:', attemptResponse)
    
    if (attemptResponse && attemptResponse.code === 0 && attemptResponse.result) {
      placementAttemptId.value = attemptResponse.result.id
    } else if (attemptResponse && attemptResponse.data) {
      placementAttemptId.value = attemptResponse.data.id
    }
    
    showResults.value = false
    correctCount.value = 0
    currentQuestionIndex.value = 0
    selectedAnswers.value = {}
    timeRemaining.value = testDetail.value.duration || 3600
    if (testStarted.value) {
      stopTimer()
      startTimer()
    }
  } catch (error) {
    console.error('Error resetting practice:', error)
    showErrorNotification('Lỗi', 'Không thể reset bài luyện tập. Vui lòng thử lại.')
  }
}

// Current question
const currentQuestion = computed(() => {
  if (!testDetail.value.questions || testDetail.value.questions.length === 0) {
    return {}
  }
  return testDetail.value.questions[currentQuestionIndex.value] || {}
})

// Questions count (fallback to questions length)
const questionsCount = computed(() => {
  const list = testDetail.value?.questions
  if (Array.isArray(list)) return list.length
  return Number(testDetail.value?.questionsCount) || 0
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Load test detail
const loadTestDetail = async () => {
  isLoading.value = true
  try {
    const testId = route.params.id
    if (!testId) {
      showErrorNotification('Lỗi', 'Không tìm thấy ID bài thi')
      router.push('/exercises')
      return
    }

    const response = await getPlacementById(testId)
    console.log('Test detail response:', response)
    
    if (response && response.code === 0 && response.result) {
      testDetail.value = response.result
    } else if (response && response.data) {
      testDetail.value = response.data
    } else {
      showErrorNotification('Lỗi', 'Không thể tải thông tin bài thi')
      router.push('/exercises')
    }
  } catch (error) {
    console.error('Error loading test detail:', error)
    showErrorNotification('Lỗi', 'Không thể tải thông tin bài thi')
    router.push('/exercises')
  } finally {
    isLoading.value = false
  }
}

// Test functions
const startTest = async () => {
  try {
    // Get userId from introspect API
    const userId = await getUserIdFromIntrospect()
    if (!userId) {
      showErrorNotification('Lỗi', 'Không thể lấy thông tin người dùng. Vui lòng đăng nhập lại.')
      return
    }
    
    // Create placement attempt
    const attemptData = {
      userId: userId,
      status: 'IN_PROGRESS',
      score: 0,
      estimatedLevel: userStore.userLevel || 'NONE',
      totalQuestions: questionsCount.value,
      answered: 0,
      correct: 0,
      startedAt: new Date().toISOString(),
      grammarScore: 0,
      vocabScore: 0,
      readingScore: 0,
      listeningScore: 0
    }
    
    const attemptResponse = await createPlacementAttempt(attemptData)
    console.log('Placement attempt created:', attemptResponse)
    
    if (attemptResponse && attemptResponse.code === 0 && attemptResponse.result) {
      placementAttemptId.value = attemptResponse.result.id
    } else if (attemptResponse && attemptResponse.data) {
      placementAttemptId.value = attemptResponse.data.id
    }
    
    testStarted.value = true
    // Initialize timer with test duration (convert from seconds to seconds)
    timeRemaining.value = testDetail.value.duration || 3600 // Default 1 hour if no duration
    startTimer()
    showSuccessNotification('Bắt đầu', 'Bài thi đã bắt đầu. Chúc bạn làm bài tốt!')
  } catch (error) {
    console.error('Error creating placement attempt:', error)
    showErrorNotification('Lỗi', 'Không thể bắt đầu bài thi. Vui lòng thử lại.')
  }
}

const startTimer = () => {
  timerInterval.value = setInterval(() => {
    if (timeRemaining.value > 0) {
      timeRemaining.value--
    } else {
      // Time's up - auto submit
      clearInterval(timerInterval.value)
      showErrorNotification('Hết thời gian', 'Thời gian làm bài đã hết. Bài thi sẽ được nộp tự động.')
      submitTest(true)
    }
  }, 1000)
}

const stopTimer = () => {
  if (timerInterval.value) {
    clearInterval(timerInterval.value)
    timerInterval.value = null
  }
}

const nextQuestion = () => {
  if (currentQuestionIndex.value < questionsCount.value - 1) {
    currentQuestionIndex.value++
  }
}

const previousQuestion = () => {
  if (currentQuestionIndex.value > 0) {
    currentQuestionIndex.value--
  }
}

const submitTest = async (force = false) => {
  const answeredQuestions = getAnsweredCount()
  const totalQuestions = questionsCount.value
  
  if (isPracticeMode.value) {
    // In practice mode: always allow submit, compute score, show results and correct answers
    stopTimer()
    calculatePracticeScore()
    showResults.value = true
    showSuccessNotification('Hoàn thành luyện tập', 'Kết quả luyện tập đã sẵn sàng!')
    return
  }

  if (!force && answeredQuestions < totalQuestions) {
    showErrorNotification('Chưa hoàn thành', `Bạn còn ${totalQuestions - answeredQuestions} câu chưa trả lời`)
    return
  }
  
  try {
    // Get userId from introspect API
    const userId = await getUserIdFromIntrospect()
    if (!userId) {
      showErrorNotification('Lỗi', 'Không thể lấy thông tin người dùng. Vui lòng đăng nhập lại.')
      return
    }
    
    // Stop timer
    stopTimer()
    
    // Update placement attempt
    if (placementAttemptId.value) {
      const answeredQuestions = getAnsweredCount()
      const correctAnswers = calculateCorrectAnswers()
      const finishedAt = new Date().toISOString()
      const total = questionsCount.value || 0
      const score = total > 0 ? Math.round((correctAnswers / total) * 100) : 0

      const updateData = {
        status: 'SUBMITTED',
        score: score,
        estimatedLevel: correctAnswers === 0 ? 'BEGINNER' : 'NONE',
        totalQuestions: total,
        answered: answeredQuestions,
        correct: correctAnswers,
        finishedAt: finishedAt,
        grammarScore: 0,
        vocabScore: 0,
        readingScore: 0,
        listeningScore: 0
      }
      
    await updatePlacementAttempt(placementAttemptId.value, updateData)
    console.log('Placement attempt updated with results')
    
    // Show exam results popup
    examScore.value = score
    examCorrectAnswers.value = correctAnswers
    showExamResults.value = true
  }
  
  // Create placement details for each answered question
    const questions = testDetail.value.questions || []
    for (let i = 0; i < questions.length; i++) {
      const question = questions[i]
      const rawSelected = selectedAnswers.value[i]
      const selectedAnswerId = rawSelected !== undefined && rawSelected !== null ? String(rawSelected) : null

      if (selectedAnswerId) {
        // Find the selected answer and correct answer, normalize ids to string
        const selectedAnswer = question.answers?.find(a => String(a.id) === selectedAnswerId)
  const correctAnswer = question.answers?.find(a => isAnswerCorrect(a))

        const detailData = {
          attemptId: placementAttemptId.value,
          userId: userId,
          placementQuestionId: question.id,
          question: question.stem || question.question || '',
          placementAnswerId: selectedAnswerId,
          answered: selectedAnswer?.answer || '',
          answerCorrect: correctAnswer?.answer || '',
          correctAnswer: isAnswerCorrect(selectedAnswer),
          skill: question.skill || 'GRAMMAR' // Default to GRAMMAR if not specified
        }

        await createPlacementDetail(detailData)
        console.log(`Placement detail created for question ${i + 1}`)
      }
    }
    
    showSuccessNotification('Hoàn thành', 'Bài thi đã được nộp thành công!')
    
  } catch (error) {
    console.error('Error submitting test:', error)
    showErrorNotification('Lỗi', 'Không thể nộp bài thi. Vui lòng thử lại.')
  }
}

const goBack = () => {
  router.push('/exercises')
}

// Helper functions
const getQuestionTypeLabel = (type) => {
  const typeMap = {
    'SINGLE_CHOICE': 'Trắc nghiệm',
    'MULTIPLE_CHOICE': 'Nhiều lựa chọn',
    'FILL_IN_BLANK': 'Điền vào chỗ trống',
    'TRUE_FALSE': 'Đúng/Sai'
  }
  return typeMap[type] || type
}

// Count how many questions have been answered (non-null/undefined/empty)
const getAnsweredCount = () => {
  try {
    return Object.values(selectedAnswers.value || {}).filter(v => v !== undefined && v !== null && v !== '').length
  } catch (e) {
    return 0
  }
}

// Normalize correctness field: support both `isCorrect` and `correct` from API
const isAnswerCorrect = (answer) => {
  if (!answer) return false
  return answer.isCorrect === true || answer.correct === true
}

// Notification methods
const showSuccessNotification = (title, message) => {
  notificationData.value = {
    type: 'success',
    title,
    message
  }
  showNotification.value = true
}

const showErrorNotification = (title, message) => {
  notificationData.value = {
    type: 'error',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}

// Header methods
const handleLogout = () => {
  removeToken()
  userStore.clearUser()
  router.push('/login')
}

const handleNotificationClick = (notification) => {
  console.log('Notification clicked:', notification)
  notificationStore.markAsRead(notification.id)
}

const handleMarkAllRead = () => {
  console.log('Mark all as read')
  notificationStore.markAllAsRead()
}

const handleViewAllNotifications = () => {
  console.log('View all notifications')
}

const toggleNotifications = () => {
  console.log('Toggle notifications')
}

// Lifecycle
onMounted(async () => {
  console.log('PlacementTestDetail page mounted')
  await loadTestDetail()
})

onUnmounted(() => {
  // Clean up timer when component is unmounted
  stopTimer()
})
</script>

<style scoped>
/* Custom animations */
@keyframes fade-in {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}

.animate-fade-in {
  animation: fade-in 0.6s ease-out;
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
