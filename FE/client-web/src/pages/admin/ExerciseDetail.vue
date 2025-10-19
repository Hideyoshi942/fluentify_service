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
        <div class="mb-6">
          <nav class="flex" aria-label="Breadcrumb">
            <ol class="inline-flex items-center space-x-1 md:space-x-3">
              <li class="inline-flex items-center">
                <router-link to="/admin" class="inline-flex items-center text-sm font-medium text-gray-700 hover:text-teal-600">
                  <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                    <path d="M10.707 2.293a1 1 0 00-1.414 0l-7 7a1 1 0 001.414 1.414L4 10.414V17a1 1 0 001 1h2a1 1 0 001-1v-2a1 1 0 011-1h2a1 1 0 011 1v2a1 1 0 001 1h2a1 1 0 001-1v-6.586l.293.293a1 1 0 001.414-1.414l-7-7z"></path>
                  </svg>
                  Admin
                </router-link>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link to="/admin/courses" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">Quản lý khóa học</router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link :to="`/admin/courses/${courseId}/edit`" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">{{ course?.title || 'Khóa học' }}</router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link :to="`/admin/courses/${courseId}/sections/${sectionId}`" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">{{ section?.title || 'Chương học' }}</router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <router-link :to="`/admin/courses/${courseId}/sections/${sectionId}/lessons/${lessonId}`" class="ml-1 text-sm font-medium text-gray-700 hover:text-teal-600 md:ml-2">{{ lesson?.title || 'Bài học' }}</router-link>
                </div>
              </li>
              <li aria-current="page">
                <div class="flex items-center">
                  <svg class="w-6 h-6 text-gray-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd"></path>
                  </svg>
                  <span class="ml-1 text-sm font-medium text-gray-500 md:ml-2">{{ exercise?.title || 'Bài tập' }}</span>
                </div>
              </li>
            </ol>
          </nav>
        </div>

        <!-- Loading State -->
        <div v-if="isLoading" class="flex justify-center items-center py-12">
          <svg class="animate-spin h-8 w-8 text-teal-600" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
          </svg>
          <span class="ml-2 text-gray-600">Đang tải thông tin bài tập...</span>
        </div>

        <!-- Error State -->
        <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-6 text-center">
          <svg class="mx-auto h-12 w-12 text-red-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.34 16.5c-.77.833.192 2.5 1.732 2.5z" />
          </svg>
          <h3 class="mt-2 text-sm font-medium text-red-800">Lỗi khi tải dữ liệu</h3>
          <p class="mt-1 text-sm text-red-700">{{ error }}</p>
          <button @click="fetchExercise" class="mt-4 bg-red-600 hover:bg-red-700 text-white px-4 py-2 rounded-lg text-sm font-medium">
            Thử lại
          </button>
        </div>

        <!-- Content -->
        <div v-else-if="exercise" class="space-y-8">
          <!-- Exercise Overview -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
            <!-- Exercise Header -->
            <div class="p-6 border-b border-gray-200">
              <div class="flex items-start justify-between">
                <div class="flex items-start space-x-4">
                  <div class="flex-shrink-0">
                    <div class="w-16 h-16 bg-green-100 rounded-lg flex items-center justify-center">
                      <span class="text-green-600 font-bold text-xl">{{ exercise.orderIndex }}</span>
                    </div>
                  </div>
                  <div class="flex-1 min-w-0">
                    <h1 class="text-2xl font-bold text-gray-900 mb-2">{{ exercise.title }}</h1>
                    <div class="text-gray-600 mb-3">
                      <p v-if="exercise.description">{{ exercise.description }}</p>
                      <p v-else class="text-gray-400 italic">Không có mô tả</p>
                    </div>
                    <div class="flex items-center space-x-6 text-sm text-gray-500">
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                        </svg>
                        <span>{{ questions.length }} câu hỏi</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v10a2 2 0 002 2h8a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />
                        </svg>
                        <span>{{ exercise.maxScore }} điểm</span>
                      </div>
                      <div class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
                        </svg>
                        <span>{{ getDifficultyLabel(exercise.difficulty) }}</span>
                      </div>
                      <div v-if="exercise.timeLimitSec" class="flex items-center">
                        <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                        </svg>
                        <span>{{ exercise.timeLimitSec }} giây</span>
                      </div>
                    </div>
                  </div>
                </div>

                <!-- Action Buttons -->
                <div class="flex items-center space-x-3">
                  <button 
                    @click="openEditModal"
                    class="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                    Chỉnh sửa
                  </button>
                  
                  <button 
                    @click="confirmDeleteExercise"
                    class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-white bg-red-600 hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                    </svg>
                    Xóa
                  </button>
                </div>
              </div>
            </div>

            <!-- Exercise Stats -->
            <div class="px-6 py-4 bg-gray-50">
              <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ questions.length }}</div>
                  <div class="text-sm text-gray-500">Câu hỏi</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ exercise.maxScore }}</div>
                  <div class="text-sm text-gray-500">Điểm tối đa</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ getDifficultyLabel(exercise.difficulty) }}</div>
                  <div class="text-sm text-gray-500">Độ khó</div>
                </div>
                <div class="text-center">
                  <div class="text-2xl font-bold text-gray-900">{{ exercise.timeLimitSec || '∞' }}</div>
                  <div class="text-sm text-gray-500">Thời gian (giây)</div>
                </div>
              </div>
            </div>
          </div>

          <!-- Questions List -->
          <div class="bg-white rounded-lg shadow-sm border border-gray-200">
            <div class="px-6 py-4 border-b border-gray-200">
              <div class="flex items-center justify-between">
                <h2 class="text-lg font-medium text-gray-900">Danh sách câu hỏi</h2>
                <div class="flex items-center space-x-2">
                  <button 
                    @click="openCreateQuestionModal"
                    class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    Thêm câu hỏi
                  </button>
                  
                  <button 
                    @click="openBulkCreateQuestionsModal"
                    class="inline-flex items-center px-3 py-2 border border-gray-300 text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                    Thêm theo lô
                  </button>
                </div>
              </div>
            </div>

            <!-- Loading State for Questions -->
            <div v-if="isLoadingQuestions" class="flex justify-center items-center py-12">
              <svg class="animate-spin h-6 w-6 text-teal-600" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              <span class="ml-2 text-gray-600">Đang tải danh sách câu hỏi...</span>
            </div>

            <!-- Error State for Questions -->
            <div v-else-if="questionsError" class="px-6 py-4 text-center">
              <div class="text-red-600 mb-2">{{ questionsError }}</div>
              <button @click="fetchQuestions" class="text-sm text-teal-600 hover:text-teal-800">
                Thử lại
              </button>
            </div>

            <!-- Questions List -->
            <div v-else-if="questions.length > 0" class="divide-y divide-gray-200">
              <div 
                v-for="(question, index) in questions" 
                :key="question.id"
                class="p-6 hover:bg-gray-50 transition-colors"
              >
                <div class="flex items-start justify-between">
                  <div class="flex items-start space-x-4">
                    <div class="flex-shrink-0">
                      <div class="w-10 h-10 bg-blue-100 rounded-lg flex items-center justify-center">
                        <span class="text-blue-600 font-semibold text-sm">{{ index + 1 }}</span>
                      </div>
                    </div>
                    <div class="flex-1 min-w-0">
                      <h3 class="text-lg font-medium text-gray-900 mb-2">{{ question.questionText }}</h3>
                      <div class="text-sm text-gray-500">
                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-gray-100 text-gray-800">
                          {{ getQuestionTypeLabel(question.type) }}
                        </span>
                        <span class="ml-2">{{ question.scoreWeight }} điểm</span>
                        <span class="ml-2">Thứ tự: {{ question.orderIndex }}</span>
                      </div>
                      <!-- Show media if available -->
                      <div v-if="question.metadataJson" class="mt-2">
                        <div class="flex items-center space-x-2 text-xs text-gray-600">
                          <svg v-if="getMediaType(question.metadataJson) === 'IMAGE'" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                          </svg>
                          <svg v-else-if="getMediaType(question.metadataJson) === 'VIDEO'" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                          </svg>
                          <svg v-else-if="getMediaType(question.metadataJson) === 'AUDIO'" class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                          </svg>
                          <span>{{ getMediaType(question.metadataJson) === 'IMAGE' ? 'Có hình ảnh' : getMediaType(question.metadataJson) === 'VIDEO' ? 'Có video' : 'Có audio' }}</span>
                        </div>
                      </div>

                      <!-- Show answer options if available -->
                      <div v-if="question.answers && question.answers.length > 0" class="mt-3">
                        <div class="flex items-center justify-between mb-2">
                          <div class="text-sm font-medium text-gray-700">Các đáp án:</div>
                          <button 
                            @click="openAddAnswerModal(question)"
                            class="inline-flex items-center px-2 py-1 border border-transparent text-xs font-medium rounded text-teal-700 bg-teal-100 hover:bg-teal-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                          >
                            <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                            </svg>
                            Thêm đáp án
                          </button>
                        </div>
                        <div class="space-y-1">
                          <div 
                            v-for="(answer, answerIndex) in question.answers" 
                            :key="answer.id || answerIndex"
                            class="flex items-center space-x-2 p-2 rounded-lg group hover:bg-opacity-80 transition-colors"
                            :class="answer.correct ? 'bg-green-50 border border-green-200' : 'bg-gray-50 border border-gray-200'"
                          >
                            <div class="flex-shrink-0">
                              <span class="inline-flex items-center justify-center w-6 h-6 text-xs font-medium rounded-full"
                                    :class="answer.correct ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'">
                                {{ String.fromCharCode(65 + answerIndex) }}
                              </span>
                            </div>
                            <div class="flex-1 text-sm text-gray-900">
                              {{ answer.content }}
                            </div>
                            <div class="flex items-center space-x-1">
                              <div v-if="answer.correct" class="flex-shrink-0">
                                <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-green-100 text-green-800">
                                  <svg class="w-3 h-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
                                    <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                                  </svg>
                                  Đúng
                                </span>
                              </div>
                              <div class="flex items-center space-x-1 opacity-0 group-hover:opacity-100 transition-opacity">
                                <button 
                                  @click="openEditAnswerModal(question, answer)"
                                  class="inline-flex items-center p-1 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                                  title="Chỉnh sửa đáp án"
                                >
                                  <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                                  </svg>
                                </button>
                                <button 
                                  @click="confirmDeleteAnswer(question, answer)"
                                  class="inline-flex items-center p-1 border border-red-300 shadow-sm text-xs font-medium rounded text-red-700 bg-white hover:bg-red-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                                  title="Xóa đáp án"
                                >
                                  <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                                  </svg>
                                </button>
                              </div>
                            </div>
                          </div>
                        </div>
                      </div>
                      
                      <!-- Fallback for old format -->
                      <div v-else-if="question.answerA || question.answerB || question.answerC || question.answerD" class="mt-3">
                        <div class="text-sm font-medium text-gray-700 mb-2">Các đáp án (format cũ):</div>
                        <div class="space-y-1 text-sm text-gray-600">
                        <div v-if="question.answerA" class="mb-1">A. {{ question.answerA }}</div>
                        <div v-if="question.answerB" class="mb-1">B. {{ question.answerB }}</div>
                        <div v-if="question.answerC" class="mb-1">C. {{ question.answerC }}</div>
                        <div v-if="question.answerD" class="mb-1">D. {{ question.answerD }}</div>
                          <div v-if="question.correctOption" class="mt-2 font-medium text-green-600">
                          Đáp án đúng: {{ question.correctOption }}
                        </div>
                        </div>
                      </div>
                      
                      <!-- No answers state -->
                      <div v-else class="mt-3">
                        <div class="flex items-center justify-between">
                          <div class="text-sm text-gray-500 italic">Chưa có đáp án</div>
                          <button 
                            @click="openAddAnswerModal(question)"
                            class="inline-flex items-center px-2 py-1 border border-transparent text-xs font-medium rounded text-teal-700 bg-teal-100 hover:bg-teal-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                          >
                            <svg class="w-3 h-3 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                            </svg>
                            Thêm đáp án
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                  
                  <div class="flex items-center space-x-2">
                    <button 
                      @click="openEditQuestionModal(question)"
                      class="inline-flex items-center px-2 py-1 border border-gray-300 shadow-sm text-xs font-medium rounded text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                      title="Chỉnh sửa câu hỏi"
                    >
                      <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                      </svg>
                    </button>
                    <button 
                      @click="confirmDeleteQuestion(question)"
                      class="inline-flex items-center px-2 py-1 border border-red-300 shadow-sm text-xs font-medium rounded text-red-700 bg-white hover:bg-red-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500"
                      title="Xóa câu hỏi"
                    >
                      <svg class="w-3 h-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                      </svg>
                    </button>
                  </div>
                </div>
              </div>
            </div>

            <!-- Empty State -->
            <div v-else class="px-6 py-12 text-center">
              <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8.228 9c.549-1.165 2.03-2 3.772-2 2.21 0 4 1.343 4 3 0 1.4-1.278 2.575-3.006 2.907-.542.104-.994.54-.994 1.093m0 3h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
              <h3 class="mt-2 text-sm font-medium text-gray-900">Chưa có câu hỏi</h3>
              <p class="mt-1 text-sm text-gray-500">Bắt đầu bằng cách thêm câu hỏi đầu tiên.</p>
              <div class="mt-6">
                <div class="flex items-center space-x-3">
                  <button 
                    @click="openCreateQuestionModal"
                    class="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-teal-600 hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    Thêm câu hỏi
                  </button>
                  
                  <button 
                    @click="openBulkCreateQuestionsModal"
                    class="inline-flex items-center px-4 py-2 border border-gray-300 shadow-sm text-sm font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                    Thêm theo lô
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </main>
    </div>

    <!-- Notification Toast -->
    <NotificationToast 
      :show="showNotification"
      :type="notificationData.type"
      :title="notificationData.title"
      :message="notificationData.message"
      @close="closeNotification"
    />

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa bài tập</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa bài tập 
            <span class="font-semibold text-gray-900">"{{ exercise?.title }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này sẽ xóa tất cả câu hỏi trong bài tập. Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="cancelDelete" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteExercise" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeleting ? 'Đang xóa...' : 'Xóa bài tập' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Edit Exercise Modal -->
    <div v-if="showEditExerciseModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-2xl w-full mx-4 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa bài tập</h3>
          <button @click="closeEditExerciseModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="saveExerciseChanges" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề bài tập *</label>
            <input 
              v-model="editExerciseForm.title" 
              type="text" 
              required 
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập tiêu đề bài tập"
            />
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
            <textarea 
              v-model="editExerciseForm.description" 
              rows="3"
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập mô tả bài tập (tùy chọn)"
            ></textarea>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Độ khó *</label>
              <div class="relative">
                <select 
                v-model="editExerciseForm.difficulty" 
                required 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10"
              >
                <option value="EASY">Dễ</option>
                <option value="MEDIUM">Trung bình</option>
                <option value="HARD">Khó</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
              </div>
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
              <input 
                v-model.number="editExerciseForm.orderIndex" 
                type="number" 
                min="1"
                required 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập thứ tự (≥ 1)"
              />
              <p class="text-xs text-gray-500 mt-1">Thứ tự phải là số nguyên lớn hơn hoặc bằng 1</p>
            </div>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Điểm tối đa *</label>
              <input 
                v-model.number="editExerciseForm.maxScore" 
                type="number" 
                min="1" 
                step="0.1"
                required
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="10"
              />
              <p class="text-xs text-gray-500 mt-1">Điểm tối đa phải lớn hơn hoặc bằng 1</p>
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thời gian giới hạn (giây)</label>
              <input 
                v-model.number="editExerciseForm.timeLimitSec" 
                type="number" 
                min="1" 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Không giới hạn"
              />
              <p class="text-xs text-gray-500 mt-1">Để trống nếu không giới hạn thời gian. Tối thiểu 1 giây nếu có nhập.</p>
            </div>
          </div>
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeEditExerciseModal" 
              :disabled="isUpdatingExercise"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              type="submit" 
              :disabled="isUpdatingExercise"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isUpdatingExercise" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isUpdatingExercise ? 'Đang cập nhật...' : 'Cập nhật bài tập' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Create Question Modal -->
    <div v-if="showCreateQuestionModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-2xl w-full mx-4 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Thêm câu hỏi mới</h3>
          <button @click="closeCreateQuestionModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="saveNewQuestion" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Loại câu hỏi *</label>
            <div class="relative">
              <select 
                v-model="newQuestion.type" 
                required 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10"
              >
                <option value="SINGLE_CHOICE">Một đáp án đúng</option>
                <option value="MULTI_CHOICE">Nhiều đáp án đúng</option>
                <option value="TRUE_FALSE">Đúng/Sai</option>
                <option value="FILL_IN_BLANK">Điền vào chỗ trống</option>
                <option value="SENTENCE_REORDER">Sắp xếp trật tự</option>
                <option value="OPEN_ENDED">Tự luận</option>
                <option value="LISTENING">Nghe hiểu</option>
                <option value="SPEAKING">Nói/Phát âm</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung câu hỏi *</label>
            <textarea 
              v-model="newQuestion.questionText" 
              rows="4"
              required 
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập nội dung câu hỏi"
            ></textarea>
          </div>

          <!-- Media Upload Section -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tệp đa phương tiện (Tùy chọn)</label>
            
            <!-- Media Display Area -->
            <div class="space-y-4">
              <!-- Current Media Display -->
              <div v-if="newQuestion.currentMediaUrl" class="p-4 bg-gray-50 rounded-lg border border-gray-200">
                <div class="mb-3">
                  <span class="text-sm font-medium text-gray-700">Media hiện tại:</span>
                </div>
                
                <!-- Clickable Media Preview -->
                <div 
                  @click="triggerNewQuestionMediaUpload"
                  class="cursor-pointer group hover:bg-gray-100 transition-colors rounded-lg p-2"
                >
                  <!-- Current Image -->
                  <div v-if="newQuestion.mediaType === 'IMAGE'" class="flex items-center space-x-4">
                    <div class="relative">
                      <img 
                        :src="newQuestion.currentMediaUrl" 
                        alt="Current media"
                        class="w-20 h-20 object-cover rounded-lg border border-gray-200 group-hover:border-teal-300 transition-colors"
                      />
                      <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 transition-all rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Hình ảnh hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi hình ảnh</p>
                    </div>
                  </div>

                  <!-- Current Video -->
                  <div v-else-if="newQuestion.mediaType === 'VIDEO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Video hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi video</p>
                    </div>
                  </div>

                  <!-- Current Audio -->
                  <div v-else-if="newQuestion.mediaType === 'AUDIO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Audio hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi audio</p>
                    </div>
                  </div>
                </div>
              </div>

              <!-- New Media Preview (when new file is selected) -->
              <div v-if="newQuestion.media" class="p-4 bg-teal-50 rounded-lg border border-teal-200">
                <div class="flex items-center justify-between mb-3">
                  <span class="text-sm font-medium text-teal-700">Media mới được chọn:</span>
                  <button
                    type="button"
                    @click="removeNewQuestionMedia"
                    class="text-red-600 hover:text-red-800 text-sm font-medium"
                  >
                    Hủy chọn
                  </button>
                </div>
                
                <div class="flex items-center space-x-4">
                  <div class="relative">
                    <!-- New Image Preview -->
                    <img 
                      v-if="newQuestion.mediaType === 'IMAGE'" 
                      :src="newQuestion.mediaPreview" 
                      alt="New preview"
                      class="w-20 h-20 object-cover rounded-lg border border-teal-300"
                    />
                    <!-- New Video/Audio Preview -->
                    <div v-else class="w-20 h-20 bg-teal-100 rounded-lg flex items-center justify-center">
                      <svg v-if="newQuestion.mediaType === 'VIDEO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      </svg>
                      <svg v-else-if="newQuestion.mediaType === 'AUDIO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                      </svg>
                    </div>
                  </div>
                  <div class="flex-1">
                    <p class="text-sm font-medium text-teal-900">{{ newQuestion.media.name }}</p>
                    <p class="text-xs text-teal-600 mt-1">
                      {{ newQuestion.mediaType === 'IMAGE' ? 'Hình ảnh mới' : newQuestion.mediaType === 'VIDEO' ? 'Video mới' : 'Audio mới' }}
                    </p>
                  </div>
                </div>
              </div>

              <!-- No Media State -->
              <div v-if="!newQuestion.currentMediaUrl && !newQuestion.media" class="p-4 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300 text-center">
                <div class="flex flex-col items-center">
                  <svg class="w-12 h-12 text-gray-400 mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12" />
                  </svg>
                  <p class="text-sm text-gray-600 mb-2">Chưa có media nào</p>
                  <button
                    type="button"
                    @click="triggerNewQuestionMediaUpload"
                    class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-teal-700 bg-teal-100 hover:bg-teal-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    Chọn media
                  </button>
                </div>
              </div>
            </div>

            <!-- Hidden file input -->
            <input 
              ref="newQuestionMediaInputRef"
              type="file" 
              accept="image/*,video/*,audio/*"
              @change="handleNewQuestionMediaUpload"
              class="hidden"
            />

            <!-- File format info -->
            <div class="mt-3 p-3 bg-blue-50 rounded-lg">
              <p class="text-xs text-blue-700">
                <strong>Định dạng hỗ trợ:</strong><br>
                • Hình ảnh: JPG, PNG, GIF (tối đa 10MB)<br>
                • Video: MP4, AVI, MOV (tối đa 100MB)<br>
                • Audio: MP3, WAV, OGG (tối đa 50MB)
              </p>
            </div>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
              <input 
                v-model.number="newQuestion.orderIndex" 
                type="number" 
                min="1"
                required 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Thứ tự tự động"
              />
              <p class="text-xs text-gray-500 mt-1">Thứ tự được tự động gợi ý, có thể thay đổi</p>
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Điểm số</label>
              <input 
                v-model.number="newQuestion.scoreWeight" 
                type="number" 
                min="1" 
                step="0.1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="1"
              />
              <p class="text-xs text-gray-500 mt-1">Mặc định 1 điểm, có thể thay đổi</p>
            </div>
          </div>
          
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeCreateQuestionModal" 
              :disabled="isCreatingQuestion"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              type="submit" 
              :disabled="isCreatingQuestion"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isCreatingQuestion" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isCreatingQuestion ? 'Đang tạo...' : 'Tạo câu hỏi' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Bulk Create Questions Modal -->
    <div v-if="showBulkCreateQuestionsModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-4xl w-full mx-4 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Thêm câu hỏi theo lô</h3>
          <button @click="closeBulkCreateQuestionsModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <div class="space-y-4">
          <div class="bg-blue-50 border border-blue-200 rounded-lg p-4">
            <div class="flex">
              <div class="flex-shrink-0">
                <svg class="h-5 w-5 text-blue-400" fill="currentColor" viewBox="0 0 20 20">
                  <path fill-rule="evenodd" d="M18 10a8 8 0 11-16 0 8 8 0 0116 0zm-7-4a1 1 0 11-2 0 1 1 0 012 0zM9 9a1 1 0 000 2v3a1 1 0 001 1h1a1 1 0 100-2v-3a1 1 0 00-1-1H9z" clip-rule="evenodd" />
                </svg>
              </div>
              <div class="ml-3">
                <h3 class="text-sm font-medium text-blue-800">Hướng dẫn</h3>
                <div class="mt-2 text-sm text-blue-700">
                  <ul class="list-disc list-inside space-y-1">
                    <li>Chọn file Excel (.xlsx hoặc .xls) chứa danh sách câu hỏi</li>
                    <li>Cột A: Nội dung câu hỏi (questionText)</li>
                    <li>Cột B: Đáp án A (answerA)</li>
                    <li>Cột C: Đáp án B (answerB)</li>
                    <li>Cột D: Đáp án C (answerC)</li>
                    <li>Cột E: Đáp án D (answerD)</li>
                    <li>Cột F: Đáp án đúng (correctOption: A, B, C, hoặc D)</li>
                    <li>Cột G: Điểm số (scoreWeight, tùy chọn, mặc định 1 điểm)</li>
                    <li>Cột H: Giải thích (explanation, tùy chọn)</li>
                    <li>Loại câu hỏi mặc định: Trắc nghiệm</li>
                    <li>Thứ tự sẽ được tự động tăng dần</li>
                  </ul>
                </div>
              </div>
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Chọn file Excel *</label>
            <div class="mt-1 flex justify-center px-6 pt-5 pb-6 border-2 border-gray-300 border-dashed rounded-md hover:border-gray-400 transition-colors">
              <div class="space-y-1 text-center">
                <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                  <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
                <div class="flex text-sm text-gray-600">
                  <label for="file-upload" class="relative cursor-pointer bg-white rounded-md font-medium text-teal-600 hover:text-teal-500 focus-within:outline-none focus-within:ring-2 focus-within:ring-offset-2 focus-within:ring-teal-500">
                    <span>Chọn file Excel</span>
                    <input 
                      id="file-upload" 
                      name="file-upload" 
                      type="file" 
                      accept=".xlsx,.xls"
                      @change="handleFileUpload"
                      class="sr-only"
                    />
                  </label>
                  <p class="pl-1">hoặc kéo thả vào đây</p>
                </div>
                <p class="text-xs text-gray-500">XLSX, XLS tối đa 10MB</p>
              </div>
            </div>
            <div v-if="bulkQuestionsFile" class="mt-2">
              <p class="text-sm text-gray-600">File đã chọn: <span class="font-medium">{{ bulkQuestionsFile.name }}</span></p>
            </div>
          </div>
          
          <!-- File Selected Info -->
          <div v-if="bulkQuestionsFile" class="mt-4">
            <div class="bg-green-50 border border-green-200 rounded-lg p-4">
              <div class="flex">
                <div class="flex-shrink-0">
                  <svg class="h-5 w-5 text-green-400" fill="currentColor" viewBox="0 0 20 20">
                    <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
                  </svg>
                </div>
                <div class="ml-3">
                  <h3 class="text-sm font-medium text-green-800">File đã sẵn sàng</h3>
                  <div class="mt-2 text-sm text-green-700">
                    <p>File <span class="font-medium">{{ bulkQuestionsFile.name }}</span> đã được chọn và sẵn sàng để import.</p>
                    <p class="mt-1">Nhấn "Tạo câu hỏi hàng loạt" để bắt đầu import.</p>
                  </div>
                </div>
              </div>
            </div>
          </div>
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeBulkCreateQuestionsModal" 
              :disabled="isBulkCreatingQuestions"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              @click="saveBulkQuestions" 
              :disabled="isBulkCreatingQuestions"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isBulkCreatingQuestions" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isBulkCreatingQuestions ? 'Đang import...' : 'Import câu hỏi' }}
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Edit Question Modal -->
    <div v-if="showEditQuestionModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-2xl w-full mx-4 max-h-[90vh] overflow-y-auto">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa câu hỏi</h3>
          <button @click="closeEditQuestionModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="saveQuestionChanges" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Loại câu hỏi *</label>
            <div class="relative">
              <select 
                v-model="editQuestionForm.type" 
                required 
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 appearance-none pr-10"
              >
                <option value="SINGLE_CHOICE">Một đáp án đúng</option>
                <option value="MULTI_CHOICE">Nhiều đáp án đúng</option>
                <option value="TRUE_FALSE">Đúng/Sai</option>
                <option value="FILL_IN_BLANK">Điền vào chỗ trống</option>
                <option value="SENTENCE_REORDER">Sắp xếp trật tự</option>
                <option value="OPEN_ENDED">Tự luận</option>
                <option value="LISTENING">Nghe hiểu</option>
                <option value="SPEAKING">Nói/Phát âm</option>
              </select>
              <div class="absolute inset-y-0 right-0 flex items-center px-2 pointer-events-none">
                <svg class="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"></path>
                </svg>
              </div>
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung câu hỏi *</label>
            <textarea 
              v-model="editQuestionForm.questionText" 
              rows="4"
              required 
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập nội dung câu hỏi"
            ></textarea>
          </div>

          <!-- Media Upload Section -->
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-2">Tệp đa phương tiện (Tùy chọn)</label>
            
            <!-- Media Display Area -->
            <div class="space-y-4">
              <!-- Current Media Display -->
              <div v-if="editQuestionForm.currentMediaUrl" class="p-4 bg-gray-50 rounded-lg border border-gray-200">
                <div class="mb-3">
                  <span class="text-sm font-medium text-gray-700">Media hiện tại:</span>
                </div>
                
                <!-- Clickable Media Preview -->
                <div 
                  @click="triggerEditQuestionMediaUpload"
                  class="cursor-pointer group hover:bg-gray-100 transition-colors rounded-lg p-2"
                >
                  <!-- Current Image -->
                  <div v-if="getMediaType(editQuestionForm.currentMediaUrl) === 'IMAGE'" class="flex items-center space-x-4">
                    <div class="relative">
                      <img 
                        :src="editQuestionForm.currentMediaUrl" 
                        alt="Current media"
                        class="w-20 h-20 object-cover rounded-lg border border-gray-200 group-hover:border-teal-300 transition-colors"
                      />
                      <div class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-20 transition-all rounded-lg flex items-center justify-center">
                        <svg class="w-6 h-6 text-white opacity-0 group-hover:opacity-100 transition-opacity" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Hình ảnh hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi hình ảnh</p>
                    </div>
                  </div>

                  <!-- Current Video -->
                  <div v-else-if="getMediaType(editQuestionForm.currentMediaUrl) === 'VIDEO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Video hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi video</p>
                    </div>
                  </div>

                  <!-- Current Audio -->
                  <div v-else-if="getMediaType(editQuestionForm.currentMediaUrl) === 'AUDIO'" class="flex items-center space-x-4">
                    <div class="relative">
                      <div class="w-20 h-20 bg-gray-200 rounded-lg flex items-center justify-center group-hover:bg-gray-300 transition-colors">
                        <svg class="w-8 h-8 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                        </svg>
                      </div>
                    </div>
                    <div class="flex-1">
                      <p class="text-sm font-medium text-gray-900">Audio hiện tại</p>
                      <p class="text-xs text-gray-500 mt-1">Nhấp để thay đổi audio</p>
                    </div>
                  </div>
                </div>
              </div>

              <!-- New Media Preview (when new file is selected) -->
              <div v-if="editQuestionForm.media" class="p-4 bg-teal-50 rounded-lg border border-teal-200">
                <div class="flex items-center justify-between mb-3">
                  <span class="text-sm font-medium text-teal-700">Media mới được chọn:</span>
                  <button
                    type="button"
                    @click="removeEditQuestionMedia"
                    class="text-red-600 hover:text-red-800 text-sm font-medium"
                  >
                    Hủy chọn
                  </button>
                </div>
                
                <div class="flex items-center space-x-4">
                  <div class="relative">
                    <!-- New Image Preview -->
                    <img 
                      v-if="editQuestionForm.mediaType === 'IMAGE'" 
                      :src="editQuestionForm.mediaPreview" 
                      alt="New preview"
                      class="w-20 h-20 object-cover rounded-lg border border-teal-300"
                    />
                    <!-- New Video/Audio Preview -->
                    <div v-else class="w-20 h-20 bg-teal-100 rounded-lg flex items-center justify-center">
                      <svg v-if="editQuestionForm.mediaType === 'VIDEO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      </svg>
                      <svg v-else-if="editQuestionForm.mediaType === 'AUDIO'" class="w-8 h-8 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z" />
                      </svg>
                    </div>
                  </div>
                  <div class="flex-1">
                    <p class="text-sm font-medium text-teal-900">{{ editQuestionForm.media.name }}</p>
                    <p class="text-xs text-teal-600 mt-1">
                      {{ editQuestionForm.mediaType === 'IMAGE' ? 'Hình ảnh mới' : editQuestionForm.mediaType === 'VIDEO' ? 'Video mới' : 'Audio mới' }}
                    </p>
                  </div>
                </div>
              </div>

              <!-- No Media State -->
              <div v-if="!editQuestionForm.currentMediaUrl && !editQuestionForm.media" class="p-4 bg-gray-50 rounded-lg border-2 border-dashed border-gray-300 text-center">
                <div class="flex flex-col items-center">
                  <svg class="w-12 h-12 text-gray-400 mb-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 16a4 4 0 01-.88-7.903A5 5 0 1115.9 6L16 6a5 5 0 011 9.9M15 13l-3-3m0 0l-3 3m3-3v12" />
                  </svg>
                  <p class="text-sm text-gray-600 mb-2">Chưa có media nào</p>
                  <button
                    type="button"
                    @click="triggerEditQuestionMediaUpload"
                    class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-teal-700 bg-teal-100 hover:bg-teal-200 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500"
                  >
                    <svg class="w-4 h-4 mr-1" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6" />
                    </svg>
                    Chọn media
                  </button>
                </div>
              </div>
            </div>

            <!-- Hidden file input -->
            <input 
              ref="editQuestionMediaInputRef"
              type="file" 
              accept="image/*,video/*,audio/*"
              @change="handleEditQuestionMediaUpload"
              class="hidden"
            />

            <!-- File format info -->
            <div class="mt-3 p-3 bg-blue-50 rounded-lg">
              <p class="text-xs text-blue-700">
                <strong>Định dạng hỗ trợ:</strong><br>
                • Hình ảnh: JPG, PNG, GIF (tối đa 10MB)<br>
                • Video: MP4, AVI, MOV (tối đa 100MB)<br>
                • Audio: MP3, WAV, OGG (tối đa 50MB)
              </p>
            </div>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự *</label>
              <input 
                v-model="editQuestionForm.orderIndex" 
                type="number" 
                min="1"
                required 
                @keydown="preventNegativeAndZero"
                @input="handleEditOrderIndexInput"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="Nhập thứ tự (≥ 1)"
              />
              <p class="text-xs text-gray-500 mt-1">Thứ tự phải là số nguyên lớn hơn hoặc bằng 1</p>
            </div>
            
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Điểm số</label>
              <input 
                v-model.number="editQuestionForm.scoreWeight" 
                type="number" 
                min="1" 
                step="0.1"
                @keydown="preventNegativeAndZero"
                @input="handleEditScoreWeightInput"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="1"
              />
              <p class="text-xs text-gray-500 mt-1">Điểm số phải lớn hơn hoặc bằng 1</p>
            </div>
          </div>
          
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeEditQuestionModal" 
              :disabled="isUpdatingQuestion"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              type="submit" 
              :disabled="isUpdatingQuestion"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isUpdatingQuestion" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isUpdatingQuestion ? 'Đang cập nhật...' : 'Cập nhật câu hỏi' }}
            </button>
              </div>
        </form>
      </div>
    </div>

    <!-- Delete Question Confirmation Modal -->
    <div v-if="showDeleteQuestionModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa câu hỏi</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa câu hỏi 
            <span class="font-semibold text-gray-900">"{{ deletingQuestion?.questionText || deletingQuestion?.content }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="closeDeleteQuestionModal" 
            :disabled="isDeletingQuestion"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteQuestion" 
            :disabled="isDeletingQuestion"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeletingQuestion" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeletingQuestion ? 'Đang xóa...' : 'Xóa câu hỏi' }}
          </button>
        </div>
      </div>
    </div>

    <!-- Add Answer Modal -->
    <div v-if="showAddAnswerModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Thêm đáp án mới</h3>
          <button @click="closeAddAnswerModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="saveNewAnswer" class="space-y-4">
              <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung đáp án *</label>
            <textarea 
              v-model="newAnswer.content" 
              rows="3"
              required 
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập nội dung đáp án"
            ></textarea>
              </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
                <input 
                v-model.number="newAnswer.orderIndex" 
                type="number" 
                min="1"
                  class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="1"
                />
              </div>
            
            <div class="flex items-center">
                <input 
                v-model="newAnswer.correct" 
                type="checkbox" 
                class="h-4 w-4 text-teal-600 focus:ring-teal-500 border-gray-300 rounded"
              />
              <label class="ml-2 block text-sm text-gray-900">
                Đáp án đúng
              </label>
              </div>
            </div>
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeAddAnswerModal" 
              :disabled="isCreatingAnswer"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              type="submit" 
              :disabled="isCreatingAnswer"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isCreatingAnswer" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isCreatingAnswer ? 'Đang tạo...' : 'Tạo đáp án' }}
            </button>
          </div>
        </form>
            </div>
          </div>
          
    <!-- Edit Answer Modal -->
    <div v-if="showEditAnswerModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-lg font-medium text-gray-900">Chỉnh sửa đáp án</h3>
          <button @click="closeEditAnswerModal" class="text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
            </svg>
          </button>
        </div>
        
        <form @submit.prevent="saveAnswerChanges" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung đáp án *</label>
            <textarea 
              v-model="editAnswerForm.content" 
              rows="3"
              required 
              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
              placeholder="Nhập nội dung đáp án"
            ></textarea>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
              <input 
                v-model.number="editAnswerForm.orderIndex" 
                type="number" 
                min="1"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                placeholder="1"
              />
            </div>
            
            <div class="flex items-center">
              <input 
                v-model="editAnswerForm.correct" 
                type="checkbox" 
                class="h-4 w-4 text-teal-600 focus:ring-teal-500 border-gray-300 rounded"
              />
              <label class="ml-2 block text-sm text-gray-900">
                Đáp án đúng
              </label>
            </div>
          </div>
          
          <div class="flex justify-end space-x-3 pt-4">
            <button 
              type="button" 
              @click="closeEditAnswerModal" 
              :disabled="isUpdatingAnswer"
              class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
            >
              Hủy
            </button>
            <button 
              type="submit" 
              :disabled="isUpdatingAnswer"
              class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50 flex items-center"
            >
              <svg v-if="isUpdatingAnswer" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              {{ isUpdatingAnswer ? 'Đang cập nhật...' : 'Cập nhật đáp án' }}
            </button>
          </div>
        </form>
      </div>
    </div>

    <!-- Delete Answer Confirmation Modal -->
    <div v-if="showDeleteAnswerModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div class="bg-white rounded-lg p-6 max-w-md w-full mx-4">
        <div class="flex items-center mb-4">
          <div class="flex-shrink-0">
            <svg class="h-6 w-6 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-lg font-medium text-gray-900">Xác nhận xóa đáp án</h3>
          </div>
        </div>
        
        <div class="mb-6">
          <p class="text-sm text-gray-600">
            Bạn có chắc chắn muốn xóa đáp án 
            <span class="font-semibold text-gray-900">"{{ deletingAnswer?.content }}"</span>?
          </p>
          <p class="text-sm text-red-600 mt-2">
            Hành động này không thể hoàn tác.
          </p>
        </div>
        
        <div class="flex justify-end space-x-3">
          <button 
            @click="closeDeleteAnswerModal" 
            :disabled="isDeletingAnswer"
            class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 disabled:opacity-50"
          >
            Hủy
          </button>
          <button 
            @click="handleDeleteAnswer" 
            :disabled="isDeletingAnswer"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 disabled:opacity-50 flex items-center"
          >
            <svg v-if="isDeletingAnswer" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeletingAnswer ? 'Đang xóa...' : 'Xóa đáp án' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAdminStore } from '../../stores/adminStore'
import AdminHeader from '../../components/admin/AdminHeader.vue'
import AdminSidebar from '../../components/admin/AdminSidebar.vue'
import AdminMobileSidebar from '../../components/admin/AdminMobileSidebar.vue'
import NotificationToast from '../../components/NotificationToast.vue'
import { getCourseById, getCourseSectionsByCourseId, getLessonsBySectionId, getExercisesByLessonId, deleteExercise, updateExercise, getExerciseQuestions, createExerciseQuestion, updateExerciseQuestion, deleteExerciseQuestion, importExerciseQuestions, createExerciseAnswer, updateExerciseAnswer, deleteExerciseAnswer } from '../../services/courseService'
import { CourseSectionListResponse, LessonListResponse } from '../../dto/responses/course/courseResponse'

const route = useRoute()
const router = useRouter()
const adminStore = useAdminStore()

// Update active tab based on current route
const updateActiveTabFromRoute = () => {
  const currentPath = route.path
  const activeTab = adminStore.getActiveTabFromRoute(currentPath)
  adminStore.setActiveTab(activeTab)
}

// Watch for route changes
watch(() => route.path, updateActiveTabFromRoute, { immediate: true })

// Route params
const courseId = computed(() => route.params.courseId)
const sectionId = computed(() => route.params.sectionId)
const lessonId = computed(() => route.params.lessonId)
const exerciseId = computed(() => route.params.exerciseId)

// Data state
const course = ref(null)
const section = ref(null)
const lesson = ref(null)
const exercise = ref(null)
const questions = ref([])
const isLoading = ref(false)
const isLoadingQuestions = ref(false)
const error = ref(null)
const questionsError = ref(null)

// Delete confirmation state
const showDeleteModal = ref(false)
const isDeleting = ref(false)

// Edit exercise modal state
const showEditExerciseModal = ref(false)
const isUpdatingExercise = ref(false)
const editExerciseForm = ref({
  title: '',
  description: '',
  difficulty: 'EASY',
  orderIndex: 1,
  maxScore: 10,
  timeLimitSec: null
})

// Create question modal state
const showCreateQuestionModal = ref(false)
const isCreatingQuestion = ref(false)
const newQuestion = ref({
  type: 'SINGLE_CHOICE',
  questionText: '',
  media: null,
  mediaType: null,
  mediaPreview: null,
  scoreWeight: 1,
  orderIndex: null
})

// Bulk create questions modal state
const showBulkCreateQuestionsModal = ref(false)
const isBulkCreatingQuestions = ref(false)
const bulkQuestionsFile = ref(null)

// Edit question modal state
const showEditQuestionModal = ref(false)
const isUpdatingQuestion = ref(false)
const editingQuestion = ref(null)
const editQuestionForm = ref({
  type: 'SINGLE_CHOICE',
  questionText: '',
  media: null,
  mediaType: null,
  mediaPreview: null,
  currentMediaUrl: null,
  scoreWeight: 1,
  orderIndex: 1
})

// Delete question confirmation state
const showDeleteQuestionModal = ref(false)
const isDeletingQuestion = ref(false)
const deletingQuestion = ref(null)

// Answer management state
const showAddAnswerModal = ref(false)
const showEditAnswerModal = ref(false)
const showDeleteAnswerModal = ref(false)
const isCreatingAnswer = ref(false)
const isUpdatingAnswer = ref(false)
const isDeletingAnswer = ref(false)
const currentQuestion = ref(null)
const currentAnswer = ref(null)
const deletingAnswer = ref(null)

// Answer form data
const newAnswer = ref({
  content: '',
  correct: false,
  orderIndex: 1
})

const editAnswerForm = ref({
  content: '',
  correct: false,
  orderIndex: 1
})

// Media upload refs
const newQuestionMediaInputRef = ref(null)
const editQuestionMediaInputRef = ref(null)

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'info',
  title: '',
  message: ''
})

// Methods
const fetchCourse = async () => {
  try {
    const response = await getCourseById(courseId.value)
    
    if (response.code === 0 && response.result) {
      course.value = response.result
      console.log('Course loaded:', course.value)
    } else {
      throw new Error(response.message || 'Không thể tải thông tin khóa học')
    }
  } catch (err) {
    console.error('Error fetching course:', err)
  }
}

const fetchSection = async () => {
  try {
    if (!courseId.value || !sectionId.value) {
      throw new Error('Course ID and Section ID are required')
    }
    
    const response = await getCourseSectionsByCourseId(courseId.value)
    
    if (response.code === 0 && response.result) {
      const sectionList = new CourseSectionListResponse(response.result)
      const foundSection = sectionList.sections.find(s => s.id === sectionId.value)
      
      if (foundSection) {
        section.value = foundSection
        console.log('Section loaded:', section.value)
      } else {
        throw new Error('Không tìm thấy chương học')
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin chương học')
    }
  } catch (err) {
    console.error('Error fetching section:', err)
  }
}

const fetchLesson = async () => {
  try {
    if (!sectionId.value || !lessonId.value) {
      throw new Error('Section ID and Lesson ID are required')
    }
    
    const response = await getLessonsBySectionId(sectionId.value)
    
    if (response.code === 0 && response.result) {
      const lessonList = new LessonListResponse(response.result)
      const foundLesson = lessonList.lessons.find(l => l.id === lessonId.value)
      
      if (foundLesson) {
        lesson.value = foundLesson
        console.log('Lesson loaded:', lesson.value)
      } else {
        throw new Error('Không tìm thấy bài học')
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin bài học')
    }
  } catch (err) {
    console.error('Error fetching lesson:', err)
  }
}

const fetchExercise = async () => {
  try {
    isLoading.value = true
    error.value = null
    
    if (!lessonId.value || !exerciseId.value) {
      throw new Error('Lesson ID and Exercise ID are required')
    }
    
    const response = await getExercisesByLessonId(lessonId.value)
    
    if (response.code === 0 && response.result) {
      const foundExercise = response.result.find(e => e.id === exerciseId.value)
      
      if (foundExercise) {
        exercise.value = foundExercise
        console.log('Exercise loaded:', exercise.value)
        
        // Set questions from exercise response
        questions.value = exercise.value.questions || []
        console.log('Questions loaded from exercise:', questions.value)
      } else {
        throw new Error('Không tìm thấy bài tập')
      }
    } else {
      throw new Error(response.message || 'Không thể tải thông tin bài tập')
    }
  } catch (err) {
    console.error('Error fetching exercise:', err)
    error.value = err.message || 'Có lỗi xảy ra khi tải thông tin bài tập'
  } finally {
    isLoading.value = false
  }
}

const fetchQuestions = async () => {
  if (!exercise.value) return
  
  try {
    isLoadingQuestions.value = true
    questionsError.value = null
    
    // Refresh exercise data to get updated questions
    const response = await getExercisesByLessonId(lessonId.value)
    
    if (response.code === 0 && response.result) {
      const foundExercise = response.result.find(e => e.id === exerciseId.value)
      
      if (foundExercise) {
        exercise.value = foundExercise
        questions.value = exercise.value.questions || []
        console.log('Questions refreshed:', questions.value)
      }
    } else {
      questions.value = []
      console.log('No questions found for exercise')
    }
  } catch (err) {
    console.error('Error fetching questions:', err)
    questionsError.value = err.message || 'Có lỗi xảy ra khi tải danh sách câu hỏi'
    questions.value = []
  } finally {
    isLoadingQuestions.value = false
  }
}

const getExerciseTypeLabel = (type) => {
  const typeMap = {
    'MULTIPLE_CHOICE': 'Trắc nghiệm',
    'TRUE_FALSE': 'Đúng/Sai',
    'FILL_BLANK': 'Điền vào chỗ trống',
    'ESSAY': 'Tự luận'
  }
  return typeMap[type] || type
}

const getDifficultyLabel = (difficulty) => {
  const difficultyMap = {
    'EASY': 'Dễ',
    'MEDIUM': 'Trung bình',
    'HARD': 'Khó'
  }
  return difficultyMap[difficulty] || difficulty
}

const getQuestionTypeLabel = (type) => {
  const typeMap = {
    'SINGLE_CHOICE': 'Một đáp án đúng',
    'MULTI_CHOICE': 'Nhiều đáp án đúng',
    'TRUE_FALSE': 'Đúng/Sai',
    'FILL_IN_BLANK': 'Điền vào chỗ trống',
    'SENTENCE_REORDER': 'Sắp xếp trật tự',
    'OPEN_ENDED': 'Tự luận',
    'LISTENING': 'Nghe hiểu',
    'SPEAKING': 'Nói/Phát âm'
  }
  return typeMap[type] || type
}

const getMediaType = (url) => {
  if (!url) return null
  const extension = url.split('.').pop().toLowerCase()
  if (['jpg', 'jpeg', 'png', 'gif', 'webp'].includes(extension)) return 'IMAGE'
  if (['mp4', 'avi', 'mov', 'wmv', 'flv'].includes(extension)) return 'VIDEO'
  if (['mp3', 'wav', 'ogg', 'aac', 'm4a'].includes(extension)) return 'AUDIO'
  return null
}

// Media upload methods for new question
const triggerNewQuestionMediaUpload = () => {
  newQuestionMediaInputRef.value?.click()
}

const handleNewQuestionMediaUpload = (event) => {
  const file = event.target.files[0]
  if (!file) return

  // Validate file size
  const maxSize = file.type.startsWith('image/') ? 10 * 1024 * 1024 : 
                  file.type.startsWith('video/') ? 100 * 1024 * 1024 : 
                  50 * 1024 * 1024 // audio

  if (file.size > maxSize) {
    const maxSizeMB = maxSize / (1024 * 1024)
    showErrorNotification('Lỗi', `Kích thước file quá lớn. Tối đa ${maxSizeMB}MB`)
    return
  }

  // Determine media type
  let mediaType = null
  if (file.type.startsWith('image/')) {
    mediaType = 'IMAGE'
  } else if (file.type.startsWith('video/')) {
    mediaType = 'VIDEO'
  } else if (file.type.startsWith('audio/')) {
    mediaType = 'AUDIO'
  } else {
    showErrorNotification('Lỗi', 'Định dạng file không được hỗ trợ')
    return
  }

  // Set media data
  newQuestion.value.media = file
  newQuestion.value.mediaType = mediaType

  // Create preview for images
  if (mediaType === 'IMAGE') {
    const reader = new FileReader()
    reader.onload = (e) => {
      newQuestion.value.mediaPreview = e.target.result
    }
    reader.readAsDataURL(file)
  } else {
    newQuestion.value.mediaPreview = null
  }

  showSuccessNotification('Thành công', `File "${file.name}" đã được chọn`)
}

const removeNewQuestionMedia = () => {
  newQuestion.value.media = null
  newQuestion.value.mediaType = null
  newQuestion.value.mediaPreview = null
  if (newQuestionMediaInputRef.value) {
    newQuestionMediaInputRef.value.value = ''
  }
}

const openEditModal = () => {
  if (!exercise.value) return
  
  editExerciseForm.value = {
    title: exercise.value.title || '',
    description: exercise.value.description || '',
    difficulty: exercise.value.difficulty || 'EASY',
    orderIndex: exercise.value.orderIndex || 1,
    maxScore: exercise.value.maxScore || 10,
    timeLimitSec: exercise.value.timeLimitSec || null
  }
  showEditExerciseModal.value = true
}

const closeEditExerciseModal = () => {
  showEditExerciseModal.value = false
  editExerciseForm.value = {
    title: '',
    description: '',
    difficulty: 'EASY',
    orderIndex: 1,
    maxScore: 10,
    timeLimitSec: null
  }
}

const saveExerciseChanges = async () => {
  if (!exercise.value) return
  
  try {
    isUpdatingExercise.value = true
    
    // Validation
    if (!editExerciseForm.value.title || editExerciseForm.value.title.trim() === '') {
      showErrorNotification('Lỗi', 'Vui lòng nhập tiêu đề bài tập')
      return
    }
    
    if (!editExerciseForm.value.difficulty) {
      showErrorNotification('Lỗi', 'Vui lòng chọn độ khó bài tập')
      return
    }
    
    if (!editExerciseForm.value.orderIndex || editExerciseForm.value.orderIndex < 1) {
      showErrorNotification('Lỗi', 'Thứ tự phải là số lớn hơn hoặc bằng 1')
      return
    }
    
    if (!editExerciseForm.value.maxScore || editExerciseForm.value.maxScore < 1) {
      showErrorNotification('Lỗi', 'Điểm tối đa phải lớn hơn hoặc bằng 1')
      return
    }
    
    // timeLimitSec is optional, but if provided should be valid
    if (editExerciseForm.value.timeLimitSec && editExerciseForm.value.timeLimitSec < 1) {
      showErrorNotification('Lỗi', 'Thời gian giới hạn phải lớn hơn hoặc bằng 1 giây')
      return
    }
    
    const exerciseData = {
      title: editExerciseForm.value.title.trim(),
      description: editExerciseForm.value.description?.trim() || null,
      difficulty: editExerciseForm.value.difficulty,
      orderIndex: editExerciseForm.value.orderIndex,
      maxScore: editExerciseForm.value.maxScore,
      timeLimitSec: editExerciseForm.value.timeLimitSec || null
    }
    
    const response = await updateExercise(exercise.value.id, exerciseData)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật bài tập thành công', `Bài tập "${exerciseData.title}" đã được cập nhật.`)
      
      // Update local exercise data
      exercise.value = {
        ...exercise.value,
        ...exerciseData
      }
      
      closeEditExerciseModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật bài tập')
    }
  } catch (err) {
    console.error('Error updating exercise:', err)
    showErrorNotification('Lỗi cập nhật bài tập', err.message || 'Có lỗi xảy ra khi cập nhật bài tập')
  } finally {
    isUpdatingExercise.value = false
  }
}

const confirmDeleteExercise = () => {
  showDeleteModal.value = true
}

const handleDeleteExercise = async () => {
  if (!exercise.value) return
  
  try {
    isDeleting.value = true
    
    const response = await deleteExercise(exercise.value.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa bài tập thành công', `Bài tập "${exercise.value.title}" đã được xóa.`)
      
      // Redirect to lesson detail page
      setTimeout(() => {
        router.push(`/admin/courses/${courseId.value}/sections/${sectionId.value}/lessons/${lessonId.value}`)
      }, 1500)
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa bài tập')
    }
  } catch (err) {
    console.error('Error deleting exercise:', err)
    showErrorNotification('Lỗi xóa bài tập', err.message || 'Có lỗi xảy ra khi xóa bài tập')
  } finally {
    isDeleting.value = false
  }
}

const cancelDelete = () => {
  showDeleteModal.value = false
}

const openCreateQuestionModal = () => {
  if (!exercise.value) return
  
  newQuestion.value = {
    type: 'SINGLE_CHOICE',
    questionText: '',
    media: null,
    mediaType: null,
    mediaPreview: null,
    scoreWeight: 1,
    orderIndex: getNextQuestionOrderIndex()
  }
  showCreateQuestionModal.value = true
}

const closeCreateQuestionModal = () => {
  showCreateQuestionModal.value = false
  newQuestion.value = {
    type: 'SINGLE_CHOICE',
    questionText: '',
    media: null,
    mediaType: null,
    mediaPreview: null,
    scoreWeight: 1,
    orderIndex: 1
  }
}

const saveNewQuestion = async () => {
  if (!exercise.value) return
  
  try {
    isCreatingQuestion.value = true
    
    // Validation
    if (!newQuestion.value.type) {
      showErrorNotification('Lỗi', 'Vui lòng chọn loại câu hỏi')
      return
    }
    
    if (!newQuestion.value.questionText || newQuestion.value.questionText.trim() === '') {
      showErrorNotification('Lỗi', 'Vui lòng nhập nội dung câu hỏi')
      return
    }
    
    // Validate orderIndex (required)
    if (!newQuestion.value.orderIndex || newQuestion.value.orderIndex < 1) {
      showErrorNotification('Lỗi', 'Thứ tự phải là số lớn hơn hoặc bằng 1')
      return
    }
    
    // Set default scoreWeight if not provided
    const scoreWeight = newQuestion.value.scoreWeight || 1
    
    // Validate scoreWeight
    if (scoreWeight < 1) {
      showErrorNotification('Lỗi', 'Điểm số phải lớn hơn hoặc bằng 1')
      return
    }
    
    const questionData = {
      type: newQuestion.value.type,
      questionText: newQuestion.value.questionText.trim(),
      exerciseId: exercise.value.id,
      media: newQuestion.value.media,
      mediaType: newQuestion.value.mediaType,
      scoreWeight: scoreWeight,
      orderIndex: newQuestion.value.orderIndex
    }
    
    const response = await createExerciseQuestion(questionData)
    
    if (response.code === 0) {
      showSuccessNotification('Tạo câu hỏi thành công', `Câu hỏi đã được thêm vào bài tập.`)
      
      // Refresh questions list
      await fetchQuestions()
      
      closeCreateQuestionModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi tạo câu hỏi')
    }
  } catch (err) {
    console.error('Error creating question:', err)
    showErrorNotification('Lỗi tạo câu hỏi', err.message || 'Có lỗi xảy ra khi tạo câu hỏi')
  } finally {
    isCreatingQuestion.value = false
  }
}

const openBulkCreateQuestionsModal = () => {
  bulkQuestionsFile.value = null
  showBulkCreateQuestionsModal.value = true
}

const closeBulkCreateQuestionsModal = () => {
  showBulkCreateQuestionsModal.value = false
  bulkQuestionsFile.value = null
}

const handleFileUpload = (event) => {
  const file = event.target.files[0]
  if (!file) return
  
  if (!file.name.endsWith('.xlsx') && !file.name.endsWith('.xls')) {
    showErrorNotification('Lỗi', 'Vui lòng chọn file Excel (.xlsx hoặc .xls)')
    return
  }
  
  bulkQuestionsFile.value = file
  showSuccessNotification('Thành công', `File "${file.name}" đã được chọn và sẵn sàng để import.`)
}


const saveBulkQuestions = async () => {
  if (!exercise.value) return
  
  try {
    isBulkCreatingQuestions.value = true
    
    if (!bulkQuestionsFile.value) {
      showErrorNotification('Lỗi', 'Vui lòng chọn file Excel')
      return
    }
    
    // Call the new import API
    const response = await importExerciseQuestions(exercise.value.id, bulkQuestionsFile.value)
    
    if (response.code === 0) {
      showSuccessNotification('Import câu hỏi thành công', `Đã import thành công ${response.result?.importedCount || 0} câu hỏi từ file Excel.`)
      
      // Refresh questions list
      await fetchQuestions()
      closeBulkCreateQuestionsModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi import câu hỏi')
    }
  } catch (err) {
    console.error('Error importing bulk questions:', err)
    showErrorNotification('Lỗi import câu hỏi', err.message || 'Có lỗi xảy ra khi import câu hỏi từ file Excel')
  } finally {
    isBulkCreatingQuestions.value = false
  }
}

const openEditQuestionModal = (question) => {
  editingQuestion.value = question
  editQuestionForm.value = {
    type: question.type || 'SINGLE_CHOICE',
    questionText: question.questionText || '',
    scoreWeight: question.scoreWeight || 1,
    orderIndex: question.orderIndex || 1,
    // Media fields
    media: null,
    mediaType: null,
    mediaPreview: null,
    currentMediaUrl: question.metadataJson || null
  }
  showEditQuestionModal.value = true
}

const closeEditQuestionModal = () => {
  showEditQuestionModal.value = false
  editingQuestion.value = null
  editQuestionForm.value = {
    type: 'SINGLE_CHOICE',
    questionText: '',
    media: null,
    mediaType: null,
    mediaPreview: null,
    currentMediaUrl: null,
    scoreWeight: 1,
    orderIndex: 1
  }
}

const saveQuestionChanges = async () => {
  if (!editingQuestion.value) return
  
  try {
    isUpdatingQuestion.value = true
    
    // Validation
    if (!editQuestionForm.value.type) {
      showErrorNotification('Lỗi', 'Vui lòng chọn loại câu hỏi')
      return
    }
    
    if (!editQuestionForm.value.questionText || editQuestionForm.value.questionText.trim() === '') {
      showErrorNotification('Lỗi', 'Vui lòng nhập nội dung câu hỏi')
      return
    }
    
    if (!editQuestionForm.value.orderIndex || editQuestionForm.value.orderIndex < 1) {
      showErrorNotification('Lỗi', 'Thứ tự phải là số lớn hơn hoặc bằng 1')
      return
    }
    
    // Validate scoreWeight if provided
    if (editQuestionForm.value.scoreWeight !== null && editQuestionForm.value.scoreWeight < 1) {
      showErrorNotification('Lỗi', 'Điểm số phải lớn hơn hoặc bằng 1')
      return
    }
    
    const finalOrderIndex = editQuestionForm.value.orderIndex
    const finalScoreWeight = editQuestionForm.value.scoreWeight || 1
    
    const questionData = {
      type: editQuestionForm.value.type,
      questionText: editQuestionForm.value.questionText.trim(),
      scoreWeight: finalScoreWeight,
      orderIndex: finalOrderIndex,
      media: editQuestionForm.value.media,
      mediaType: editQuestionForm.value.mediaType
    }
    
    const response = await updateExerciseQuestion(editingQuestion.value.id, questionData)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật câu hỏi thành công', `Câu hỏi đã được cập nhật.`)
      
      // Update local question data
      const questionIndex = questions.value.findIndex(q => q.id === editingQuestion.value.id)
      if (questionIndex !== -1) {
        questions.value[questionIndex] = {
          ...questions.value[questionIndex],
          ...questionData
        }
      }
      
      closeEditQuestionModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật câu hỏi')
    }
  } catch (err) {
    console.error('Error updating question:', err)
    showErrorNotification('Lỗi cập nhật câu hỏi', err.message || 'Có lỗi xảy ra khi cập nhật câu hỏi')
  } finally {
    isUpdatingQuestion.value = false
  }
}

const confirmDeleteQuestion = (question) => {
  deletingQuestion.value = question
  showDeleteQuestionModal.value = true
}

const handleDeleteQuestion = async () => {
  if (!deletingQuestion.value) return
  
  try {
    isDeletingQuestion.value = true
    
    const response = await deleteExerciseQuestion(deletingQuestion.value.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa câu hỏi thành công', `Câu hỏi "${deletingQuestion.value.questionText || deletingQuestion.value.content}" đã được xóa.`)
      
      // Remove from local questions list
      const questionIndex = questions.value.findIndex(q => q.id === deletingQuestion.value.id)
      if (questionIndex !== -1) {
        questions.value.splice(questionIndex, 1)
      }
      
      closeDeleteQuestionModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa câu hỏi')
    }
  } catch (err) {
    console.error('Error deleting question:', err)
    showErrorNotification('Lỗi xóa câu hỏi', err.message || 'Có lỗi xảy ra khi xóa câu hỏi')
  } finally {
    isDeletingQuestion.value = false
  }
}

const closeDeleteQuestionModal = () => {
  showDeleteQuestionModal.value = false
  deletingQuestion.value = null
}

const getNextQuestionOrderIndex = () => {
  if (questions.value.length === 0) return 1
  return Math.max(...questions.value.map(q => q.orderIndex || 0)) + 1
}

const getCorrectAnswerOption = (answers) => {
  if (!answers || !Array.isArray(answers)) return ''
  const correctIndex = answers.findIndex(answer => answer.correct)
  return correctIndex >= 0 ? String.fromCharCode(65 + correctIndex) : ''
}

// Media upload methods for edit question
const triggerEditQuestionMediaUpload = () => {
  editQuestionMediaInputRef.value?.click()
}

const handleEditQuestionMediaUpload = (event) => {
  const file = event.target.files[0]
  if (!file) return

  // Validate file size
  const maxSize = file.type.startsWith('image/') ? 10 * 1024 * 1024 : 
                  file.type.startsWith('video/') ? 100 * 1024 * 1024 : 
                  50 * 1024 * 1024 // audio

  if (file.size > maxSize) {
    const maxSizeMB = maxSize / (1024 * 1024)
    showErrorNotification('Lỗi', `Kích thước file quá lớn. Tối đa ${maxSizeMB}MB`)
    return
  }

  // Determine media type
  let mediaType = null
  if (file.type.startsWith('image/')) {
    mediaType = 'IMAGE'
  } else if (file.type.startsWith('video/')) {
    mediaType = 'VIDEO'
  } else if (file.type.startsWith('audio/')) {
    mediaType = 'AUDIO'
  } else {
    showErrorNotification('Lỗi', 'Định dạng file không được hỗ trợ')
    return
  }

  // Set media data
  editQuestionForm.value.media = file
  editQuestionForm.value.mediaType = mediaType

  // Create preview for images
  if (mediaType === 'IMAGE') {
    const reader = new FileReader()
    reader.onload = (e) => {
      editQuestionForm.value.mediaPreview = e.target.result
    }
    reader.readAsDataURL(file)
  } else {
    editQuestionForm.value.mediaPreview = null
  }

  showSuccessNotification('Thành công', `File "${file.name}" đã được chọn`)
}

const removeEditQuestionMedia = () => {
  editQuestionForm.value.media = null
  editQuestionForm.value.mediaType = null
  editQuestionForm.value.mediaPreview = null
  if (editQuestionMediaInputRef.value) {
    editQuestionMediaInputRef.value.value = ''
  }
}

// Answer management methods
const openAddAnswerModal = (question) => {
  currentQuestion.value = question
  newAnswer.value = {
    content: '',
    correct: false,
    orderIndex: getNextAnswerOrderIndex(question)
  }
  showAddAnswerModal.value = true
}

const closeAddAnswerModal = () => {
  showAddAnswerModal.value = false
  currentQuestion.value = null
  newAnswer.value = {
    content: '',
    correct: false,
    orderIndex: 1
  }
}

const openEditAnswerModal = (question, answer) => {
  currentQuestion.value = question
  currentAnswer.value = answer
  editAnswerForm.value = {
    content: answer.content || '',
    correct: answer.correct || false,
    orderIndex: answer.orderIndex || 1
  }
  showEditAnswerModal.value = true
}

const closeEditAnswerModal = () => {
  showEditAnswerModal.value = false
  currentQuestion.value = null
  currentAnswer.value = null
  editAnswerForm.value = {
    content: '',
    correct: false,
    orderIndex: 1
  }
}

const confirmDeleteAnswer = (question, answer) => {
  currentQuestion.value = question
  deletingAnswer.value = answer
  showDeleteAnswerModal.value = true
}

const closeDeleteAnswerModal = () => {
  showDeleteAnswerModal.value = false
  currentQuestion.value = null
  deletingAnswer.value = null
}

const getNextAnswerOrderIndex = (question) => {
  if (!question.answers || question.answers.length === 0) return 1
  return Math.max(...question.answers.map(a => a.orderIndex || 0)) + 1
}

const saveNewAnswer = async () => {
  if (!currentQuestion.value) return
  
  try {
    isCreatingAnswer.value = true
    
    // Validation
    if (!newAnswer.value.content || newAnswer.value.content.trim() === '') {
      showErrorNotification('Lỗi', 'Vui lòng nhập nội dung đáp án')
      return
    }
    
    const answerData = {
      content: newAnswer.value.content.trim(),
      correct: newAnswer.value.correct,
      orderIndex: newAnswer.value.orderIndex,
      questionId: currentQuestion.value.id
    }
    
    // Call API to create answer
    const response = await createExerciseAnswer(answerData)
    
    if (response.code === 0) {
      showSuccessNotification('Tạo đáp án thành công', 'Đáp án đã được thêm vào câu hỏi.')
      
      // Refresh questions list
      await fetchQuestions()
      
      closeAddAnswerModal()
  } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi tạo đáp án')
    }
  } catch (err) {
    console.error('Error creating answer:', err)
    showErrorNotification('Lỗi tạo đáp án', err.message || 'Có lỗi xảy ra khi tạo đáp án')
  } finally {
    isCreatingAnswer.value = false
  }
}

const saveAnswerChanges = async () => {
  if (!currentAnswer.value) return
  
  try {
    isUpdatingAnswer.value = true
    
    // Validation
    if (!editAnswerForm.value.content || editAnswerForm.value.content.trim() === '') {
      showErrorNotification('Lỗi', 'Vui lòng nhập nội dung đáp án')
      return
    }
    
    const answerData = {
      content: editAnswerForm.value.content.trim(),
      correct: editAnswerForm.value.correct,
      orderIndex: editAnswerForm.value.orderIndex
    }
    
    // Call API to update answer
    const response = await updateExerciseAnswer(currentAnswer.value.id, answerData)
    
    if (response.code === 0) {
      showSuccessNotification('Cập nhật đáp án thành công', 'Đáp án đã được cập nhật.')
      
      // Refresh questions list
      await fetchQuestions()
      
      closeEditAnswerModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật đáp án')
    }
  } catch (err) {
    console.error('Error updating answer:', err)
    showErrorNotification('Lỗi cập nhật đáp án', err.message || 'Có lỗi xảy ra khi cập nhật đáp án')
  } finally {
    isUpdatingAnswer.value = false
  }
}

const handleDeleteAnswer = async () => {
  if (!deletingAnswer.value) return
  
  try {
    isDeletingAnswer.value = true
    
    // Call API to delete answer
    const response = await deleteExerciseAnswer(deletingAnswer.value.id)
    
    if (response.code === 0) {
      showSuccessNotification('Xóa đáp án thành công', 'Đáp án đã được xóa.')
      
      // Refresh questions list
      await fetchQuestions()
      
      closeDeleteAnswerModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi xóa đáp án')
    }
  } catch (err) {
    console.error('Error deleting answer:', err)
    showErrorNotification('Lỗi xóa đáp án', err.message || 'Có lỗi xảy ra khi xóa đáp án')
  } finally {
    isDeletingAnswer.value = false
  }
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

const showInfoNotification = (title, message) => {
  notificationData.value = {
    type: 'info',
    title,
    message
  }
  showNotification.value = true
}

const closeNotification = () => {
  showNotification.value = false
}


// Lifecycle
onMounted(async () => {
  await fetchCourse()
  await fetchSection()
  await fetchLesson()
  await fetchExercise()
})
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
