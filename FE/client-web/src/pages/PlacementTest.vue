<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Header -->
    <div class="bg-white shadow-sm border-b">
      <div class="max-w-4xl mx-auto px-4 py-4">
        <div class="flex items-center justify-between">
          <div class="flex items-center space-x-4">
            <button @click="goBack" class="p-2 hover:bg-gray-100 rounded-lg transition-colors">
              <svg class="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
              </svg>
            </button>
            <div>
              <h1 class="text-xl font-semibold text-gray-900">Kiểm tra trình độ</h1>
              <p class="text-sm text-gray-600">{{ selectedLanguage === 'ENGLISH' ? 'Tiếng Anh' : 'Tiếng Nhật' }}</p>
            </div>
          </div>
          
          <!-- Timer -->
          <div class="flex items-center space-x-4">
            <div class="text-right">
              <div class="text-sm text-gray-500">Thời gian còn lại</div>
              <div class="text-lg font-mono font-semibold" :class="timeRemaining < 300 ? 'text-red-600' : 'text-gray-900'">
                {{ formatTime(timeRemaining) }}
              </div>
            </div>
            <div class="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
              <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
          </div>
        </div>
        
        <!-- Progress Bar -->
        <div class="mt-4">
          <div class="flex items-center justify-between text-sm text-gray-600 mb-2">
            <span>Tổng cộng {{ totalQuestions }} câu hỏi</span>
            <span :class="isAllQuestionsAnswered ? 'text-green-600 font-semibold' : 'text-gray-600'">
              {{ getAnsweredQuestionsCount() }} / {{ totalQuestions }} đã trả lời
              <span v-if="isAllQuestionsAnswered" class="ml-1">✓</span>
            </span>
          </div>
          <div class="w-full bg-gray-200 rounded-full h-2">
            <div 
              :class="[
                'h-2 rounded-full transition-all duration-300',
                isAllQuestionsAnswered ? 'bg-green-600' : 'bg-blue-600'
              ]"
              :style="{ width: `${(getAnsweredQuestionsCount() / totalQuestions) * 100}%` }"
            ></div>
          </div>
        </div>
      </div>
    </div>

    <!-- Main Content -->
    <div class="max-w-4xl mx-auto px-4 py-8">
      <div v-if="isLoading" class="text-center py-12">
        <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
        <p class="mt-4 text-gray-600">Đang tải câu hỏi...</p>
      </div>

      <!-- Questions List -->
      <div v-else-if="questions.length > 0" class="space-y-6">
        <div 
          v-for="(question, questionIndex) in questions" 
          :key="question.id"
          class="bg-white rounded-xl shadow-lg p-8"
        >
          <!-- Question Header -->
          <div class="mb-6">
            <div class="flex items-center space-x-2 mb-2">
              <span class="px-3 py-1 bg-blue-100 text-blue-800 text-sm font-medium rounded-full">
                {{ getSkillLabel(question.skill) }}
              </span>
              <span class="px-3 py-1 bg-gray-100 text-gray-800 text-sm font-medium rounded-full">
                {{ getDifficultyLabel(question.difficulty) }}
              </span>
            </div>
            <h2 class="text-lg font-semibold text-gray-900">Câu {{ questionIndex + 1 }}</h2>
          </div>

          <!-- Question Content -->
          <div class="mb-8">
            <div class="prose max-w-none">
              <p class="text-gray-900 text-lg leading-relaxed">{{ question.stem }}</p>
            </div>
            
            <!-- Question Media -->
            <div v-if="question.mediaUrl" class="mt-4">
              <!-- Audio -->
              <div v-if="question.mediaUrl.includes('.mp3') || question.mediaUrl.includes('.wav')" class="flex items-center space-x-4">
                <audio controls class="w-full">
                  <source :src="question.mediaUrl" type="audio/mpeg">
                  <source :src="question.mediaUrl" type="audio/wav">
                  Your browser does not support the audio element.
                </audio>
              </div>
              <!-- Image -->
              <div v-else class="flex justify-center">
                <img 
                  :src="question.mediaUrl" 
                  :alt="question.stem"
                  class="max-w-full h-auto rounded-lg shadow-sm cursor-pointer hover:opacity-90 transition-opacity"
                  @click="openImageModal(question.mediaUrl)"
                />
              </div>
            </div>
          </div>

          <!-- Answer Options based on Question Type -->
          <div class="space-y-4">
            <!-- SINGLE_CHOICE: Multiple choice with single selection -->
            <div v-if="question.type === 'SINGLE_CHOICE' && question.answers && question.answers.length > 0" class="space-y-3">
              <div 
                v-for="(answer, answerIndex) in question.answers" 
                :key="answer.id"
                class="flex items-center p-4 border-2 rounded-lg cursor-pointer transition-all duration-200 hover:shadow-md"
                :class="getAnswerClassForQuestion(answer.id, questionIndex, answerIndex)"
                @click="selectSingleAnswerForQuestion(answer.id, questionIndex)"
              >
                <div class="flex-shrink-0 w-8 h-8 rounded-full border-2 flex items-center justify-center mr-4"
                     :class="getAnswerIndicatorClassForQuestion(answer.id, questionIndex, answerIndex)">
                  <span class="text-sm font-medium">{{ String.fromCharCode(65 + answerIndex) }}</span>
                </div>
                <div class="flex-1">
                  <p class="text-gray-900">{{ answer.answer }}</p>
                </div>
                <div v-if="getUserAnswersForQuestion(questionIndex).includes(answer.id)" class="flex-shrink-0 ml-4">
                  <svg class="w-5 h-5 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                  </svg>
                </div>
              </div>
            </div>

            <!-- MULTI_CHOICE: Multiple choice with multiple selections -->
            <div v-if="question.type === 'MULTI_CHOICE' && question.answers && question.answers.length > 0" class="space-y-3">
              <div 
                v-for="(answer, answerIndex) in question.answers" 
                :key="answer.id"
                class="flex items-center p-4 border-2 rounded-lg cursor-pointer transition-all duration-200 hover:shadow-md"
                :class="getAnswerClassForQuestion(answer.id, questionIndex, answerIndex)"
                @click="selectAnswerForQuestion(answer.id, questionIndex)"
              >
                <div class="flex-shrink-0 w-8 h-8 rounded-full border-2 flex items-center justify-center mr-4"
                     :class="getAnswerIndicatorClassForQuestion(answer.id, questionIndex, answerIndex)">
                  <span class="text-sm font-medium">{{ String.fromCharCode(65 + answerIndex) }}</span>
                </div>
                <div class="flex-1">
                  <p class="text-gray-900">{{ answer.answer }}</p>
                </div>
                <div v-if="getUserAnswersForQuestion(questionIndex).includes(answer.id)" class="flex-shrink-0 ml-4">
                  <svg class="w-5 h-5 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                  </svg>
                </div>
              </div>
              <p class="text-sm text-gray-500 mt-2">💡 Bạn có thể chọn nhiều đáp án</p>
            </div>

            <!-- TRUE_FALSE: True/False options -->
            <div v-if="question.type === 'TRUE_FALSE'" class="space-y-3">
              <div 
                class="flex items-center p-4 border-2 rounded-lg cursor-pointer transition-all duration-200 hover:shadow-md"
                :class="getTrueFalseClassForQuestion(true, questionIndex)"
                @click="selectTrueFalseForQuestion(true, questionIndex)"
              >
                <div class="flex-shrink-0 w-8 h-8 rounded-full border-2 flex items-center justify-center mr-4"
                     :class="getTrueFalseIndicatorClassForQuestion(true, questionIndex)">
                  <svg class="w-5 h-5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                  </svg>
                </div>
                <div class="flex-1">
                  <p class="text-gray-900 font-medium">Đúng</p>
                </div>
              </div>
              <div 
                class="flex items-center p-4 border-2 rounded-lg cursor-pointer transition-all duration-200 hover:shadow-md"
                :class="getTrueFalseClassForQuestion(false, questionIndex)"
                @click="selectTrueFalseForQuestion(false, questionIndex)"
              >
                <div class="flex-shrink-0 w-8 h-8 rounded-full border-2 flex items-center justify-center mr-4"
                     :class="getTrueFalseIndicatorClassForQuestion(false, questionIndex)">
                  <svg class="w-5 h-5 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </div>
                <div class="flex-1">
                  <p class="text-gray-900 font-medium">Sai</p>
                </div>
              </div>
            </div>

            <!-- FILL_IN_BLANK: Text input for filling blanks -->
            <div v-if="question.type === 'FILL_IN_BLANK'" class="space-y-3">
              <div class="p-4 border-2 border-gray-200 rounded-lg">
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  Nhập câu trả lời của bạn:
                </label>
                <input 
                  type="text" 
                  :value="getFillInBlankAnswerForQuestion(questionIndex)"
                  @input="updateFillInBlankAnswerForQuestion($event.target.value, questionIndex)"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  placeholder="Nhập câu trả lời..."
                />
              </div>
            </div>

            <!-- SENTENCE_REORDER: Drag and drop for sentence ordering -->
            <div v-if="question.type === 'SENTENCE_REORDER'" class="space-y-3">
              <div class="p-4 border-2 border-gray-200 rounded-lg">
                <p class="text-sm font-medium text-gray-700 mb-3">Sắp xếp các câu theo thứ tự đúng:</p>
                <div class="space-y-2">
                  <div 
                    v-for="(sentence, index) in getSentenceOrderForQuestion(questionIndex)"
                    :key="index"
                    class="flex items-center p-3 bg-gray-50 rounded-lg cursor-move"
                    draggable="true"
                    @dragstart="handleDragStart($event, index, questionIndex)"
                    @dragover="handleDragOver($event)"
                    @drop="handleDrop($event, index, questionIndex)"
                  >
                    <div class="flex-shrink-0 w-6 h-6 bg-blue-100 text-blue-800 rounded-full flex items-center justify-center text-xs font-medium mr-3">
                      {{ index + 1 }}
                    </div>
                    <div class="flex-1">
                      <p class="text-gray-900">{{ sentence }}</p>
                    </div>
                    <div class="flex-shrink-0">
                      <svg class="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 8h16M4 16h16" />
                      </svg>
                    </div>
                  </div>
                </div>
                <p class="text-sm text-gray-500 mt-2">💡 Kéo thả để sắp xếp thứ tự</p>
              </div>
            </div>

            <!-- OPEN_ENDED: Textarea for open-ended answers -->
            <div v-if="question.type === 'OPEN_ENDED'" class="space-y-3">
              <div class="p-4 border-2 border-gray-200 rounded-lg">
                <label class="block text-sm font-medium text-gray-700 mb-2">
                  Viết câu trả lời của bạn:
                </label>
                <textarea 
                  :value="getOpenEndedAnswerForQuestion(questionIndex)"
                  @input="updateOpenEndedAnswerForQuestion($event.target.value, questionIndex)"
                  rows="4"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                  placeholder="Nhập câu trả lời chi tiết..."
                ></textarea>
                <p class="text-sm text-gray-500 mt-1">Tối thiểu 10 ký tự</p>
              </div>
            </div>

            <!-- LISTENING: Audio player with answer options -->
            <div v-if="question.type === 'LISTENING'" class="space-y-4">
              <!-- Audio Player -->
              <div v-if="question.mediaUrl" class="p-4 bg-gray-50 rounded-lg">
                <p class="text-sm font-medium text-gray-700 mb-3">Nghe audio và chọn câu trả lời:</p>
                <audio controls class="w-full">
                  <source :src="question.mediaUrl" type="audio/mpeg">
                  <source :src="question.mediaUrl" type="audio/wav">
                  <source :src="question.mediaUrl" type="audio/ogg">
                  Trình duyệt của bạn không hỗ trợ phát âm thanh.
                </audio>
              </div>
              
              <!-- Answer Options -->
              <div v-if="question.answers && question.answers.length > 0" class="space-y-3">
                <div 
                  v-for="(answer, answerIndex) in question.answers" 
                  :key="answer.id"
                  class="flex items-center p-4 border-2 rounded-lg cursor-pointer transition-all duration-200 hover:shadow-md"
                  :class="getAnswerClassForQuestion(answer.id, questionIndex, answerIndex)"
                  @click="selectAnswerForQuestion(answer.id, questionIndex)"
                >
                  <div class="flex-shrink-0 w-8 h-8 rounded-full border-2 flex items-center justify-center mr-4"
                       :class="getAnswerIndicatorClassForQuestion(answer.id, questionIndex, answerIndex)">
                    <span class="text-sm font-medium">{{ String.fromCharCode(65 + answerIndex) }}</span>
                  </div>
                  <div class="flex-1">
                    <p class="text-gray-900">{{ answer.answer }}</p>
                  </div>
                  <div v-if="getUserAnswersForQuestion(questionIndex).includes(answer.id)" class="flex-shrink-0 ml-4">
                    <svg class="w-5 h-5 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
                    </svg>
                  </div>
                </div>
              </div>
            </div>

            <!-- SPEAKING: Recording interface -->
            <div v-if="question.type === 'SPEAKING'" class="space-y-4">
              <div class="p-4 border-2 border-gray-200 rounded-lg">
                <p class="text-sm font-medium text-gray-700 mb-3">Ghi âm câu trả lời của bạn:</p>
                <div class="flex items-center space-x-4">
                  <button 
                    @click="toggleRecording(questionIndex)"
                    class="flex items-center px-4 py-2 rounded-lg transition-colors"
                    :class="isRecording(questionIndex) ? 'bg-red-600 text-white' : 'bg-blue-600 text-white hover:bg-blue-700'"
                  >
                    <svg v-if="!isRecording(questionIndex)" class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11a7 7 0 01-7 7m0 0a7 7 0 01-7-7m7 7v4m0 0H8m4 0h4m-4-8a3 3 0 01-3-3V5a3 3 0 116 0v6a3 3 0 01-3 3z" />
                    </svg>
                    <svg v-else class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 10a1 1 0 011-1h4a1 1 0 011 1v4a1 1 0 01-1 1h-4a1 1 0 01-1-1v-4z" />
                    </svg>
                    {{ isRecording(questionIndex) ? 'Dừng ghi âm' : 'Bắt đầu ghi âm' }}
                  </button>
                  
                  <div v-if="getRecordingDuration(questionIndex) > 0" class="flex items-center space-x-2">
                    <span class="text-sm text-gray-600">Thời gian: {{ formatDuration(getRecordingDuration(questionIndex)) }}</span>
                  </div>
                </div>
                
                <div v-if="getRecordingUrl(questionIndex)" class="mt-4">
                  <p class="text-sm text-gray-700 mb-2">Bản ghi âm của bạn:</p>
                  <audio controls class="w-full">
                    <source :src="getRecordingUrl(questionIndex)" type="audio/webm">
                    <source :src="getRecordingUrl(questionIndex)" type="audio/wav">
                    Trình duyệt của bạn không hỗ trợ phát âm thanh.
                  </audio>
                </div>
              </div>
            </div>
          </div>
          
          <!-- No Answers Available for unsupported question types -->
          <div v-if="!isSupportedQuestionType(question.type)" class="text-center py-8">
            <div class="text-gray-500 mb-4">
              <svg class="w-12 h-12 mx-auto mb-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.172 16.172a4 4 0 015.656 0M9 12h6m-6-4h6m2 5.291A7.962 7.962 0 0112 15c-2.34 0-4.29-1.009-5.824-2.709M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
              </svg>
              <p class="text-lg font-medium">Loại câu hỏi không được hỗ trợ</p>
              <p class="text-sm">Loại câu hỏi "{{ question.type }}" chưa được hỗ trợ trong phiên bản này.</p>
            </div>
          </div>
        </div>

        <!-- Finish Test Button -->
        <div class="text-center mt-8">
          <button 
            @click="finishTest"
            :disabled="!isAllQuestionsAnswered || isSubmitting"
            :class="[
              'px-8 py-3 font-semibold rounded-lg transition-colors flex items-center justify-center mx-auto',
              (isAllQuestionsAnswered && !isSubmitting)
                ? 'bg-green-600 text-white hover:bg-green-700 cursor-pointer' 
                : 'bg-gray-300 text-gray-500 cursor-not-allowed'
            ]"
          >
            <svg v-if="isSubmitting" class="animate-spin w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
            </svg>
            <svg v-else class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
            <span v-if="isSubmitting">Đang xử lý...</span>
            <span v-else-if="isAllQuestionsAnswered">Hoàn thành bài kiểm tra</span>
            <span v-else>Hoàn thành bài kiểm tra ({{ getAnsweredQuestionsCount() }}/{{ totalQuestions }})</span>
          </button>
          
          <!-- Warning message when not all questions answered -->
          <div v-if="!isAllQuestionsAnswered" class="mt-3 text-sm text-amber-600 flex items-center justify-center">
            <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
            Vui lòng trả lời tất cả câu hỏi trước khi hoàn thành
          </div>
        </div>
      </div>

      <!-- Results Modal -->
      <div v-if="showResults" class="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50">
        <div class="bg-white rounded-2xl shadow-2xl max-w-2xl w-full mx-4 p-8">
          <div class="text-center">
            <div class="w-16 h-16 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-4">
              <svg class="w-8 h-8 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            </div>
            <h2 class="text-2xl font-bold text-gray-900 mb-2">Hoàn thành kiểm tra!</h2>
            <p class="text-gray-600 mb-6">Kết quả của bạn đã được lưu và chúng tôi sẽ gợi ý khóa học phù hợp.</p>
            
            <div class="bg-gray-50 rounded-lg p-6 mb-6">
              <h3 class="text-lg font-semibold text-gray-900 mb-4">Kết quả kiểm tra</h3>
              <div class="grid grid-cols-2 gap-4 text-center">
                <div>
                  <div class="text-2xl font-bold text-blue-600">{{ testResult.score }}%</div>
                  <div class="text-sm text-gray-600">Đúng/Tổng: {{ testResult.correct }}/{{ testResult.total }}</div>
                </div>
                <div>
                  <div class="text-2xl font-bold text-green-600">{{ getLevelDisplayName(testResult.level) }}</div>
                  <div class="text-sm text-gray-600">Trình độ</div>
                </div>
              </div>
            </div>
            
            <button 
              @click="continueToHome"
              class="px-8 py-3 bg-blue-600 text-white font-semibold rounded-lg hover:bg-blue-700 transition-colors"
            >
              Tiếp tục học tập
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Image Modal -->
    <div v-if="showImageModal" class="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-80">
      <div class="relative max-w-4xl max-h-[90vh] p-4">
        <button @click="closeImageModal" 
          class="absolute top-2 right-2 z-10 p-2 bg-black/50 text-white rounded-full hover:bg-black/70 transition-colors">
          <svg class="w-6 h-6" viewBox="0 0 24 24" fill="none" stroke="currentColor">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
          </svg>
        </button>
        <img :src="selectedImageUrl" 
          :alt="currentQuestion?.stem"
          class="max-w-full max-h-full object-contain rounded-lg shadow-2xl">
      </div>
    </div>

  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '../stores/userStore'
import { updateMyProfile, introspectToken } from '../services/userService'
import { getFirstPlacementTest, createPlacementAttempt, updatePlacementAttempt, createPlacementDetail } from '../services/placementService'
import { getToken } from '../stores/localStorage'

const router = useRouter()
const userStore = useUserStore()

// State
const selectedLanguage = ref('')
const questions = ref([])
const currentQuestionIndex = ref(0)
const selectedAnswers = ref([])
const userAnswers = ref({})
const isLoading = ref(true)
const isSubmitting = ref(false)
const showResults = ref(false)
const showImageModal = ref(false)
const selectedImageUrl = ref('')
const timeRemaining = ref(0) // Will be set from API response
const timer = ref(null)

// Test result
const testResult = ref({
  score: 0, // percentage
  level: 'BEGINNER',
  correct: 0,
  total: 0
})

// Computed
const currentQuestion = computed(() => questions.value[currentQuestionIndex.value])
const totalQuestions = computed(() => questions.value.length)

// Methods
const loadQuestions = async () => {
  try {
    isLoading.value = true
    
    // Get selected language from localStorage
    selectedLanguage.value = localStorage.getItem('placement_language') || 'ENGLISH'
    
    // Try to get cached API response from localStorage first
    const cachedResponse = localStorage.getItem('placement_test_data')
    let response = null
    
    if (cachedResponse) {
      try {
        response = JSON.parse(cachedResponse)
      } catch (parseError) {
      }
    }
    
    // If no cached response, call API as fallback
    if (!response) {
      response = await getFirstPlacementTest(selectedLanguage.value)
    }
    
    // Process the response
    if (response && response.code === 0 && response.result) {
      // Set duration from API response (in seconds)
      if (response.result.duration) {
        timeRemaining.value = response.result.duration
      } else {
        timeRemaining.value = 1800 // Default 30 minutes if no duration
      }
      
      // If API returns questions, use them
      if (response.result.questions && Array.isArray(response.result.questions)) {
        questions.value = response.result.questions
      } else {
        // Fallback to mock questions if API doesn't return questions
        questions.value = generateMockQuestions(selectedLanguage.value)
      }
    } else {
      // Fallback to mock questions if API fails
      timeRemaining.value = 1800 // Default 30 minutes
      questions.value = generateMockQuestions(selectedLanguage.value)
    }
    
    // Initialize user answers
    questions.value.forEach((question, index) => {
      userAnswers.value[index] = []
    })
    
    // Create placement attempt with IN_PROGRESS status
    await createInitialAttempt()
    
    // Start timer
    startTimer()
    
    isLoading.value = false
  } catch (error) {
    
    // Fallback to mock questions
    selectedLanguage.value = localStorage.getItem('placement_language') || 'ENGLISH'
    questions.value = generateMockQuestions(selectedLanguage.value)
    
    // Initialize user answers
    questions.value.forEach((question, index) => {
      userAnswers.value[index] = []
    })
    
    // Start timer
    startTimer()
    
    isLoading.value = false
  }
}


const selectAnswer = (answerId) => {
  const currentAnswers = userAnswers.value[currentQuestionIndex.value] || []
  
  if (currentAnswers.includes(answerId)) {
    // Remove if already selected
    userAnswers.value[currentQuestionIndex.value] = currentAnswers.filter(id => id !== answerId)
  } else {
    // Add to selection
    userAnswers.value[currentQuestionIndex.value] = [...currentAnswers, answerId]
  }
  
  // Update selected answers for current question
  selectedAnswers.value = userAnswers.value[currentQuestionIndex.value] || []
}

const selectAnswerForQuestion = (answerId, questionIndex) => {
  const currentAnswers = userAnswers.value[questionIndex] || []
  
  if (currentAnswers.includes(answerId)) {
    // Remove if already selected
    userAnswers.value[questionIndex] = currentAnswers.filter(id => id !== answerId)
  } else {
    // Add to selection
    userAnswers.value[questionIndex] = [...currentAnswers, answerId]
  }
}

const selectSingleAnswerForQuestion = (answerId, questionIndex) => {
  // For single choice, only one answer can be selected
  userAnswers.value[questionIndex] = [answerId]
}

const selectTrueFalseForQuestion = (value, questionIndex) => {
  // Store true/false as string
  userAnswers.value[questionIndex] = [value.toString()]
}

const getTrueFalseClassForQuestion = (value, questionIndex) => {
  const isSelected = getUserAnswersForQuestion(questionIndex).includes(value.toString())
  if (isSelected) {
    return value ? 'border-green-500 bg-green-50' : 'border-red-500 bg-red-50'
  }
  return 'border-gray-200 hover:border-gray-300'
}

const getTrueFalseIndicatorClassForQuestion = (value, questionIndex) => {
  const isSelected = getUserAnswersForQuestion(questionIndex).includes(value.toString())
  if (isSelected) {
    return value ? 'border-green-500 bg-green-500 text-white' : 'border-red-500 bg-red-500 text-white'
  }
  return 'border-gray-300 text-gray-600'
}

const getUserAnswersForQuestion = (questionIndex) => {
  return userAnswers.value[questionIndex] || []
}

const getAnsweredQuestionsCount = () => {
  return Object.values(userAnswers.value).filter(answers => answers && answers.length > 0).length
}

// Check if all questions are answered
const isAllQuestionsAnswered = computed(() => {
  if (!questions.value || questions.value.length === 0) return false
  
  for (let i = 0; i < questions.value.length; i++) {
    const answers = userAnswers.value[i] || []
    if (!answers || answers.length === 0) {
      return false
    }
    
    // For fill-in-blank and open-ended questions, check if answer is not empty
    const question = questions.value[i]
    if (question.type === 'FILL_IN_BLANK' || question.type === 'OPEN_ENDED') {
      const answerText = answers[0] || ''
      if (!answerText.trim()) {
        return false
      }
    }
  }
  
  return true
})

// Fill in blank functions
const getFillInBlankAnswerForQuestion = (questionIndex) => {
  const answers = userAnswers.value[questionIndex] || []
  return answers[0] || ''
}

const updateFillInBlankAnswerForQuestion = (value, questionIndex) => {
  userAnswers.value[questionIndex] = [value]
}

// Open ended functions
const getOpenEndedAnswerForQuestion = (questionIndex) => {
  const answers = userAnswers.value[questionIndex] || []
  return answers[0] || ''
}

const updateOpenEndedAnswerForQuestion = (value, questionIndex) => {
  userAnswers.value[questionIndex] = [value]
}


const handleDragStart = (event, index, questionIndex) => {
  event.dataTransfer.setData('text/plain', index.toString())
  event.dataTransfer.effectAllowed = 'move'
}

const handleDragOver = (event) => {
  event.preventDefault()
  event.dataTransfer.dropEffect = 'move'
}

const handleDrop = (event, dropIndex, questionIndex) => {
  event.preventDefault()
  const dragIndex = parseInt(event.dataTransfer.getData('text/plain'))
  // Handle reordering logic here
  console.log(`Moving item from ${dragIndex} to ${dropIndex} for question ${questionIndex}`)
}

// Recording functions for SPEAKING questions
const recordingStates = ref({})
const recordingDurations = ref({})
const recordingUrls = ref({})

const isRecording = (questionIndex) => {
  return recordingStates.value[questionIndex] || false
}

const getRecordingDuration = (questionIndex) => {
  return recordingDurations.value[questionIndex] || 0
}

const getRecordingUrl = (questionIndex) => {
  return recordingUrls.value[questionIndex] || null
}

const toggleRecording = async (questionIndex) => {
  if (isRecording(questionIndex)) {
    // Stop recording
    recordingStates.value[questionIndex] = false
    // In real app, stop MediaRecorder and save the recording
  } else {
    // Start recording
    recordingStates.value[questionIndex] = true
    recordingDurations.value[questionIndex] = 0
    
    // Start timer
    const timer = setInterval(() => {
      if (isRecording(questionIndex)) {
        recordingDurations.value[questionIndex]++
      } else {
        clearInterval(timer)
      }
    }, 1000)
    
    // In real app, start MediaRecorder
  }
}

const formatDuration = (seconds) => {
  const mins = Math.floor(seconds / 60)
  const secs = seconds % 60
  return `${mins}:${secs.toString().padStart(2, '0')}`
}

const isSupportedQuestionType = (questionType) => {
  const supportedTypes = [
    'SINGLE_CHOICE',
    'MULTI_CHOICE', 
    'TRUE_FALSE',
    'FILL_IN_BLANK',
    'SENTENCE_REORDER',
    'OPEN_ENDED',
    'LISTENING',
    'SPEAKING'
  ]
  return supportedTypes.includes(questionType)
}

// Get display name for level
const getLevelDisplayName = (level) => {
  const levelNames = {
    'BEGINNER': 'Mới bắt đầu',
    'A1': 'A1 - Cơ bản',
    'A2': 'A2 - Sơ cấp',
    'B1': 'B1 - Trung cấp',
    'B2': 'B2 - Trung cấp cao',
    'C1': 'C1 - Cao cấp',
    'C2': 'C2 - Thành thạo',
    'N5': 'N5 - Cơ bản',
    'N4': 'N4 - Sơ cấp',
    'N3': 'N3 - Trung cấp',
    'N2': 'N2 - Trung cấp cao',
    'N1': 'N1 - Cao cấp'
  }
  return levelNames[level] || level
}

// Cache for introspect user ID to avoid multiple API calls
let introspectUserIdCache = {
  userId: null,
  timestamp: 0,
  cacheDuration: 60000 // 1 phút
}

// Get user ID from introspect API
const getUserIdFromIntrospect = async () => {
  // Check cache first
  const now = Date.now()
  if (introspectUserIdCache.userId && 
      (now - introspectUserIdCache.timestamp) < introspectUserIdCache.cacheDuration) {
    return introspectUserIdCache.userId
  }

  try {
    const response = await introspectToken()
    
    if (response && response.code === 0 && response.result) {
      const introspectData = response.result
      // Try different possible field names for user ID
      const userId = introspectData.sub || introspectData.userId || introspectData.id || introspectData.accountId || null
      
      // Update cache
      introspectUserIdCache = {
        userId,
        timestamp: now,
        cacheDuration: 60000
      }
      
      return userId
    }
    
    return null
  } catch (error) {
    return null
  }
}


// Create initial attempt when test starts
const createInitialAttempt = async () => {
  try {
    // Ensure user profile is loaded
    if (!userStore.user && !userStore.isLoading) {
      await userStore.fetchUserProfile(true) // Skip redirect
    }
    
    let userId = userStore.userId || 'anonymous'
    
    // If still anonymous, try to get from introspect API
    if (userId === 'anonymous') { 
      const introspectUserId = await getUserIdFromIntrospect()
      if (introspectUserId) {
        userId = introspectUserId
      } else {
      }
    }
    
    const attemptData = {
      userId: userId,
      status: 'IN_PROGRESS', // Người dùng đang làm bài, chưa nộp
      totalQuestions: totalQuestions.value,
      answered: 0,
      correct: 0,
      startedAt: new Date().toISOString(),
      finishedAt: null,
      grammarScore: 0,
      vocabScore: 0,
      readingScore: 0,
      listeningScore: 0
    }
    
    const response = await createPlacementAttempt(attemptData)
    
    // Store attempt ID from response for later use
    if (response && response.result && response.result.id) {
      localStorage.setItem('placement_attempt_id', response.result.id)
    }
    
  } catch (error) {
    // Continue with test even if initial attempt creation fails
  }
}

const finishTest = async (force = false) => {
  // Prevent duplicate submits
  if (isSubmitting.value || showResults.value) {
    return
  }

  // Validate that all questions are answered unless force
  if (!force && !isAllQuestionsAnswered.value) {
    return
  }
  
  // Set loading state
  isSubmitting.value = true
  
  try {
    // Get existing attempt ID or generate new one
    const attemptId = localStorage.getItem('placement_attempt_id') || `attempt_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`
    let userId = userStore.userId || 'anonymous'
    
    // If still anonymous, try to get from introspect API
    if (userId === 'anonymous') {
      const introspectUserId = await getUserIdFromIntrospect()
      if (introspectUserId) {
        userId = introspectUserId
      }
    }
    
    const selectedLang = localStorage.getItem('placement_language') || 'ENGLISH'
    
    // Calculate detailed score and create placement details
    let correctAnswers = 0
    let answeredQuestions = 0
    const placementDetails = []
    
    // Track scores by skill
    const skillStats = {
      GRAMMAR: { total: 0, correct: 0 },
      VOCAB: { total: 0, correct: 0 },
      READING: { total: 0, correct: 0 },
      LISTENING: { total: 0, correct: 0 }
    }
    
    questions.value.forEach((question, index) => {
      const userAnswerIds = userAnswers.value[index] || []
      const correctAnswerIds = question.answers.filter(answer => answer.correct).map(answer => answer.id)
      
      // Check if question is answered
      const isAnswered = userAnswerIds.length > 0
      if (isAnswered) {
        answeredQuestions++
      }
      
      // Check if answer is correct
      const isCorrect = userAnswerIds.length === correctAnswerIds.length && 
                       userAnswerIds.every(id => correctAnswerIds.includes(id))
      
      if (isCorrect) {
        correctAnswers++
      }
      
      // Track skill statistics
      const skill = question.skill || 'GRAMMAR'
      if (skillStats[skill]) {
        skillStats[skill].total++
        if (isCorrect) {
          skillStats[skill].correct++
        }
      }
      
      // Create placement detail for each question
      const placementDetail = {
        attemptId: attemptId,
        userId: userId,
        placementQuestionId: question.id,
        question: question.stem,
        // Ensure placementAnswerId is sent when user selected any option
        placementAnswerId: (Array.isArray(userAnswerIds) && userAnswerIds.length > 0)
          ? (isNaN(Number(userAnswerIds[0])) ? userAnswerIds[0] : Number(userAnswerIds[0]))
          : null,
        answered: userAnswerIds.join(','), // Join multiple answers with comma
        answerCorrect: correctAnswerIds.join(','), // Correct answers
        correctAnswer: isCorrect,
        skill: question.skill
      }
      
      placementDetails.push(placementDetail)
    })
    
    // Score based solely on number of correct answers over total questions
    // Score as percentage (correct / total * 100)
    const totalQ = totalQuestions.value
    const accuracy = totalQ > 0 ? (correctAnswers / totalQ) : 0
    const score = Math.round(accuracy * 100)
    
    // Determine level based on score using language-specific scale
    let level = 'BEGINNER'
    if (selectedLang === 'JAPANESE') {
      // JLPT scale mapping based on percentage of correct questions
      if (accuracy >= 0.90) level = 'N1'
      else if (accuracy >= 0.80) level = 'N2'
      else if (accuracy >= 0.65) level = 'N3'
      else if (accuracy >= 0.50) level = 'N4'
      else level = 'N5'
    } else {
      // CEFR/English scale based on percentage of correct questions
      if (accuracy >= 0.90) level = 'C2'
      else if (accuracy >= 0.85) level = 'C1'
      else if (accuracy >= 0.75) level = 'B2'
      else if (accuracy >= 0.65) level = 'B1'
      else if (accuracy >= 0.50) level = 'A2'
      else if (accuracy >= 0.30) level = 'A1'
      else if (accuracy >= 0.10) level = 'BEGINNER'
      else level = 'BEGINNER'
    }

    // Special rule: no answers (or score = 0) → set base level per language
    if (answeredQuestions === 0 || score === 0) {
      if (selectedLang === 'JAPANESE') {
        level = 'N5'
      } else {
        level = 'BEGINNER'
      }
    }
    
    testResult.value = { score, level, correct: correctAnswers, total: totalQ }
    
    // Calculate skill scores (percentage)
    const grammarScore = skillStats.GRAMMAR.total > 0 ? Math.round((skillStats.GRAMMAR.correct / skillStats.GRAMMAR.total) * 100) : 0
    const vocabScore = skillStats.VOCAB.total > 0 ? Math.round((skillStats.VOCAB.correct / skillStats.VOCAB.total) * 100) : 0
    const readingScore = skillStats.READING.total > 0 ? Math.round((skillStats.READING.correct / skillStats.READING.total) * 100) : 0
    const listeningScore = skillStats.LISTENING.total > 0 ? Math.round((skillStats.LISTENING.correct / skillStats.LISTENING.total) * 100) : 0
    
    // Update placement attempt status to GRADED
    // AttemptStatus: IN_PROGRESS, SUBMITTED, GRADED, CANCELLED
    const attemptUpdateData = {
      status: 'GRADED', // Đã chấm điểm xong
      score: score,
      estimatedLevel: level,
      totalQuestions: totalQuestions.value,
      answered: answeredQuestions,
      correct: correctAnswers,
      finishedAt: new Date().toISOString(),
      grammarScore: grammarScore,
      vocabScore: vocabScore,
      readingScore: readingScore,
      listeningScore: listeningScore
    }
    
    // Step 1: Create placement details for each question
    for (const detail of placementDetails) {
      try {
        await createPlacementDetail(detail)
      } catch (error) {
        // Continue with other details even if one fails
      }
    }
    
    // Step 2: Update placement attempt status to GRADED
    await updatePlacementAttempt(attemptId, attemptUpdateData)
    
    // Step 3: Update user profile to mark first placement as done
    try {
      const profileUpdateData = {
        email: userStore.user?.email || '',
        username: userStore.user?.username || '',
        gender: userStore.user?.gender || '',
        birthday: userStore.user?.birthday || '',
        country: userStore.user?.country || '',
        nativeLanguage: userStore.user?.nativeLanguage || '',
        targetLanguage: selectedLang,
        proficiencyLevel: level, // Update with new level from placement test
        learningGoal: userStore.user?.learningGoal || '',
        accountStatus: 'Active',
        learningStreak: userStore.user?.learningStreak || 0,
        firstPlacementDone: true,
        updatedAt: new Date().toISOString()
      }
      
      await updateMyProfile(profileUpdateData)
      
      // Update user store with new proficiency level
      userStore.updateUserProfile({
        proficiencyLevel: level,
        firstPlacementDone: true
      })
    } catch (error) {
      // Continue even if profile update fails
    }
    
    // Clear placement data from localStorage
    localStorage.removeItem('placement_language')
    localStorage.removeItem('placement_test_data')
    localStorage.removeItem('placement_attempt_id')
    
    
  } catch (error) {
    // Still show results even if API calls fail
  } finally {
    // Reset loading state
    isSubmitting.value = false
  }
  
  showResults.value = true
  
  // Stop timer
  if (timer.value) {
    clearInterval(timer.value)
  }
}

const startTimer = () => {
  // Clear old timer if any
  if (timer.value) {
    clearInterval(timer.value)
  }
  timer.value = setInterval(() => {
    if (timeRemaining.value > 0) {
      timeRemaining.value--
    }
    if (timeRemaining.value <= 0) {
      timeRemaining.value = 0
      clearInterval(timer.value)
      timer.value = null
      // Force submit when time is up
      finishTest(true)
    }
  }, 1000)
}

const formatTime = (seconds) => {
  const minutes = Math.floor(seconds / 60)
  const remainingSeconds = seconds % 60
  return `${minutes.toString().padStart(2, '0')}:${remainingSeconds.toString().padStart(2, '0')}`
}

const getSkillLabel = (skill) => {
  const labels = {
    'GRAMMAR': 'Ngữ pháp',
    'VOCAB': 'Từ vựng',
    'READING': 'Đọc hiểu',
    'LISTENING': 'Nghe hiểu'
  }
  return labels[skill] || skill
}

const getDifficultyLabel = (difficulty) => {
  const labels = {
    'EASY': 'Dễ',
    'MEDIUM': 'Trung bình',
    'HARD': 'Khó'
  }
  return labels[difficulty] || difficulty
}

const getAnswerClass = (answerId, index) => {
  const isSelected = selectedAnswers.value.includes(answerId)
  if (isSelected) {
    return 'border-blue-500 bg-blue-50'
  }
  return 'border-gray-200 hover:border-blue-300'
}

const getAnswerIndicatorClass = (answerId, index) => {
  const isSelected = selectedAnswers.value.includes(answerId)
  if (isSelected) {
    return 'border-blue-500 bg-blue-500 text-white'
  }
  return 'border-gray-300 text-gray-600'
}

const getAnswerClassForQuestion = (answerId, questionIndex, answerIndex) => {
  const isSelected = getUserAnswersForQuestion(questionIndex).includes(answerId)
  if (isSelected) {
    return 'border-blue-500 bg-blue-50'
  }
  return 'border-gray-200 hover:border-blue-300'
}

const getAnswerIndicatorClassForQuestion = (answerId, questionIndex, answerIndex) => {
  const isSelected = getUserAnswersForQuestion(questionIndex).includes(answerId)
  if (isSelected) {
    return 'border-blue-500 bg-blue-500 text-white'
  }
  return 'border-gray-300 text-gray-600'
}


const openImageModal = (imageUrl) => {
  selectedImageUrl.value = imageUrl
  showImageModal.value = true
}

const closeImageModal = () => {
  showImageModal.value = false
  selectedImageUrl.value = ''
}

const continueToHome = () => {
  router.push('/home')
}

const goBack = async () => {
  // Update attempt status to CANCELLED if user exits
  const attemptId = localStorage.getItem('placement_attempt_id')
  if (attemptId) {
    try {
      let userId = userStore.userId || 'anonymous'
      
      // If still anonymous, try to get from introspect API
      if (userId === 'anonymous') {
        const introspectUserId = await getUserIdFromIntrospect()
        if (introspectUserId) {
          userId = introspectUserId
        }
      }
      
      const answeredCount = getAnsweredQuestionsCount()
      
      const attemptData = {
        userId: userId,
        status: 'CANCELLED', // Hủy giữa chừng, không tính
        totalQuestions: totalQuestions.value,
        answered: answeredCount,
        correct: 0, // Không tính điểm khi hủy
        startedAt: new Date().toISOString(),
        finishedAt: new Date().toISOString(),
        grammarScore: 0,
        vocabScore: 0,
        readingScore: 0,
        listeningScore: 0
      }
      
      await createPlacementAttempt(attemptData)
      
      // Clear attempt ID
      localStorage.removeItem('placement_attempt_id')
    } catch (error) {
    }
  }
  
  router.push('/placement/language-selection')
}

// Lifecycle
onMounted(async () => {
  // Initialize user store first
  if (!userStore.user && !userStore.isLoading) {
    console.log('🔄 Initializing user store on mount...')
    await userStore.fetchUserProfile(true) // Skip redirect
  }
  
  loadQuestions()
})

onUnmounted(() => {
  if (timer.value) {
    clearInterval(timer.value)
  }
})
</script>

<style scoped>
/* Custom styles if needed */
</style>
