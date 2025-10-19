<template>
  <div class="h-screen flex flex-col bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 overflow-hidden">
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

     <!-- Main Learning Content -->
     <main class="flex-1 flex overflow-hidden relative">
        <!-- Floating restore controls - Left side (removed to prevent overlap; moved into header) -->

        <!-- Floating restore controls - Right side (removed to align with inline header controls) -->

              <!-- Left Sidebar -->
        <div v-show="showLeftSidebar" class="w-80 bg-white shadow-lg border-r border-gray-200 flex flex-col left-sidebar">
        <!-- Course Info Header -->
        <div class="p-4 border-b border-gray-200 bg-gradient-to-r from-purple-600 to-blue-600 text-white">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3 flex-1 min-w-0">
              <button @click="goBack" class="text-white hover:text-purple-200 transition-colors">
                <Icon name="ArrowLeftIcon" icon-class="w-5 h-5" />
              </button>
              <div class="flex-1 min-w-0">
                <h2 class="font-semibold text-sm truncate">{{ course?.title }}</h2>
                <p class="text-xs text-purple-200 truncate">
                  {{ sectionId ? getCurrentSectionTitle() : course?.description }}
                </p>
              </div>
            </div>
            <button @click="showLeftSidebar = false" class="text-white hover:text-purple-200 transition-colors p-1 rounded" title="Thu nhỏ mục lục">
              <Icon name="MiniSizeIcon" icon-class="w-4 h-4" />
            </button>
          </div>
        </div>

        <!-- Progress Bar -->
        <div class="p-4 border-b border-gray-200">
          <div class="flex items-center justify-between mb-2">
            <span class="text-sm font-medium text-gray-700">Tiến độ học tập</span>
            <div class="text-right">
            <span class="text-sm text-gray-500">{{ Math.round(learningProgress) }}%</span>
              <div class="text-xs text-gray-400 mt-1">
                {{ getCurrentLessons().filter(l => l.completed || isLessonCompletedById(l.id)).length }}/{{ getCurrentLessons().length }} bài học
              </div>
            </div>
          </div>
          <div class="w-full bg-gray-200 rounded-full h-2">
            <div 
              class="bg-gradient-to-r from-purple-500 to-blue-500 h-2 rounded-full transition-all duration-500"
              :style="{ width: `${learningProgress}%` }"
            ></div>
          </div>
          <!-- Progress milestones -->
          <div class="flex justify-between text-xs text-gray-400 mt-1">
            <span>0%</span>
            <span v-if="learningProgress >= 25" class="text-purple-600">25%</span>
            <span v-if="learningProgress >= 50" class="text-purple-600">50%</span>
            <span v-if="learningProgress >= 75" class="text-purple-600">75%</span>
            <span v-if="learningProgress >= 100" class="text-green-600 font-medium">100%</span>
          </div>
        </div>

        <!-- Navigation Header -->
        <div class="border-b border-gray-200">
          <div class="px-4 py-3 text-sm font-medium text-purple-600 bg-purple-50 border-b-2 border-purple-600">
            <Icon name="BookOpenIcon" icon-class="w-4 h-4 mr-2" />
            Bài học
                    </div>
                  </div>
                  
        <!-- Content List -->
        <div class="flex-1 overflow-y-auto">
          <!-- Lessons List -->
          <div class="p-4 pb-8">
                    <!-- Loading State -->
                    <div v-if="isLoadingLessons" class="flex items-center justify-center py-4">
                      <div class="w-4 h-4 border-2 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
                      <span class="ml-2 text-sm text-gray-500">Đang tải bài học...</span>
                    </div>
                    
                    <!-- Lessons List -->
            <div v-else-if="getCurrentLessons().length > 0" class="space-y-2">
                                              <div
                v-for="lesson in getCurrentLessons()"
                          :key="lesson.id"
                          class="lesson-container"
                        >
                          <!-- Lesson Header -->
                          <div class="lesson-item"
                               :class="selectedLesson?.id === lesson.id 
                                 ? 'bg-purple-100 text-purple-700' 
                                 : 'hover:bg-gray-100'">
                            <!-- Lesson Content (Clickable to select lesson) -->
                            <div @click="selectLesson(lesson)" class="flex items-center gap-3 flex-1 cursor-pointer">
                              <div class="lesson-icon relative"
                                   :class="isLessonCompletedById(lesson.id) || lesson.completed
                                     ? 'bg-green-500 text-white' 
                                     : lesson.id === selectedLesson?.id && isLessonInProgress
                                       ? 'bg-blue-500 text-white' 
                                     : lesson.id === selectedLesson?.id 
                                       ? 'bg-purple-500 text-white' 
                                       : 'bg-gray-200 text-gray-600'">
                                <!-- Progress indicator for current lesson -->
                                <div v-if="lesson.id === selectedLesson?.id && isLessonInProgress" 
                                     class="absolute -top-1 -right-1 w-3 h-3 bg-orange-400 rounded-full animate-pulse border-2 border-white"></div>
                                
                                <Icon v-if="isLessonCompletedById(lesson.id) || lesson.completed" name="CheckIcon" icon-class="w-3 h-3" />
                                <Icon v-else-if="lesson.id === selectedLesson?.id && isLessonInProgress" name="PlayIcon" icon-class="w-3 h-3" />
                                <span v-else>{{ lesson.orderIndex }}</span>
                              </div>
                              <div class="lesson-content">
                                <h5 class="lesson-title">{{ lesson.title }}</h5>
                                  <p class="lesson-subtitle">
                                    Bài học {{ lesson.orderIndex }}
                                    <span v-if="lesson.durationSec" class="text-gray-500">
                                      • {{ Math.floor(lesson.durationSec / 60) }}:{{ (lesson.durationSec % 60).toString().padStart(2, '0') }}
                                    </span>
                                    <span v-if="lesson.id === selectedLesson?.id && isLessonInProgress" class="text-blue-600 font-medium">
                                      • Đang học
                                    </span>
                                  </p>
                              </div>
                            </div>
                            
                            <!-- Exercise Dropdown Button (Separate click area) -->
                            <button 
                              v-if="getExercisesForLesson(lesson.id).length > 0"
                              @click.stop="toggleLesson(lesson.id)"
                              class="p-1 hover:bg-gray-200 rounded transition-colors"
                              :title="expandedLessons.includes(lesson.id) ? 'Đóng bài tập' : 'Mở bài tập'"
                            >
                              <Icon 
                                :name="expandedLessons.includes(lesson.id) ? 'ChevronDownIcon' : 'ChevronRightIcon'" 
                                icon-class="w-4 h-4 text-gray-500" 
                              />
                            </button>
                          </div>
                          
                          <!-- Exercises List (Collapsible) -->
                          <div v-if="expandedLessons.includes(lesson.id)" class="ml-6 mt-2 space-y-1">
                            <!-- Loading State -->
                            <div v-if="isLoadingExercises" class="flex items-center justify-center py-2">
                              <div class="w-3 h-3 border-2 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
                              <span class="ml-2 text-xs text-gray-500">Đang tải bài tập...</span>
                            </div>
                            
                            <!-- Exercises List -->
                            <div v-else>
                              <div
                                v-for="exercise in getExercisesForLesson(lesson.id)"
                                :key="exercise.id"
                                @click="selectExercise(exercise)"
                                class="exercise-item"
                                :class="selectedExercise?.id === exercise.id 
                                  ? 'bg-orange-100 text-orange-700' 
                                  : 'hover:bg-gray-50'"
                              >
                                <div class="exercise-icon"
                                     :class="exercise.completed 
                                       ? 'bg-green-500 text-white' 
                                       : exercise.id === selectedExercise?.id 
                                         ? 'bg-orange-500 text-white' 
                                         : 'bg-orange-200 text-orange-600'">
                                  <!-- Loading State -->
                                  <div v-if="exerciseStates[exercise.id] === 'loading'" class="w-3 h-3 border-2 border-orange-300 border-t-orange-600 rounded-full animate-spin"></div>
                                  <!-- Error State -->
                                  <Icon v-else-if="exerciseStates[exercise.id] === 'error'" name="XMarkIcon" icon-class="w-3 h-3" />
                                  <!-- Default State -->
                                  <Icon v-else name="AcademicCapIcon" icon-class="w-3 h-3" />
                                </div>
                                <div class="exercise-content">
                                  <h6 class="exercise-title">{{ exercise.title }}</h6>
                                  <p class="exercise-subtitle">
                                    {{ exercise.type }} • {{ exercise.maxScore }} điểm
                                    <span v-if="exerciseStates[exercise.id] === 'loading'" class="text-orange-600"> • Đang tải...</span>
                                    <span v-else-if="exerciseStates[exercise.id] === 'error'" class="text-red-600"> • Lỗi</span>
                                    <span v-else-if="exerciseStates[exercise.id] === 'loaded'" class="text-green-600"> • Sẵn sàng</span>
                                  </p>
                                </div>
                              </div>
                              
                              <!-- No exercises message -->
                              <div v-if="getExercisesForLesson(lesson.id).length === 0" class="text-center py-2">
                                <p class="text-xs text-gray-500">Chưa có bài tập nào</p>
                  </div>
                </div>
              </div>
            </div>
          </div>

            <!-- No lessons message -->
            <div v-else class="text-center py-8">
              <Icon name="BookOpenIcon" icon-class="w-16 h-16 text-gray-300 mx-auto mb-4" />
              <h3 class="text-lg font-semibold text-gray-700 mb-2">Chưa có bài học</h3>
              <p class="text-gray-500">Khóa học này chưa có bài học nào</p>
            </div>
          </div>
        </div>
      </div>

             <!-- Main Content Area -->
       <div class="flex-1 flex flex-col overflow-hidden">
        <!-- Content Header -->
        <div class="bg-white border-b border-gray-200 p-4">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3 min-w-0">
              <button
                v-if="!showLeftSidebar"
                @click="showLeftSidebar = true"
                class="flex items-center gap-2 px-3 py-2 bg-gradient-to-r from-purple-600 to-blue-600 text-white rounded-lg shadow hover:shadow-md transition"
                title="Hiện mục lục khóa học"
              >
                <Icon name="ListIcon" icon-class="w-4 h-4" />
                <span class="text-sm font-medium">Mục lục</span>
              </button>
              <div class="min-w-0">
                <h1 class="text-xl font-bold text-gray-900 truncate">
                  {{ selectedLesson?.title || selectedExercise?.title || 'Chọn bài học hoặc bài tập' }}
                </h1>
                <p class="text-sm text-gray-600 mt-1 truncate">
                  {{ selectedLesson?.description || selectedExercise?.description || 'Bắt đầu học tập ngay hôm nay' }}
                </p>
              </div>
            </div>
            <div class="flex items-center gap-2">
              <!-- Show Chat AI button inline, matching size with Mục lục button -->
              <button
                v-if="!showRightChat"
                @click="showRightChat = true"
                class="flex items-center gap-2 px-3 py-2 bg-gradient-to-r from-purple-600 to-blue-600 text-white rounded-lg shadow hover:shadow-md transition"
                title="Hiện Chat AI trợ lý"
              >
                <Icon name="CpuChipIcon" icon-class="w-4 h-4" />
                <span class="text-sm font-medium">Chat AI</span>
              </button>
              <!-- Lesson Progress Timer (only show for lessons) -->
              <div v-if="shouldShowLessonTimer" class="flex items-center gap-3 px-4 py-1 bg-gradient-to-r from-blue-50 to-indigo-50 border border-blue-200 rounded-lg shadow-sm">
                <div class="flex items-center gap-2">
                  <div class="relative">
                    <Icon name="ClockIcon" icon-class="w-5 h-5 text-blue-600" />
                    <div class="absolute -top-1 -right-1 w-2 h-2 bg-orange-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-lg font-bold text-blue-900">{{ formattedRemainingTime }}</div>
                    <div class="text-xs text-blue-600">còn lại</div>
                  </div>
                </div>
                <div class="flex-1">
                  <div class="flex items-center justify-between mb-1">
                    <span class="text-xs text-blue-700">Tiến độ</span>
                    <span class="text-xs font-medium text-blue-800">{{ Math.round(lessonProgressPercentage) }}%</span>
                  </div>
                  <div class="w-full h-2 bg-blue-200 rounded-full overflow-hidden">
                    <div 
                      class="h-full bg-gradient-to-r from-blue-500 to-indigo-500 rounded-full transition-all duration-1000"
                      :style="{ width: `${lessonProgressPercentage}%` }"
                    ></div>
                  </div>
                </div>
              </div>
              
              <!-- Lesson Selected but Not Started Timer -->
              <div v-else-if="isLessonReadyToStart" class="flex items-center gap-3 px-4 py-1 bg-gradient-to-r from-purple-50 to-blue-50 border border-purple-200 rounded-lg shadow-sm">
                <div class="flex items-center gap-2">
                  <div class="relative">
                    <Icon name="PlayIcon" icon-class="w-5 h-5 text-purple-600" />
                    <div class="absolute -top-1 -right-1 w-2 h-2 bg-purple-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-lg font-bold text-purple-900">{{ Math.floor((selectedLesson.durationSec || 300) / 60) }}:{{ ((selectedLesson.durationSec || 300) % 60).toString().padStart(2, '0') }}</div>
                    <div class="text-xs text-purple-600">thời gian học</div>
                  </div>
                </div>
                <div class="flex-1">
                  <div class="flex items-center justify-between mb-1">
                    <span class="text-xs text-purple-700">Trạng thái</span>
                    <span class="text-xs font-medium text-purple-800">Sẵn sàng</span>
                  </div>
                  <div class="w-full h-2 bg-purple-200 rounded-full overflow-hidden">
                    <div class="h-full bg-gradient-to-r from-purple-400 to-blue-400 rounded-full w-0"></div>
                  </div>
                </div>
              </div>
              
              <!-- Exercise Timer (only show for exercises with time limit) -->
              <div v-if="selectedExercise && selectedExercise.timeLimitSec" class="flex items-center gap-3 px-4 py-1 bg-gradient-to-r from-orange-50 to-red-50 border border-orange-200 rounded-lg shadow-sm">
                <div class="flex items-center gap-2">
                  <div class="relative">
                    <Icon name="ClockIcon" icon-class="w-5 h-5 text-orange-600" />
                    <div class="absolute -top-1 -right-1 w-2 h-2 bg-red-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-lg font-bold text-orange-900">{{ formattedExerciseRemainingTime }}</div>
                    <div class="text-xs text-orange-600">thời gian làm bài</div>
                  </div>
                </div>
                <div class="flex-1">
                  <div class="flex items-center justify-between mb-1">
                    <span class="text-xs text-orange-700">Tiến độ thời gian</span>
                    <span class="text-xs font-medium text-orange-800">{{ Math.round(exerciseProgressPercentage) }}%</span>
                  </div>
                  <div class="w-full h-2 bg-orange-200 rounded-full overflow-hidden">
                    <div 
                      class="h-full bg-gradient-to-r from-orange-500 to-red-500 rounded-full transition-all duration-1000"
                      :style="{ width: `${exerciseProgressPercentage}%` }"
                    ></div>
                  </div>
                </div>
              </div>
              <!-- Start Lesson Button (only show for lessons not started) -->
              <button 
                v-if="selectedLesson && isLessonReadyToStart"
                @click="startLessonProgress(selectedLesson)"
                class="px-3 py-2 text-sm font-medium text-white rounded-lg transition-colors flex items-center bg-blue-600 hover:bg-blue-700"
              >
                <Icon name="PlayIcon" icon-class="w-4 h-4 mr-1" />
                Bắt đầu học
              </button>
              
              <!-- Complete Lesson Button (only show for lessons) -->
              <button 
                v-else-if="selectedLesson"
                @click="completeLesson"
                :disabled="!canCompleteLesson || isCompletingLesson"
                class="px-3 py-2 text-sm font-medium text-white rounded-lg transition-colors flex items-center"
                :class="canCompleteLesson 
                  ? 'bg-green-600 hover:bg-green-700' 
                  : 'bg-gray-400 cursor-not-allowed'"
              >
                <div v-if="isCompletingLesson" class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin mr-1"></div>
                <Icon v-else name="CheckIcon" icon-class="w-4 h-4 mr-1" />
                {{ isCompletingLesson ? 'Đang hoàn thành...' : 'Hoàn thành' }}
              </button>
              
              <!-- Start Exercise Button (only show for exercises not started) -->
              <button 
                v-if="selectedExercise && !isExerciseInProgress && !isExerciseCompleted"
                @click="startExercise"
                class="px-3 py-2 text-sm font-medium text-white rounded-lg transition-colors flex items-center bg-orange-600 hover:bg-orange-700"
              >
                <Icon name="PlayIcon" icon-class="w-4 h-4 mr-1" />
                Bắt đầu bài tập
              </button>
              
              <!-- Submit Exercise Button (only show when exercise is in progress) -->
              <button 
                v-else-if="selectedExercise && isExerciseInProgress && !isExerciseCompleted"
                @click="submitAllAnswers"
                :disabled="!canSubmitAllAnswers"
                class="px-3 py-2 text-sm font-medium text-white rounded-lg transition-colors flex items-center"
                :class="canSubmitAllAnswers 
                  ? 'bg-green-600 hover:bg-green-700' 
                  : 'bg-gray-400 cursor-not-allowed'"
              >
                <Icon name="CheckIcon" icon-class="w-4 h-4 mr-1" />
                Nộp bài
              </button>
              
              <!-- Exercise Completed Button -->
              <button 
                v-else-if="selectedExercise && isExerciseCompleted"
                disabled
                class="px-3 py-2 text-sm font-medium text-white rounded-lg transition-colors flex items-center bg-gray-400 cursor-not-allowed"
              >
                <Icon name="CheckIcon" icon-class="w-4 h-4 mr-1" />
                Đã nộp bài
              </button>
            </div>
          </div>
        </div>

                 <!-- Content Display -->
         <div class="flex-1 p-6 overflow-y-auto">
          <!-- Loading State -->
          <div v-if="isLoadingContent" class="flex items-center justify-center h-full">
            <div class="text-center">
              <div class="w-16 h-16 mx-auto mb-4 border-4 border-purple-200 border-t-purple-600 rounded-full animate-spin"></div>
              <h3 class="text-lg font-semibold text-gray-700 mb-2">Đang tải nội dung...</h3>
              <p class="text-gray-500">Vui lòng chờ trong giây lát</p>
            </div>
          </div>

          <!-- Lesson Content (Priority 1) -->
          <div v-else-if="selectedLesson" class="max-w-4xl mx-auto">
            <div class="bg-white rounded-xl shadow-sm overflow-hidden">
              <!-- Media Content Section -->
              <div class="space-y-4">
                <!-- Video Player (Priority 1) -->
                <div v-if="selectedLesson.videoUrl" class="aspect-video bg-gray-900 flex items-center justify-center rounded-lg overflow-hidden">
                  <video 
                    :src="selectedLesson.videoUrl" 
                    controls 
                    class="w-full h-full object-contain"
                    preload="metadata"
                  >
                    Trình duyệt của bạn không hỗ trợ video.
                  </video>
                </div>
                
                <!-- Image (Priority 2 - only if no video) -->
                <div v-else-if="selectedLesson.imageUrl" class="aspect-video bg-gray-900 flex items-center justify-center rounded-lg overflow-hidden">
                  <img 
                    :src="selectedLesson.imageUrl" 
                    :alt="selectedLesson.title"
                    class="w-full h-full object-contain"
                  />
                </div>
                
                <!-- Audio Player (Priority 3 - only if no video and no image) -->
                <div v-else-if="selectedLesson.audioUrl" class="bg-gradient-to-r from-purple-600 to-blue-600 p-6 rounded-lg">
                    <div class="flex items-center gap-4 mb-4">
                      <div class="w-12 h-12 bg-white bg-opacity-20 rounded-full flex items-center justify-center">
                        <Icon name="MusicalNoteIcon" icon-class="w-6 h-6 text-white" />
                      </div>
                      <div>
                        <h3 class="text-lg font-semibold text-white">Audio bài học</h3>
                        <p class="text-purple-200 text-sm">Nghe nội dung bài học</p>
                      </div>
                    </div>
                    <div class="bg-white bg-opacity-10 rounded-lg p-4">
                      <audio 
                      :src="selectedLesson.audioUrl" 
                        controls 
                        class="w-full"
                        preload="metadata"
                      >
                        Trình duyệt của bạn không hỗ trợ audio.
                      </audio>
                    </div>
                </div>
                
                <!-- Placeholder if no media content -->
                <div v-else class="aspect-video bg-gray-900 flex items-center justify-center rounded-lg">
                  <div class="text-center text-white">
                    <Icon name="PlayIcon" icon-class="w-16 h-16 mb-4" />
                    <h3 class="text-xl font-semibold mb-2">Bài học</h3>
                    <p class="text-gray-300">Nội dung bài học</p>
                  </div>
                </div>
              </div>

                              <!-- Lesson Details -->
                <div class="p-6">
                  <h2 class="text-2xl font-bold text-gray-900 mb-4">{{ selectedLesson.title }}</h2>
                  
                  <!-- Lesson Content -->
                <div class="prose max-w-none">
                  <div v-if="selectedLesson.content" class="mb-6">
                    <h4 class="font-semibold text-gray-900 mb-3">Nội dung bài học:</h4>
                    <div class="bg-gray-50 border-l-4 border-blue-400 p-4 rounded-r-lg">
                      <div class="text-gray-700 leading-relaxed whitespace-pre-wrap">
                        {{ selectedLesson.content }}
                      </div>
                    </div>
                  </div>
                  
                  <!-- Lesson Info -->
                  <div class="bg-blue-50 border-l-4 border-blue-400 p-4 mb-6 rounded-r-lg">
                    <div class="flex items-center gap-2 mb-3">
                      <Icon name="InformationCircleIcon" icon-class="w-5 h-5 text-blue-600" />
                      <h4 class="font-semibold text-blue-900">Thông tin bài học</h4>
                    </div>
                    
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
                      <div class="flex items-center gap-2">
                        <Icon name="HashtagIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">
                          <span class="font-medium">Thứ tự:</span> {{ selectedLesson.orderIndex }}
                        </span>
                      </div>
                      <div class="flex items-center gap-2">
                        <Icon name="BookOpenIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">
                          <span class="font-medium">Tiêu đề:</span> {{ selectedLesson.title }}
                        </span>
                      </div>
                      <div v-if="selectedLesson.durationSec" class="flex items-center gap-2">
                        <Icon name="ClockIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">
                          <span class="font-medium">Thời gian học:</span> {{ Math.floor(selectedLesson.durationSec / 60) }} phút {{ selectedLesson.durationSec % 60 }} giây
                        </span>
                      </div>
                      <div v-if="isLessonInProgress" class="flex items-center gap-2">
                        <Icon name="TimerIcon" icon-class="w-4 h-4 text-orange-600" />
                        <span class="text-orange-800">
                          <span class="font-medium">Đang học:</span> {{ formattedRemainingTime }} còn lại
                        </span>
                      </div>
                      <div v-if="selectedLesson.videoUrl" class="flex items-center gap-2">
                        <Icon name="VideoCameraIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">Có video bài học</span>
                      </div>
                      <div v-if="selectedLesson.audioUrl" class="flex items-center gap-2">
                        <Icon name="SpeakerWaveIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">Có audio bài học</span>
                      </div>
                      <div v-if="selectedLesson.imageUrl" class="flex items-center gap-2">
                        <Icon name="PhotoIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">Có hình ảnh minh họa</span>
                      </div>
                    </div>
                  </div>

                  <!-- Lesson Progress Status -->
                  <div v-if="lessonProgress" class="bg-gradient-to-r from-green-50 to-emerald-50 border-l-4 border-green-400 p-4 mb-6 rounded-r-lg">
                    <div class="flex items-center gap-2 mb-3">
                      <Icon name="ChartBarIcon" icon-class="w-5 h-5 text-green-600" />
                      <h4 class="font-semibold text-green-900">Trạng thái học tập</h4>
                    </div>
                    
                    <!-- Progress Status Badge -->
                    <div class="flex items-center gap-2 mb-3">
                      <span class="px-3 py-1 rounded-full text-sm font-medium"
                            :class="lessonProgress.status === 'COMPLETED' 
                              ? 'bg-green-100 text-green-800' 
                              : lessonProgress.status === 'IN_PROGRESS'
                                ? 'bg-blue-100 text-blue-800'
                                : 'bg-gray-100 text-gray-800'">
                        {{ lessonProgress.status === 'COMPLETED' ? 'Đã hoàn thành' : 
                           lessonProgress.status === 'IN_PROGRESS' ? 'Đang học' : 'Chưa bắt đầu' }}
                      </span>
                      <div v-if="isLessonInProgress && lessonProgress.status !== 'Completed'" class="flex items-center gap-1">
                        <div class="w-2 h-2 bg-orange-400 rounded-full animate-pulse"></div>
                        <span class="text-xs text-orange-600 font-medium">Đang học</span>
                      </div>
                    </div>
                    
                    <!-- Progress Details -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
                      <div v-if="lessonProgress.startedAt" class="flex items-center gap-2">
                        <Icon name="PlayIcon" icon-class="w-4 h-4 text-green-600" />
                        <span class="text-green-800">
                          <span class="font-medium">Bắt đầu:</span> {{ new Date(lessonProgress.startedAt).toLocaleString('vi-VN') }}
                        </span>
                      </div>
                      <div v-if="lessonProgress.lastAccessedAt" class="flex items-center gap-2">
                        <Icon name="ClockIcon" icon-class="w-4 h-4 text-green-600" />
                        <span class="text-green-800">
                          <span class="font-medium">Lần cuối:</span> {{ new Date(lessonProgress.lastAccessedAt).toLocaleString('vi-VN') }}
                        </span>
                      </div>
                      <div v-if="lessonProgress.completedAt" class="flex items-center gap-2">
                        <Icon name="CheckCircleIcon" icon-class="w-4 h-4 text-green-600" />
                        <span class="text-green-800">
                          <span class="font-medium">Hoàn thành:</span> {{ new Date(lessonProgress.completedAt).toLocaleString('vi-VN') }}
                        </span>
                      </div>
                      <div v-if="isLessonInProgress && lessonProgress.status !== 'Completed'" class="flex items-center gap-2">
                        <Icon name="TimerIcon" icon-class="w-4 h-4 text-blue-600" />
                        <span class="text-blue-800">
                          <span class="font-medium">Thời gian còn:</span> {{ formattedRemainingTime }}
                        </span>
                      </div>
                    </div>
                  </div>

                  <div class="bg-green-50 border-l-4 border-green-400 p-4">
                    <h4 class="font-semibold text-green-900 mb-2">Lưu ý quan trọng:</h4>
                    <p class="text-green-800">
                      Hãy đảm bảo bạn hiểu rõ nội dung trước khi chuyển sang bài tiếp theo.
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Exercise Content -->
          <div v-else-if="selectedExercise" class="max-w-4xl mx-auto">
            <div class="bg-white rounded-xl shadow-sm overflow-hidden">
              <div class="p-6">
                <h2 class="text-2xl font-bold text-gray-900 mb-4">{{ selectedExercise.title }}</h2>
                <div class="prose max-w-none">
                  <p class="text-gray-600 leading-relaxed mb-6">
                    {{ selectedExercise.description || 'Bài tập này sẽ giúp bạn củng cố kiến thức đã học.' }}
                  </p>
                  
                  <!-- Exercise Instructions -->
                  <div class="bg-orange-50 border-l-4 border-orange-400 p-4 mb-6">
                    <h4 class="font-semibold text-orange-900 mb-2">Hướng dẫn làm bài:</h4>
                    <ul class="text-orange-800 space-y-2">
                      <li>• Đọc kỹ câu hỏi</li>
                      <li>• Kiểm tra lại trước khi nộp</li>
                      <li v-if="selectedExercise.timeLimitSec">• Bài tập có giới hạn thời gian: {{ Math.floor(selectedExercise.timeLimitSec / 60) }} phút {{ selectedExercise.timeLimitSec % 60 }} giây</li>
                    </ul>
                  </div>

                  <!-- Exercise Information -->
                  <div class="bg-purple-50 border-l-4 border-purple-400 p-4 mb-6 rounded-r-lg">
                    <div class="flex items-center gap-2 mb-3">
                      <Icon name="InformationCircleIcon" icon-class="w-5 h-5 text-purple-600" />
                      <h4 class="font-semibold text-purple-900">Thông tin bài tập</h4>
                    </div>
                    
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">

                      <div class="flex items-center gap-2">
                        <Icon name="StarIcon" icon-class="w-4 h-4 text-purple-600" />
                        <span class="text-purple-800">
                          <span class="font-medium">Điểm tối đa:</span> {{ selectedExercise.maxScore }}
                        </span>
                      </div>
                      <div v-if="selectedExercise.timeLimitSec" class="flex items-center gap-2">
                        <Icon name="ClockIcon" icon-class="w-4 h-4 text-purple-600" />
                        <span class="text-purple-800">
                          <span class="font-medium">Thời gian:</span> {{ Math.floor(selectedExercise.timeLimitSec / 60) }} phút {{ selectedExercise.timeLimitSec % 60 }} giây
                        </span>
                      </div>
                      <div class="flex items-center gap-2">
                        <Icon name="QuestionMarkCircleIcon" icon-class="w-4 h-4 text-purple-600" />
                        <span class="text-purple-800">
                          <span class="font-medium">Số câu hỏi:</span> {{ exerciseQuestions.length }}
                        </span>
                      </div>
                      
                    </div>
                    
                    <!-- Timer status -->
                    <div v-if="selectedExercise.timeLimitSec" class="mt-3 p-2 rounded bg-purple-100">
                      <div class="flex items-center gap-2">
                        <div class="w-2 h-2 rounded-full"
                             :class="isExerciseInProgress ? 'bg-orange-400 animate-pulse' : isExerciseCompleted ? 'bg-red-500' : 'bg-gray-400'"></div>
                        <span class="text-xs font-medium text-purple-700">
                          {{ isExerciseInProgress ? 'Đang làm bài' : isExerciseCompleted ? 'Đã hết thời gian' : 'Sẵn sàng bắt đầu' }}
                        </span>
                      </div>
                    </div>
                  </div>

                  <!-- Loading State -->
                  <div v-if="selectedExercise && exerciseStates[selectedExercise.id] === 'loading'" class="flex items-center justify-center py-8">
                    <div class="text-center">
                      <div class="w-16 h-16 mx-auto mb-4 border-4 border-orange-200 border-t-orange-600 rounded-full animate-spin"></div>
                      <h3 class="text-lg font-semibold text-gray-700 mb-2">Đang tải bài tập...</h3>
                      <p class="text-gray-500">Vui lòng chờ trong giây lát</p>
                    </div>
                  </div>

                  <!-- Error State -->
                  <div v-else-if="selectedExercise && exerciseStates[selectedExercise.id] === 'error'" class="flex items-center justify-center py-8">
                    <div class="text-center">
                      <div class="w-16 h-16 mx-auto mb-4 bg-red-100 rounded-full flex items-center justify-center">
                        <Icon name="XMarkIcon" icon-class="w-8 h-8 text-red-600" />
                      </div>
                      <h3 class="text-lg font-semibold text-gray-700 mb-2">Lỗi tải bài tập</h3>
                      <p class="text-gray-500 mb-4">Không thể tải nội dung bài tập</p>
                      <button 
                        @click="selectExercise(selectedExercise)"
                        class="px-4 py-2 bg-orange-600 text-white rounded-lg hover:bg-orange-700 transition-colors"
                      >
                        Thử lại
                      </button>
                    </div>
                  </div>

                  <!-- Exercise Ready to Start -->
                  <div v-else-if="selectedExercise && exerciseStates[selectedExercise.id] === 'loaded' && exerciseQuestions.length > 0 && !isExerciseInProgress && !isExerciseCompleted" class="space-y-6">
                    <div class="bg-orange-50 border-l-4 border-orange-400 p-6 rounded-r-lg">
                      <div class="flex items-center gap-3 mb-4">
                        <div class="w-12 h-12 bg-orange-100 rounded-full flex items-center justify-center">
                          <Icon name="PlayIcon" icon-class="w-6 h-6 text-orange-600" />
                        </div>
                        <div>
                          <h4 class="text-lg font-semibold text-orange-900">Sẵn sàng bắt đầu bài tập</h4>
                          <p class="text-orange-700">Bài tập đã được tải và sẵn sàng để bắt đầu</p>
                        </div>
                      </div>
                      
                      <div class="bg-white bg-opacity-50 p-4 rounded-lg">
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm">
                          <div class="flex items-center gap-2">
                            <Icon name="QuestionMarkCircleIcon" icon-class="w-4 h-4 text-orange-600" />
                            <span class="text-orange-800">
                              <span class="font-medium">Số câu hỏi:</span> {{ exerciseQuestions.length }}
                            </span>
                          </div>
                          <div v-if="selectedExercise.timeLimitSec" class="flex items-center gap-2">
                            <Icon name="ClockIcon" icon-class="w-4 h-4 text-orange-600" />
                            <span class="text-orange-800">
                              <span class="font-medium">Thời gian:</span> {{ Math.floor(selectedExercise.timeLimitSec / 60) }} phút {{ selectedExercise.timeLimitSec % 60 }} giây
                            </span>
                          </div>
                          <div v-else class="flex items-center gap-2">
                            <Icon name="ClockIcon" icon-class="w-4 h-4 text-orange-600" />
                            <span class="text-orange-800">
                              <span class="font-medium">Thời gian:</span> Không giới hạn
                            </span>
                          </div>
                          <div class="flex items-center gap-2">
                            <Icon name="StarIcon" icon-class="w-4 h-4 text-orange-600" />
                            <span class="text-orange-800">
                              <span class="font-medium">Điểm tối đa:</span> {{ selectedExercise.maxScore }}
                            </span>
                          </div>
                        </div>
                      </div>
                      
                      <div class="mt-4 p-3 bg-orange-100 rounded-lg">
                        <p class="text-orange-800 text-sm">
                          💡 <strong>Lưu ý:</strong> Nhấn nút "Bắt đầu bài tập" ở phía trên để bắt đầu làm bài. 
                          {{ selectedExercise.timeLimitSec ? 'Thời gian sẽ bắt đầu đếm ngược ngay khi bạn bắt đầu.' : 'Bạn có thể làm bài mà không bị giới hạn thời gian.' }}
                        </p>
                      </div>
                    </div>
                  </div>

                  <!-- Exercise Questions (only show when exercise is in progress) -->
                  <div v-else-if="selectedExercise && exerciseStates[selectedExercise.id] === 'loaded' && exerciseQuestions.length > 0 && isExerciseInProgress" class="space-y-6">
                    <!-- Timer Notice (for exercises with time limit) -->
                    <div v-if="selectedExercise.timeLimitSec && !isExerciseInProgress" class="bg-orange-50 border-l-4 border-orange-400 p-4 mb-6">
                      <div class="flex items-center gap-2 mb-2">
                        <Icon name="ClockIcon" icon-class="w-5 h-5 text-orange-600" />
                        <h4 class="font-semibold text-orange-900">Bài tập có giới hạn thời gian</h4>
                      </div>
                      <p class="text-orange-800 mb-3">
                        Bài tập này có thời gian làm bài {{ Math.floor(selectedExercise.timeLimitSec / 60) }} phút. 
                        Bạn cần bấm nút <strong>"Bắt đầu"</strong> ở phần timer phía trên để bắt đầu làm bài.
                      </p>
                      <p class="text-orange-700 text-sm">
                        💡 Khi timer bắt đầu, bạn sẽ có thể chọn đáp án và nộp bài.
                      </p>
                    </div>
                    
                    <div 
                      v-for="(question, questionIndex) in exerciseQuestions" 
                      :key="question.id"
                      class="bg-white border border-gray-200 rounded-lg p-6 shadow-sm"
                    >
                      <!-- Question Header -->
                      <div class="flex items-center justify-between mb-4">
                        <div class="flex items-center gap-3">
                          <span class="bg-orange-100 text-orange-700 px-3 py-1 rounded-full text-sm font-medium">
                            Câu {{ questionIndex + 1 }}
                          </span>
                          <span class="text-sm text-gray-500">
                            {{ question.questionType }}
                          </span>
                        </div>
                        <div class="flex items-center gap-2">
                          <span class="text-sm text-gray-500">
                            {{ question.scoreWeight }} điểm
                          </span>
                          <span v-if="question.submitted" class="text-green-600 text-sm">
                            <Icon name="CheckIcon" icon-class="w-4 h-4" />
                          </span>
                        </div>
                      </div>
                      
                      <!-- Question Content -->
                      <div class="mb-4">
                        <h5 class="font-medium text-gray-900 mb-3 text-lg">{{ question.questionText }}</h5>
                        <div v-if="question.mediaUrl" class="mb-3">
                          <img 
                            :src="question.mediaUrl" 
                            :alt="question.questionText"
                            class="max-w-full h-auto rounded-lg border border-gray-200"
                          />
                        </div>
                      </div>
                      
                      <!-- SINGLE_CHOICE / TRUE_FALSE -->
                      <div v-if="(question.questionType === 'SINGLE_CHOICE' || question.questionType === 'TRUE_FALSE') && exerciseAnswers[question.id] && exerciseAnswers[question.id].length > 0" class="space-y-3">
                        <div 
                          v-for="(answer, answerIndex) in exerciseAnswers[question.id]" 
                          :key="answer.id"
                          class="flex items-center gap-3 p-3 border border-gray-200 rounded-lg transition-colors"
                          :class="[
                            question.selectedAnswer === answer.id 
                            ? 'border-orange-500 bg-orange-50' 
                              : 'hover:border-gray-300 hover:bg-gray-50',
                            !isExerciseInProgress 
                              ? 'opacity-50 cursor-not-allowed' 
                              : 'cursor-pointer'
                          ]"
                          @click="isExerciseInProgress ? selectAnswer(question.id, answer.id) : null"
                        >
                          <div class="w-8 h-8 border-2 rounded-full flex items-center justify-center font-medium text-sm"
                               :class="question.selectedAnswer === answer.id 
                                 ? 'border-orange-500 bg-orange-500 text-white' 
                                 : 'border-gray-300 text-gray-600'">
                            {{ answer.id }}
                          </div>
                          <span class="text-sm text-gray-700 flex-1">{{ answer.answerText }}</span>
                        </div>
                        
                        <!-- Answer Selection Status -->
                        <div v-if="!question.submitted" class="mt-4 flex justify-end">
                          <div class="flex items-center gap-2 text-sm"
                               :class="question.selectedAnswer ? 'text-green-600' : 'text-gray-500'">
                            <Icon :name="question.selectedAnswer ? 'CheckIcon' : 'ClockIcon'" icon-class="w-4 h-4" />
                            <span>{{ question.selectedAnswer ? 'Đã chọn đáp án' : 'Chưa chọn đáp án' }}</span>
                          </div>
                        </div>
                      </div>

                      <!-- MULTI_CHOICE -->
                      <div v-else-if="question.questionType === 'MULTI_CHOICE' && exerciseAnswers[question.id] && exerciseAnswers[question.id].length > 0" class="space-y-3">
                        <div 
                          v-for="(answer, answerIndex) in exerciseAnswers[question.id]" 
                          :key="answer.id"
                          class="flex items-center gap-3 p-3 border border-gray-200 rounded-lg transition-colors"
                          :class="[
                            (question.selectedAnswers || []).includes(answer.id)
                            ? 'border-orange-500 bg-orange-50' 
                            : 'hover:border-gray-300 hover:bg-gray-50',
                            !isExerciseInProgress 
                              ? 'opacity-50 cursor-not-allowed' 
                              : 'cursor-pointer'
                          ]"
                          @click="isExerciseInProgress ? toggleMultiAnswer(question, answer.id) : null"
                        >
                          <div class="w-5 h-5 border-2 rounded flex items-center justify-center"
                               :class="(question.selectedAnswers || []).includes(answer.id) ? 'border-orange-500 bg-orange-500' : 'border-gray-300'">
                            <Icon v-if="(question.selectedAnswers || []).includes(answer.id)" name="CheckIcon" icon-class="w-3 h-3 text-white" />
                          </div>
                          <div class="w-8 h-8 border-2 rounded-full flex items-center justify-center text-xs"
                               :class="(question.selectedAnswers || []).includes(answer.id) ? 'border-orange-500 bg-orange-500 text-white' : 'border-gray-300 text-gray-600'">
                            {{ answer.id }}
                          </div>
                          <span class="text-sm text-gray-700 flex-1">{{ answer.answerText }}</span>
                        </div>
                      </div>

                      <!-- FILL_IN_BLANK -->
                      <div v-else-if="question.questionType === 'FILL_IN_BLANK'" class="space-y-3">
                        <input
                          type="text"
                          class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-orange-500 text-sm"
                          :disabled="!isExerciseInProgress"
                          v-model="question.fillAnswerText"
                          placeholder="Nhập câu trả lời..."
                        />
                        <div class="flex justify-end text-xs" :class="(question.fillAnswerText && question.fillAnswerText.trim()) ? 'text-green-600' : 'text-gray-500'">
                          <Icon :name="(question.fillAnswerText && question.fillAnswerText.trim()) ? 'CheckIcon' : 'ClockIcon'" icon-class="w-4 h-4 mr-1" />
                          <span>{{ (question.fillAnswerText && question.fillAnswerText.trim()) ? 'Đã nhập câu trả lời' : 'Chưa nhập câu trả lời' }}</span>
                        </div>
                      </div>

                      <!-- SENTENCE_REORDER -->
                      <div v-else-if="question.questionType === 'SENTENCE_REORDER'" class="space-y-2">
                        <div class="text-xs text-gray-500">Kéo thả để sắp xếp đúng thứ tự (tạm thời click để đảo vị trí)</div>
                        <div class="flex flex-wrap gap-2">
                          <button
                            v-for="part in (exerciseAnswers[question.id] || [])"
                            :key="part.key"
                            type="button"
                            class="px-2 py-1 text-xs border border-gray-300 rounded bg-gray-50 hover:bg-gray-100"
                            :disabled="!isExerciseInProgress"
                            @click="isExerciseInProgress ? cycleReorder(question, part.key) : null"
                          >
                            {{ part.text }}
                          </button>
                        </div>
                      </div>

                      <!-- OPEN_ENDED -->
                      <div v-else-if="question.questionType === 'OPEN_ENDED'" class="space-y-3">
                        <textarea
                          rows="4"
                          class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-orange-500 text-sm"
                          :disabled="!isExerciseInProgress"
                          v-model="question.longText"
                          placeholder="Nhập câu trả lời tự luận..."
                        ></textarea>
                      </div>
                      
                      <!-- Result Display -->
                      <div v-if="question.submitted" class="mt-4 p-4 rounded-lg"
                           :class="question.isCorrect ? 'bg-green-50 border border-green-200' : 'bg-red-50 border border-red-200'">
                        <div class="flex items-center gap-2 mb-3">
                          <Icon 
                            :name="question.isCorrect ? 'CheckIcon' : 'XMarkIcon'" 
                            :icon-class="question.isCorrect ? 'w-5 h-5 text-green-600' : 'w-5 h-5 text-red-600'" 
                          />
                          <span :class="question.isCorrect ? 'text-green-800 font-semibold text-lg' : 'text-red-800 font-semibold text-lg'">
                            {{ question.isCorrect ? 'Chính xác!' : 'Sai rồi!' }}
                          </span>
                        </div>
                        
                        <!-- Show correct answer -->
                        <div class="mb-3">
                          <template v-if="question.questionType === 'FILL_IN_BLANK'">
                            <div class="text-sm">
                              <span class="font-medium text-gray-700">Bạn đã nhập: </span>
                              <span :class="question.isCorrect ? 'text-green-700 font-semibold' : 'text-red-700 font-semibold'">{{ String(question.fillAnswerText || '').trim() || '—' }}</span>
                            </div>
                            <div class="text-sm mt-1">
                              <span class="font-medium text-gray-700">Đáp án đúng: </span>
                              <span class="text-green-700 font-semibold">{{ (exerciseAnswers[question.id] || []).find(a => a.correct)?.answerText || '—' }}</span>
                            </div>
                          </template>
                          <template v-else-if="question.questionType === 'MULTI_CHOICE'">
                            <div class="text-sm">
                              <span class="font-medium text-gray-700">Bạn chọn: </span>
                              <span :class="question.isCorrect ? 'text-green-700 font-semibold' : 'text-red-700 font-semibold'">{{ (question.selectedAnswers || []).join(', ') || '—' }}</span>
                            </div>
                            <div class="text-sm mt-1">
                              <span class="font-medium text-gray-700">Đáp án đúng: </span>
                              <span class="text-green-700 font-semibold">{{ (question.correctOptions || []).join(', ') || '—' }}</span>
                            </div>
                          </template>
                          <template v-else>
                            <span class="text-sm font-medium text-gray-700">Đáp án đúng: </span>
                            <span class="text-sm font-semibold text-green-700">{{ question.correctOption }}. {{ getCorrectAnswerText(question) }}</span>
                          </template>
                        </div>

                        <!-- Show question attempt feedback if available -->
                        <div v-if="questionAttempts[question.id]?.data?.feedbackText" class="bg-purple-50 p-3 rounded-lg mt-3">
                          <div class="flex items-start gap-2">
                            <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4 text-purple-600 mt-0.5 flex-shrink-0" />
                            <div>
                              <span class="text-sm font-medium text-purple-800">Nhận xét:</span>
                              <p class="text-sm text-purple-700 mt-1">{{ questionAttempts[question.id].data.feedbackText }}</p>
                            </div>
                          </div>
                        </div>
            </div>
          </div>
                    </div>
                    
                  <!-- Exercise Completed -->
                  <div v-else-if="selectedExercise && isExerciseCompleted" class="space-y-6">
                    <div class="bg-green-50 border-l-4 border-green-400 p-6 rounded-r-lg">
                      <div class="flex items-center gap-3 mb-4">
                        <div class="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center">
                          <Icon name="CheckIcon" icon-class="w-6 h-6 text-green-600" />
                        </div>
                        <div>
                          <h4 class="text-lg font-semibold text-green-900">Bài tập đã hoàn thành</h4>
                          <p class="text-green-700">Bạn đã nộp bài tập thành công</p>
                        </div>
                      </div>
                      
                      <!-- Exercise Result Summary -->
                      <div v-if="currentExerciseResult" class="bg-white bg-opacity-50 p-4 rounded-lg mb-4">
                        <div class="flex items-center gap-2 mb-3">
                          <Icon name="TrophyIcon" icon-class="w-5 h-5 text-yellow-600" />
                          <h5 class="font-semibold text-green-900">Kết quả bài tập</h5>
                        </div>
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
                          <div class="flex items-center gap-2">
                            <Icon name="StarIcon" icon-class="w-4 h-4 text-green-600" />
                            <span class="text-green-800">
                              <span class="font-medium">Điểm số:</span> {{ Math.round(currentExerciseResult.score || 0) }}%
                            </span>
                          </div>
                          <div class="flex items-center gap-2">
                            <Icon name="ArrowPathIcon" icon-class="w-4 h-4 text-green-600" />
                            <span class="text-green-800">
                              <span class="font-medium">Số lần thử:</span> {{ currentExerciseResult.attemptsCount || exerciseAttemptsCount }}
                            </span>
                          </div>
                        </div>
                        
                        <!-- Feedback Text -->
                        <div v-if="currentExerciseResult.feedBackText" class="mt-3 p-3 bg-blue-50 rounded-lg">
                          <div class="flex items-start gap-2">
                            <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" />
                            <div>
                              <span class="text-sm font-medium text-blue-800">Nhận xét:</span>
                              <p class="text-sm text-blue-700 mt-1">{{ currentExerciseResult.feedBackText }}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    
                      <div class="bg-white bg-opacity-50 p-4 rounded-lg">
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 text-sm">
                          <div class="flex items-center gap-2">
                            <Icon name="QuestionMarkCircleIcon" icon-class="w-4 h-4 text-green-600" />
                            <span class="text-green-800">
                              <span class="font-medium">Tổng câu hỏi:</span> {{ exerciseQuestions.length }}
                            </span>
                      </div>
                          <div class="flex items-center gap-2">
                            <Icon name="CheckIcon" icon-class="w-4 h-4 text-green-600" />
                            <span class="text-green-800">
                              <span class="font-medium">Câu đúng:</span> {{ exerciseQuestions.filter(q => q.submitted && q.isCorrect).length }}
                            </span>
                      </div>
                          <div class="flex items-center gap-2">
                            <Icon name="XMarkIcon" icon-class="w-4 h-4 text-red-600" />
                            <span class="text-red-800">
                              <span class="font-medium">Câu sai:</span> {{ exerciseQuestions.filter(q => q.submitted && !q.isCorrect).length }}
                            </span>
                      </div>
                          <div class="flex items-center gap-2">
                            <Icon name="StarIcon" icon-class="w-4 h-4 text-green-600" />
                            <span class="text-green-800">
                              <span class="font-medium">Điểm số:</span> {{ Math.round((exerciseQuestions.filter(q => q.submitted && q.isCorrect).length / exerciseQuestions.length) * 100) }}%
                            </span>
                      </div>
                    </div>
                  </div>
                  </div>

                    <!-- Show all questions with results -->
                    <div class="space-y-4">
                      <h4 class="text-lg font-semibold text-gray-900">Kết quả chi tiết:</h4>
                      <div 
                        v-for="(question, questionIndex) in exerciseQuestions" 
                        :key="question.id"
                        class="bg-white border border-gray-200 rounded-lg p-4"
                      >
                        <div class="flex items-center justify-between mb-3">
                          <span class="bg-gray-100 text-gray-700 px-3 py-1 rounded-full text-sm font-medium">
                            Câu {{ questionIndex + 1 }}
                          </span>
                          <div class="flex items-center gap-2">
                            <Icon 
                              :name="question.isCorrect ? 'CheckIcon' : 'XMarkIcon'" 
                              :icon-class="question.isCorrect ? 'w-5 h-5 text-green-600' : 'w-5 h-5 text-red-600'" 
                            />
                            <span :class="question.isCorrect ? 'text-green-600 font-medium' : 'text-red-600 font-medium'">
                              {{ question.isCorrect ? 'Đúng' : 'Sai' }}
                            </span>
                          </div>
                        </div>
                        
                        <h5 class="font-medium text-gray-900 mb-2">{{ question.questionText }}</h5>
                        
                        <div class="mb-3">
                          <template v-if="question.questionType === 'FILL_IN_BLANK'">
                            <div class="text-sm">
                              <span class="font-medium text-gray-700">Bạn đã nhập: </span>
                              <span :class="question.isCorrect ? 'text-green-700 font-semibold' : 'text-red-700 font-semibold'">{{ String(question.fillAnswerText || '').trim() || '—' }}</span>
                            </div>
                            <div class="text-sm mt-1">
                              <span class="font-medium text-gray-700">Đáp án đúng: </span>
                              <span class="text-green-700 font-semibold">{{ (exerciseAnswers[question.id] || []).find(a => a.correct)?.answerText || '—' }}</span>
                            </div>
                          </template>
                          <template v-else-if="question.questionType === 'MULTI_CHOICE'">
                            <div class="text-sm">
                              <span class="font-medium text-gray-700">Bạn chọn: </span>
                              <span :class="question.isCorrect ? 'text-green-700 font-semibold' : 'text-red-700 font-semibold'">{{ (question.selectedAnswers || []).join(', ') || '—' }}</span>
                            </div>
                            <div class="text-sm mt-1">
                              <span class="font-medium text-gray-700">Đáp án đúng: </span>
                              <span class="text-green-700 font-semibold">{{ (question.correctOptions || []).join(', ') || '—' }}</span>
                            </div>
                          </template>
                          <template v-else>
                            <span class="text-sm font-medium text-gray-700">Đáp án của bạn: </span>
                            <span class="text-sm font-semibold" :class="question.isCorrect ? 'text-green-700' : 'text-red-700'">
                              {{ question.selectedAnswer }}. {{ getCorrectAnswerText(question) }}
                            </span>
                          </template>
                        </div>
                        
                        <div v-if="question.explanation" class="bg-blue-50 p-3 rounded-lg">
                          <div class="flex items-start gap-2">
                            <Icon name="LightBulbIcon" icon-class="w-4 h-4 text-blue-600 mt-0.5 flex-shrink-0" />
                            <div>
                              <span class="text-sm font-medium text-blue-800">Giải thích:</span>
                              <p class="text-sm text-blue-700 mt-1">{{ question.explanation }}</p>
                            </div>
                          </div>
                        </div>
                        
                        <!-- Show question attempt feedback if available -->
                        <div v-if="questionAttempts[question.id]?.data?.feedbackText" class="bg-purple-50 p-3 rounded-lg mt-3">
                          <div class="flex items-start gap-2">
                            <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4 text-purple-600 mt-0.5 flex-shrink-0" />
                            <div>
                              <span class="text-sm font-medium text-purple-800">Nhận xét:</span>
                              <p class="text-sm text-purple-700 mt-1">{{ questionAttempts[question.id].data.feedbackText }}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>

                  <!-- No Questions Message -->
                  <div v-else class="bg-gray-50 rounded-lg p-6 text-center">
                    <Icon name="AcademicCapIcon" icon-class="w-16 h-16 text-gray-400 mx-auto mb-4" />
                    <h3 class="text-lg font-semibold text-gray-700 mb-2">Chưa có câu hỏi</h3>
                    <p class="text-gray-500">Bài tập này chưa có câu hỏi nào</p>
                  </div>
                </div>
              </div>
            </div>
          </div>


          <!-- Default State -->
          <div v-else class="flex items-center justify-center h-full">
            <div class="text-center max-w-2xl mx-auto">
              <Icon name="BookOpenIcon" icon-class="w-24 h-24 text-gray-300 mx-auto mb-6" />
              <h3 class="text-xl font-semibold text-gray-700 mb-2">Chào mừng đến với khóa học</h3>
              <p class="text-gray-500 mb-6">{{ course?.title || 'Khóa học' }}</p>
              
              <!-- Course Overview Stats -->
              <div v-if="getCurrentLessons().length > 0" class="bg-white rounded-xl shadow-sm p-6 mb-6">
                <h4 class="text-lg font-semibold text-gray-800 mb-4">
                  {{ sectionId ? 'Tổng quan phần học' : 'Tổng quan khóa học' }}
                </h4>
                <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-4">
                  <div class="text-center p-3 bg-blue-50 rounded-lg">
                    <div class="text-2xl font-bold text-blue-600">{{ sectionId ? 1 : courseSections.length }}</div>
                    <div class="text-sm text-blue-700">{{ sectionId ? 'Phần học hiện tại' : 'Phần học' }}</div>
                  </div>
                  <div class="text-center p-3 bg-purple-50 rounded-lg">
                    <div class="text-2xl font-bold text-purple-600">{{ getCurrentLessons().length }}</div>
                    <div class="text-sm text-purple-700">Bài học</div>
                  </div>
                  <div class="text-center p-3 bg-green-50 rounded-lg">
                    <div class="text-2xl font-bold text-green-600">{{ getCurrentLessons().filter(l => l.completed || isLessonCompletedById(l.id)).length }}</div>
                    <div class="text-sm text-green-700">Đã hoàn thành</div>
                  </div>
                  <div class="text-center p-3 bg-orange-50 rounded-lg">
                    <div class="text-2xl font-bold text-orange-600">{{ exercises.length }}</div>
                    <div class="text-sm text-orange-700">Bài tập</div>
                  </div>
                </div>
                
                <!-- Overall Progress -->
                <div class="mb-4">
                  <div class="flex justify-between items-center mb-2">
                    <span class="text-sm font-medium text-gray-700">
                      {{ sectionId ? 'Tiến độ phần học' : 'Tiến độ tổng thể' }}
                    </span>
                    <span class="text-sm font-bold text-gray-900">{{ Math.round(learningProgress) }}%</span>
                  </div>
                  <div class="w-full bg-gray-200 rounded-full h-3">
                    <div 
                      class="bg-gradient-to-r from-purple-500 to-blue-500 h-3 rounded-full transition-all duration-500"
                      :style="{ width: `${learningProgress}%` }"
                    ></div>
                  </div>
                </div>
              </div>
              
              <div class="space-y-3">
              <button 
                @click="startFirstLesson"
                class="px-6 py-3 bg-purple-600 text-white rounded-lg hover:bg-purple-700 transition-colors font-medium"
              >
                {{ sectionId ? 'Bắt đầu phần học này' : 'Bắt đầu bài học đầu tiên' }}
              </button>
                <p class="text-sm text-gray-500">Hoặc chọn một bài học cụ thể từ danh sách bên trái</p>
              </div>
            </div>
          </div>
        </div>
      </div>

              <!-- Right Sidebar - Chatbot -->
        <div v-show="showRightChat" class="w-80 bg-white shadow-lg border-l border-gray-200 flex flex-col right-sidebar overflow-hidden">
        <!-- Chatbot Header -->
        <div class="p-4 border-b border-gray-200 bg-gradient-to-r from-blue-600 to-purple-600 text-white">
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3 flex-1 min-w-0">
              <div class="w-8 h-8 bg-white bg-opacity-20 rounded-full flex items-center justify-center">
                <Icon name="ChatBubbleOvalLeftEllipsisIcon" icon-class="w-4 h-4" />
              </div>
              <div class="flex-1 min-w-0">
                <h3 class="font-semibold text-sm truncate">AI Trợ lý học tập</h3>
                <p class="text-xs text-blue-200 truncate">Sẵn sàng hỗ trợ bạn</p>
              </div>
            </div>
            <div class="flex items-center gap-2">
              <button
                @click="clearChat"
                :disabled="isSendingMessage"
                class="p-2 hover:bg-white hover:bg-opacity-20 rounded-full transition-colors disabled:opacity-50"
                title="Xóa lịch sử chat"
              >
                <Icon name="TrashIcon" icon-class="w-4 h-4" />
              </button>
              <button @click="showRightChat = false" class="text-white hover:text-blue-200 transition-colors p-1 rounded" title="Thu nhỏ Chat AI">
                <Icon name="MiniSizeIcon" icon-class="w-4 h-4" />
              </button>
            </div>
          </div>
        </div>

                 <!-- Chat Messages -->
         <div class="flex-1 overflow-y-auto p-4 pb-8 space-y-4" ref="chatContainer">
          <!-- Dynamic Messages -->
          <div v-for="message in chatMessages" :key="message.id" class="space-y-4">
            <!-- AI Message -->
            <div v-if="message.type === 'ai'" class="flex items-start gap-3">
              <div class="w-8 h-8 rounded-full flex-shrink-0 overflow-hidden border border-gray-200 bg-white">
                <img :src="aiAvatar || defaultAiAvatar" alt="AI" class="w-full h-full object-cover" @error="$event.target.src = defaultAiAvatar" />
              </div>
              <div class="bg-blue-50 rounded-lg p-3 max-w-64" :class="message.error ? 'border border-red-200' : ''">
                <div class="text-sm text-gray-800 whitespace-pre-wrap" v-html="formatMessage(message.content)"></div>
              </div>
            </div>
            
            <!-- User Message -->
            <div v-else class="flex items-start gap-3 justify-end">
              <div class="bg-purple-600 rounded-lg p-3 max-w-64">
                <p class="text-sm text-white whitespace-pre-wrap">{{ message.content }}</p>
              </div>
              <div class="w-8 h-8 bg-purple-100 rounded-full flex items-center justify-center flex-shrink-0 overflow-hidden">
                <img 
                  :src="userProfile.avatar" 
                  :alt="userProfile.name"
                  class="w-full h-full object-cover"
                  @error="$event.target.style.display='none'"
                />
                <Icon 
                  v-if="!userProfile.avatar" 
                  name="UserIcon" 
                  icon-class="w-4 h-4 text-purple-600" 
                />
              </div>
            </div>
          </div>
          
          <!-- Typing indicator -->
          <div v-if="isTyping" class="flex items-start gap-3">
            <div class="w-8 h-8 rounded-full flex-shrink-0 overflow-hidden border border-gray-200 bg-white">
              <img :src="aiAvatar || defaultAiAvatar" alt="AI" class="w-full h-full object-cover" @error="$event.target.src = defaultAiAvatar" />
            </div>
            <div class="bg-blue-50 rounded-lg p-3 max-w-64">
              <div class="flex items-center space-x-1">
                <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse"></div>
                <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse" style="animation-delay: 0.2s"></div>
                <div class="w-2 h-2 bg-blue-400 rounded-full animate-pulse" style="animation-delay: 0.4s"></div>
              </div>
            </div>
          </div>
        </div>

        <!-- Chat Input -->
        <div class="p-3 border-t border-gray-200">
          <div class="flex gap-2">
            <input
              v-model="chatMessage"
              @keyup.enter="sendMessage"
              type="text"
              :placeholder="getChatPlaceholder()"
              :disabled="isSendingMessage"
              class="flex-1 px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-purple-500 focus:border-transparent text-sm disabled:bg-gray-100 disabled:cursor-not-allowed"
            />
            <button
              @click="sendMessage"
              :disabled="!chatMessage.trim() || isSendingMessage"
              class="px-3 py-2 bg-purple-600 text-white rounded-lg hover:bg-purple-700 disabled:bg-gray-300 disabled:cursor-not-allowed transition-colors flex items-center"
            >
              <div v-if="isSendingMessage" class="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin mr-1"></div>
              <Icon v-else name="PaperAirplaneIcon" icon-class="w-4 h-4" />
            </button>
          </div>
          <!-- Quick action buttons -->
          <div class="flex flex-wrap gap-1 mt-2">
            <button 
              v-if="selectedLesson"
              @click="chatMessage = 'Giải thích chi tiết nội dung bài học này'"
              :disabled="isSendingMessage"
              class="px-2 py-1 text-xs bg-blue-100 hover:bg-blue-200 rounded text-blue-700 disabled:opacity-50"
            >
              Giải thích bài học
            </button>
            <button 
              v-if="selectedExercise"
              @click="chatMessage = 'Giải thích đáp án và cách làm bài tập này'"
              :disabled="isSendingMessage"
              class="px-2 py-1 text-xs bg-orange-100 hover:bg-orange-200 rounded text-orange-700 disabled:opacity-50"
            >
              Giải thích bài tập
            </button>
            <button 
              @click="chatMessage = 'Tóm tắt nội dung đã học'"
              :disabled="isSendingMessage"
              class="px-2 py-1 text-xs bg-green-100 hover:bg-green-200 rounded text-green-700 disabled:opacity-50"
            >
              Tóm tắt
            </button>
            <button 
              @click="chatMessage = 'Đưa ra gợi ý học tập tiếp theo'"
              :disabled="isSendingMessage"
              class="px-2 py-1 text-xs bg-purple-100 hover:bg-purple-200 rounded text-purple-700 disabled:opacity-50"
            >
              Gợi ý học tập
            </button>
          </div>
        </div>
      </div>
    </main>
    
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
import { ref, computed, onMounted, onUnmounted, watch, nextTick } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import aiDefault from '../assets/fluently.png'
import { useNotificationStore } from '../stores/notifications'
import { useUserStore } from '../stores/userStore'
import AppFooter from '../components/AppFooter.vue'
import NotificationToast from '../components/NotificationToast.vue'
import DashboardHeader from '../components/dashboard/DashboardHeader.vue'
import Icon from '../components/icons/Icon.vue'
import { removeToken } from '../stores/localStorage'
import { getCourseById, getCourseSectionsByCourseId, getLessonsBySectionId, getExercisesByLessonId, getExerciseQuestions, getExerciseAnswers, createLessonProgress, completeLessonProgress, getLessonProgressStatus, createUserExerciseAttempt, updateUserExerciseAttempt, createUserExerciseResult, updateUserExerciseResult, createUserQuestionAttempt, updateUserQuestionAttempt } from '../services/courseService'
import { chatWithAIForCourse, resetCourseConversation, getCourseConversationId } from '../services/aiAssistantService'

const router = useRouter()
const route = useRoute()
const notificationStore = useNotificationStore()
const aiAvatar = ref('')
const defaultAiAvatar = aiDefault

// Sidebar visibility controls
const showLeftSidebar = ref(true)
const showRightChat = ref(true)
const userStore = useUserStore()

// Helper function to safely access localStorage
const safeLocalStorage = {
  getItem: (key) => {
    if (typeof window === 'undefined' || !window.localStorage) {
      return null
    }
    try {
      return localStorage.getItem(key)
    } catch (error) {
      return null
    }
  },
  setItem: (key, value) => {
    if (typeof window === 'undefined' || !window.localStorage) {
      return false
    }
    try {
      localStorage.setItem(key, value)
      return true
    } catch (error) {
      return false
    }
  },
  removeItem: (key) => {
    if (typeof window === 'undefined' || !window.localStorage) {
      return false
    }
    try {
      localStorage.removeItem(key)
      return true
    } catch (error) {
      return false
    }
  }
}

// Course data
const course = ref(null)
const courseSections = ref([])
const lessons = ref(JSON.parse(safeLocalStorage.getItem('courseLearning_lessons') || '[]'))
const exercises = ref([]) // Initialize empty, will be loaded during restore
const exerciseQuestions = ref([])
const exerciseAnswers = ref({})
const isLoadingContent = ref(false)
const isLoadingLessons = ref(false)
const isLoadingExercises = ref(false)
const isLoadingExerciseDetails = ref(false)

// UI State
const selectedLesson = ref(null)
const selectedExercise = ref(null)
const expandedLessons = ref(JSON.parse(safeLocalStorage.getItem('courseLearning_expandedLessons') || '[]'))
const exerciseStates = ref(JSON.parse(safeLocalStorage.getItem('courseLearning_exerciseStates') || '{}')) // Track exercise states: 'loading', 'loaded', 'error'

// Lesson Progress State
const lessonProgress = ref(null)
const lessonTimer = ref(null)
const lessonStartTime = ref(null)
const lessonDuration = ref(0) // in seconds
const remainingTime = ref(0) // in seconds
const isLessonInProgress = ref(false)
const canCompleteLesson = ref(false)
const isCompletingLesson = ref(false)

// Exercise Timer State
const exerciseTimer = ref(null)
const exerciseStartTime = ref(null)
const exerciseDuration = ref(0) // in seconds
const exerciseRemainingTime = ref(0) // in seconds
const isExerciseInProgress = ref(false)
const isExerciseCompleted = ref(false)
const currentExerciseAttempt = ref(null) // Store the current exercise attempt data
const exerciseActualStartTime = ref(null) // Track when user actually started the exercise
const currentExerciseResult = ref(null) // Store the current exercise result data
const exerciseAttemptsCount = ref(0) // Track number of attempts for this exercise
const questionAttempts = ref({}) // Store question attempts: { questionId: { attemptId, data } }

// Chatbot
const chatMessage = ref('')
const chatMessages = ref([
  {
    id: 1,
    type: 'ai',
    content: 'Xin chào! Tôi là AI trợ lý học tập thông minh. Tôi có thể:\n\n📚 **Giải thích bài học**: Phân tích chi tiết nội dung bài học hiện tại\n🎯 **Hỗ trợ bài tập**: Giải thích đáp án và cách làm bài tập\n📝 **Tóm tắt kiến thức**: Tổng hợp nội dung đã học\n💡 **Gợi ý học tập**: Đưa ra lộ trình học hiệu quả\n❓ **Trả lời câu hỏi**: Giải đáp mọi thắc mắc về khóa học\n\nHãy chọn một bài học hoặc bài tập để tôi có thể hỗ trợ bạn tốt nhất!',
    timestamp: new Date()
  }
])
const isSendingMessage = ref(false)
const isTyping = ref(false)

// Configuration
const showDataFetchErrors = ref(false) // Set to true to show data fetch error toasts

// Mock data for exercises (removed - using real API data now)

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
})

const learningStreak = computed(() => userStore.userStreak || 0)

// Course Learning Progress Computed Property
const learningProgress = computed(() => {
  // Get lessons - filter by section if sectionId is provided
  let allLessons = lessons.value
  if (sectionId.value) {
    allLessons = lessons.value.filter(lesson => lesson.courseSectionId === sectionId.value)
  }
  
  const totalLessons = allLessons.length
  
  if (totalLessons === 0) return 0
  
  // Count completed lessons
  const completedLessons = allLessons.filter(lesson => {
    // Check if lesson is marked as completed in the lesson object
    if (lesson.completed) return true
    
    // Check if lesson has completed progress in localStorage
    return isLessonCompletedById(lesson.id)
  }).length
  
  // Calculate progress percentage
  const progressPercentage = (completedLessons / totalLessons) * 100
  
  // Ensure progress is between 0 and 100
  return Math.min(Math.max(progressPercentage, 0), 100)
})

// Lesson Progress Computed Properties
const formattedRemainingTime = computed(() => {
  // Ensure non-negative time
  const time = Math.max(0, remainingTime.value)
  const minutes = Math.floor(time / 60)
  const seconds = time % 60
  return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
})

const lessonProgressPercentage = computed(() => {
  if (lessonDuration.value === 0) return 0
  const elapsed = lessonDuration.value - remainingTime.value
  return Math.min((elapsed / lessonDuration.value) * 100, 100)
})

// Exercise Timer Computed Properties
const formattedExerciseRemainingTime = computed(() => {
  // Use remaining time if timer is running, otherwise use original time limit
  const time = isExerciseInProgress.value 
    ? Math.max(0, exerciseRemainingTime.value)
    : selectedExercise.value?.timeLimitSec || 0
  const minutes = Math.floor(time / 60)
  const seconds = time % 60
  return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
})

const exerciseProgressPercentage = computed(() => {
  if (!isExerciseInProgress.value || exerciseDuration.value === 0) return 0
  const elapsed = exerciseDuration.value - exerciseRemainingTime.value
  return Math.min((elapsed / exerciseDuration.value) * 100, 100)
})

// Computed property to check if lesson timer should be displayed
const shouldShowLessonTimer = computed(() => {
  return selectedLesson.value && (
    isLessonInProgress.value || 
    (lessonProgress.value && (lessonProgress.value.status === 'InProgress' || lessonProgress.value.status === 'IN_PROGRESS'))
  )
})

// Computed property to check if lesson is ready to start
const isLessonReadyToStart = computed(() => {
  return selectedLesson.value && !isLessonInProgress.value && !lessonProgress.value
})

// Computed property to check if can submit all answers
const canSubmitAllAnswers = computed(() => {
  if (!selectedExercise.value || !isExerciseInProgress.value || isExerciseCompleted.value) {
    return false
  }
  
  const totalQuestions = exerciseQuestions.value.length
  const answeredQuestions = exerciseQuestions.value.filter(q => {
    switch (q.questionType) {
      case 'FILL_IN_BLANK':
        return !!(q.fillAnswerText && String(q.fillAnswerText).trim())
      case 'OPEN_ENDED':
        return !!(q.longText && String(q.longText).trim())
      case 'MULTI_CHOICE':
        return Array.isArray(q.selectedAnswers) && q.selectedAnswers.length > 0
      default:
        return !!q.selectedAnswer
    }
  }).length
  
  return totalQuestions > 0 && answeredQuestions === totalQuestions
})


// Helper function to format duration
const formatDuration = (seconds) => {
  const hours = Math.floor(seconds / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  const secs = seconds % 60
  
  if (hours > 0) {
    return `${hours}h ${minutes}m ${secs}s`
  } else if (minutes > 0) {
    return `${minutes}m ${secs}s`
  } else {
    return `${secs}s`
  }
}

// Helper function to safely get lesson progress from localStorage
const getLessonProgress = (lessonId) => {
  // Try new key format first
  const newKey = `lesson_progress_${route.params.courseId}_${lessonId}`
    const progress = localStorage.getItem(newKey)
    if (progress) {
      try {
        return JSON.parse(progress)
      } catch (error) {
      // Continue to old format
    }
  }
  
  // Fallback to old key format
  const oldKey = `lessonProgress_${lessonId}`
  const oldProgress = safeLocalStorage.getItem(oldKey)
  if (oldProgress) {
    try {
      return JSON.parse(oldProgress)
    } catch (error) {
      return null
    }
  }
  return null
}

// Helper function to get lesson progress status from API
const getLessonProgressStatusFromAPI = async (lessonId) => {
  try {
    console.log('🔍 Fetching lesson progress status from API for lesson:', lessonId)
    const response = await getLessonProgressStatus(lessonId)
    
    if (response.code === 0 && response.result) {
      console.log('✅ Lesson progress status from API:', response.result)
      return response.result
    }
    
    console.log('⚠️ No lesson progress found in API for lesson:', lessonId)
    return null
  } catch (error) {
    console.error('❌ Error fetching lesson progress status from API:', error)
    return null
  }
}

// Helper function to check all lessons status from API
const checkAllLessonsStatusFromAPI = async () => {
  if (lessons.value.length === 0) return
  
  console.log('🔍 Checking all lessons status from API...')
  
  for (const lesson of lessons.value) {
    try {
      const apiProgress = await getLessonProgressStatusFromAPI(lesson.id)
      
      if (apiProgress) {
        // Update localStorage with API data
        const progressKey = `lesson_progress_${route.params.courseId}_${lesson.id}`
        localStorage.setItem(progressKey, JSON.stringify(apiProgress))
        
        // Update lesson completion status in the array
        if (apiProgress.status === 'COMPLETED') {
          const lessonIndex = lessons.value.findIndex(l => l.id === lesson.id)
          if (lessonIndex !== -1 && !lessons.value[lessonIndex].completed) {
            lessons.value[lessonIndex].completed = true
            console.log(`✅ Updated lesson ${lesson.title} as completed from API`)
          }
        }
      }
    } catch (error) {
      console.error(`❌ Error checking status for lesson ${lesson.id}:`, error)
    }
  }
  
  // Save updated lessons to localStorage
  safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
  console.log('✅ All lessons status checked and updated')
}

// Helper function to check if lesson is in progress
const isLessonInProgressById = (lessonId) => {
  const progress = getLessonProgress(lessonId)
  return progress && progress.status === 'InProgress'
}

// Helper function to check if lesson is completed
const isLessonCompletedById = (lessonId) => {
  const progress = getLessonProgress(lessonId)
  return progress && (progress.status === 'Completed' || progress.status === 'COMPLETED')
}

// Course ID từ route params
const courseId = computed(() => {
  const id = route.params.courseId;
  
  // Ensure it's a string
  const courseIdString = String(id);
  
  return courseIdString;
})

// Section ID từ query params (optional)
const sectionId = computed(() => {
  return route.query.sectionId || null
})

// Current conversation ID for this course
const currentConversationId = computed(() => {
  if (courseId.value) {
    return getCourseConversationId(courseId.value)
  }
  return null
})

// Notification system
const showNotification = ref(false)
const notificationData = ref({
  type: 'success',
  title: '',
  message: ''
})

// Methods
const fetchCourseData = async () => {
  try {
    isLoadingContent.value = true
    
    // Check if we're switching to a different course
    const currentCourseId = safeLocalStorage.getItem('courseLearning_courseId')
    if (currentCourseId && currentCourseId !== route.params.courseId) {
      // Clear previous course data
      lessons.value = []
      selectedLesson.value = null
      selectedExercise.value = null
      safeLocalStorage.removeItem('courseLearning_lessons')
      safeLocalStorage.removeItem('courseLearning_selectedLesson')
      safeLocalStorage.removeItem('courseLearning_selectedExercise')
    }
    
    // Save current course ID
    safeLocalStorage.setItem('courseLearning_courseId', route.params.courseId)
    
    // Fetch course data
    const courseResponse = await getCourseById(route.params.courseId)
    if (courseResponse.code === 0 && courseResponse.result) {
      const courseData = courseResponse.result
      course.value = {
        id: courseData.id,
        title: courseData.title,
        description: courseData.description,
        image: courseData.imageUrl,
        category: courseData.theme,
        level: courseData.level || 'Beginner',
        language: courseData.language,
        tags: [courseData.theme, courseData.level, courseData.language].filter(Boolean),
        published: courseData.published,
        createdAt: courseData.createdAt
      }
    }

    // Fetch course sections
    const sectionsResponse = await getCourseSectionsByCourseId(route.params.courseId)
    if (sectionsResponse.code === 0 && sectionsResponse.result) {
      courseSections.value = sectionsResponse.result.map(section => ({
        id: section.id,
        title: section.title,
        orderIndex: parseInt(section.orderIndex)
      }))
      courseSections.value.sort((a, b) => a.orderIndex - b.orderIndex)
      
      // If sectionId is provided, only load lessons and exercises for that section
      if (sectionId.value) {
        const targetSection = courseSections.value.find(s => s.id === sectionId.value)
        if (targetSection) {
          await fetchLessonsForSection(targetSection.id)
          // Load exercises for lessons in this section
          const sectionLessons = lessons.value.filter(l => l.courseSectionId === targetSection.id)
          for (const lesson of sectionLessons) {
            await fetchExercisesForLesson(lesson.id)
          }
        }
      } else {
      // Auto-load lessons and exercises for all sections
      for (const section of courseSections.value) {
        await fetchLessonsForSection(section.id)
        }
        
        // Load exercises for all lessons
        for (const lesson of lessons.value) {
          await fetchExercisesForLesson(lesson.id)
        }
        
        // Check all lessons status from API after loading
        await checkAllLessonsStatusFromAPI()
      }
    }
  } catch (error) {
    handleDataFetchError(error, 'thông tin khóa học')
  } finally {
    isLoadingContent.value = false
  }
}


const fetchLessonsForSection = async (sectionId) => {
  try {
    isLoadingLessons.value = true
    const response = await getLessonsBySectionId(sectionId)
    if (response.code === 0 && response.result) {
      // Map API response to lessons format (support new mediaUrl shape)
      const sectionLessons = response.result.map(lesson => {
        const media = inferMediaFromUrl(lesson.mediaUrl)
        return {
        id: lesson.id,
        title: lesson.title,
        content: lesson.content,
          imageUrl: media.imageUrl,
          audioUrl: media.audioUrl,
          videoUrl: media.videoUrl,
        durationSec: lesson.durationSec || 300, // Default 5 minutes if not specified
        orderIndex: parseInt(lesson.orderIndex),
        courseSectionId: lesson.courseSectionId,
        completed: false // You can add completion logic later
        }
      })
      
      // Sort lessons by orderIndex
      sectionLessons.sort((a, b) => a.orderIndex - b.orderIndex)
      
      // Add to lessons array, replacing existing lessons for this section
      const existingLessons = lessons.value.filter(lesson => lesson.courseSectionId !== sectionId)
      lessons.value = [...existingLessons, ...sectionLessons]
      
      // Save lessons to localStorage
      safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
    }
  } catch (error) {
    handleDataFetchError(error, 'danh sách bài học')
  } finally {
    isLoadingLessons.value = false
  }
}

const getLessonsForSection = (sectionId) => {
  return lessons.value.filter(lesson => lesson.courseSectionId === sectionId)
}

const toggleLesson = async (lessonId) => {
  const lessonIndex = expandedLessons.value.indexOf(lessonId)
  if (lessonIndex > -1) {
    expandedLessons.value.splice(lessonIndex, 1)
  } else {
    expandedLessons.value.push(lessonId)
    // Fetch exercises for this lesson
    await fetchExercisesForLesson(lessonId)
  }
}

const fetchExercisesForLesson = async (lessonId) => {
  try {
    isLoadingExercises.value = true
    const response = await getExercisesByLessonId(lessonId)
    if (response.code === 0 && response.result) {
      // Map API response to exercises format
      const lessonExercises = response.result.map(exercise => ({
        id: exercise.id,
        title: exercise.title,
        type: exercise.type,
        description: exercise.description,
        maxScore: exercise.maxScore,
        timeLimitSec: exercise.timeLimitSec ? parseInt(exercise.timeLimitSec) : null,
        orderIndex: parseInt(exercise.orderIndex),
        lessonId: exercise.lessonId,
        completed: false // You can add completion logic later
      }))
      
      // Sort exercises by orderIndex
      lessonExercises.sort((a, b) => a.orderIndex - b.orderIndex)
      
      // Add to exercises array, replacing existing exercises for this lesson
      const existingExercises = exercises.value.filter(exercise => exercise.lessonId !== lessonId)
      exercises.value = [...existingExercises, ...lessonExercises]
      
      // Save exercises to localStorage
      safeLocalStorage.setItem('courseLearning_exercises', JSON.stringify(exercises.value))
    }
  } catch (error) {
    handleDataFetchError(error, 'danh sách bài tập')
  } finally {
    isLoadingExercises.value = false
  }
}

const getExercisesForLesson = (lessonId) => {
  return exercises.value.filter(exercise => exercise.lessonId === lessonId)
}

// Helper function to get current section title
const getCurrentSectionTitle = () => {
  if (!sectionId.value) return ''
  const section = courseSections.value.find(s => s.id === sectionId.value)
  return section ? section.title : ''
}

// Helper function to get current lessons (filtered by section if needed)
const getCurrentLessons = () => {
  if (sectionId.value) {
    return lessons.value.filter(lesson => lesson.courseSectionId === sectionId.value)
  }
  return lessons.value
}

// Helper function to get correct answer text (supports normalized answers map)
const getCorrectAnswerText = (question) => {
  if (!question || !question.correctOption) return ''
  const answers = exerciseAnswers.value[question.id] || []
  const found = answers.find(a => a.id === question.correctOption)
  return found?.answerText || ''
}

// Helper to shuffle an array (Fisher-Yates)
const shuffleArray = (array) => {
  const shuffled = [...array]
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
  }
  return shuffled
}

// Infer media fields from a single mediaUrl property
const inferMediaFromUrl = (mediaUrl) => {
  if (!mediaUrl) {
    return { imageUrl: null, audioUrl: null, videoUrl: null }
  }
  const lowered = String(mediaUrl).toLowerCase()
  // Video extensions
  if (/\.(mp4|webm|ogg)(\?.*)?$/.test(lowered)) {
    return { imageUrl: null, audioUrl: null, videoUrl: mediaUrl }
  }
  // Audio extensions
  if (/\.(mp3|wav|ogg)(\?.*)?$/.test(lowered)) {
    return { imageUrl: null, audioUrl: mediaUrl, videoUrl: null }
  }
  // Image extensions (fallback)
  if (/\.(png|jpg|jpeg|gif|webp|svg)(\?.*)?$/.test(lowered)) {
    return { imageUrl: mediaUrl, audioUrl: null, videoUrl: null }
  }
  // Unknown type: default to image to at least render
  return { imageUrl: mediaUrl, audioUrl: null, videoUrl: null }
}

// Helper function to get chat placeholder based on current context
const getChatPlaceholder = () => {
  if (isSendingMessage.value) {
    return 'Đang gửi...'
  }
  
  if (selectedLesson.value) {
    return `Hỏi về bài học: ${selectedLesson.value.title}...`
  } else if (selectedExercise.value) {
    return `Hỏi về bài tập: ${selectedExercise.value.title}...`
  } else {
    return 'Nhập câu hỏi về khóa học...'
  }
}


const selectLesson = async (lesson) => {
  // Stop any existing timer first
  stopLessonTimer()
  
  selectedLesson.value = lesson
  selectedExercise.value = null
  
  // First, try to get progress status from API
  const apiProgress = await getLessonProgressStatusFromAPI(lesson.id)
  
  if (apiProgress) {
    console.log('📡 Found lesson progress in API:', apiProgress)
    
    // Update localStorage with API data
    const progressKey = `lesson_progress_${route.params.courseId}_${lesson.id}`
    localStorage.setItem(progressKey, JSON.stringify(apiProgress))
    
    if (apiProgress.status === 'COMPLETED') {
      lessonProgress.value = apiProgress
      isLessonInProgress.value = false
      canCompleteLesson.value = false
      remainingTime.value = 0
      lessonDuration.value = lesson.durationSec || 300
      
      // Mark lesson as completed in the lessons array
      const lessonIndex = lessons.value.findIndex(l => l.id === lesson.id)
      if (lessonIndex !== -1) {
        lessons.value[lessonIndex].completed = true
        safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
      }
      
      showSuccessNotification('Bài học', `Bài học đã hoàn thành: ${lesson.title}`)
      return
    } else if (apiProgress.status === 'IN_PROGRESS') {
      // Restore the existing progress from API
      lessonProgress.value = apiProgress
      
      const duration = lesson.durationSec || 300
      lessonDuration.value = duration
      
      // Calculate remaining time based on start time
      const startTime = new Date(apiProgress.startedAt).getTime()
      const currentTime = new Date().getTime()
      const elapsed = Math.floor((currentTime - startTime) / 1000)
      remainingTime.value = Math.max(0, duration - elapsed)
      
      isLessonInProgress.value = true
      canCompleteLesson.value = remainingTime.value <= 0
      
      if (remainingTime.value > 0) {
        startLessonTimer()
      }
      
      showSuccessNotification('Bài học', `Tiếp tục học: ${lesson.title}`)
      return
    }
  }
  
  // Fallback to localStorage if no API progress found
  const existingProgress = getLessonProgress(lesson.id)
  
  if (existingProgress) {
    try {
      const progress = existingProgress
      
      if (progress.status === 'Completed' || progress.status === 'COMPLETED') {
        lessonProgress.value = progress
        isLessonInProgress.value = false
        canCompleteLesson.value = false
        remainingTime.value = 0
        lessonDuration.value = lesson.durationSec || 300
        
        // Mark lesson as completed in the lessons array
        const lessonIndex = lessons.value.findIndex(l => l.id === lesson.id)
        if (lessonIndex !== -1) {
          lessons.value[lessonIndex].completed = true
          safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
        }
        
        showSuccessNotification('Bài học', `Bài học đã hoàn thành: ${lesson.title}`)
        return
      } else if (progress.status === 'InProgress' || progress.status === 'IN_PROGRESS') {
        // Restore the existing progress instead of starting new one
        lessonProgress.value = progress
        
        const duration = lesson.durationSec || 300
        lessonDuration.value = duration
        
        // Calculate remaining time based on start time
        const startTime = new Date(progress.startedAt).getTime()
        const currentTime = new Date().getTime()
        const elapsed = Math.floor((currentTime - startTime) / 1000)
        remainingTime.value = Math.max(0, duration - elapsed)
        
        isLessonInProgress.value = true
        canCompleteLesson.value = remainingTime.value <= 0
        
        if (remainingTime.value > 0) {
          startLessonTimer()
        }
        
        showSuccessNotification('Bài học', `Tiếp tục học: ${lesson.title}`)
        return
      }
    } catch (error) {
      // Remove corrupted progress from both keys
      const newProgressKey = `lesson_progress_${route.params.courseId}_${lesson.id}`
      const oldProgressKey = `lessonProgress_${lesson.id}`
      localStorage.removeItem(newProgressKey)
      safeLocalStorage.removeItem(oldProgressKey)
    }
  }
  
  // Start new lesson progress if no existing progress or existing is invalid
  await startLessonProgress(lesson)
  
  showSuccessNotification('Bài học', `Đã chọn: ${lesson.title}`)
}

const selectExercise = async (exercise) => {
  console.log('=== SELECT EXERCISE DEBUG ===')
  console.log('Selected exercise:', exercise)
  console.log('TimeLimitSec:', exercise.timeLimitSec, typeof exercise.timeLimitSec)
  
  selectedExercise.value = exercise
  selectedLesson.value = null
  
  // Stop lesson progress when switching to exercise (clear progress data)
  stopLessonProgress(true)
  
  // Stop any existing exercise timer
  stopExerciseTimer()
  
  // Reset exercise state
  isExerciseInProgress.value = false
  isExerciseCompleted.value = false
  currentExerciseAttempt.value = null
  exerciseActualStartTime.value = null
  currentExerciseResult.value = null
  exerciseAttemptsCount.value = 0
  questionAttempts.value = {}
  
  // Set exercise state to loading
  exerciseStates.value[exercise.id] = 'loading'
  
  try {
    // Fetch exercise questions and answers
    await fetchExerciseDetails(exercise.id)
    
    // Set exercise state to loaded
    exerciseStates.value[exercise.id] = 'loaded'
    
    // Don't start timer automatically - wait for user to click "Bắt đầu"
    console.log('Exercise loaded, waiting for user to start')
    
    showSuccessNotification('Bài tập', `Đã chọn: ${exercise.title}. Nhấn "Bắt đầu" để làm bài.`)
  } catch (error) {
    console.error('Error selecting exercise:', error)
    // Set exercise state to error
    exerciseStates.value[exercise.id] = 'error'
  }
}

// Lesson Progress Methods
const startLessonProgress = async (lesson, showNotification = true) => {
  try {
    
    // Call API to create lesson progress
    const response = await createLessonProgress(lesson.id)
    
    if (response.code === 0 && response.result) {
      // Validate and set duration first
      const duration = lesson.durationSec || 300 // Default 5 minutes if not specified
      if (duration <= 0) {
        lessonDuration.value = 300
      } else {
        lessonDuration.value = duration
      }
      
      // Enhance lesson progress with timing info
      lessonProgress.value = {
        ...response.result,
        currentTime: new Date().toISOString(),
        remainingSeconds: lessonDuration.value
      }
      
      remainingTime.value = lessonDuration.value
      isLessonInProgress.value = true
      canCompleteLesson.value = false
      
      // Save lesson progress to localStorage before starting timer (without remainingSeconds)
      const progressKey = `lesson_progress_${route.params.courseId}_${lesson.id}`
      const progressData = {
        courseId: route.params.courseId,
        lessonId: lesson.id,
        status: 'InProgress',
        startedAt: lessonProgress.value.startedAt || new Date().toISOString()
      }
      
      lessonProgress.value = {
        ...lessonProgress.value,
        ...progressData
      }
      
      localStorage.setItem(progressKey, JSON.stringify(progressData))
      
      // Start timer
      startLessonTimer()
      
      if (showNotification) {
        showSuccessNotification('Bắt đầu học', `Đã bắt đầu học bài: ${lesson.title}`)
      }
    } else {
      throw new Error('Invalid response format')
    }
  } catch (error) {
    if (showNotification) {
      showErrorNotification('Lỗi', 'Không thể bắt đầu học bài')
    }
  }
}

const startLessonTimer = () => {
  // Clear any existing timer first
  stopLessonTimer()
  
  // Validate that we have the required state
  if (!selectedLesson.value || remainingTime.value <= 0) {
    return
  }
  
  // Don't start timer if lesson is already completed
  if (lessonProgress.value && lessonProgress.value.status === 'Completed') {
    isLessonInProgress.value = false
    canCompleteLesson.value = false
    remainingTime.value = 0
    return
  }
  
  lessonStartTime.value = Date.now()
  
  lessonTimer.value = setInterval(() => {
    // Check if lesson was completed during timer execution
    if (lessonProgress.value && lessonProgress.value.status === 'Completed') {
      stopLessonTimer()
      return
    }
    
    if (remainingTime.value > 0) {
      remainingTime.value--
      
      // Enable complete button when time is up
      if (remainingTime.value === 0) {
        canCompleteLesson.value = true
        stopLessonTimer()
        showSuccessNotification('Hoàn thành', 'Đã học xong thời gian quy định. Bạn có thể hoàn thành bài học.')
      }
    } else {
      // Safety check: stop timer if remaining time is already 0 or negative
      stopLessonTimer()
    }
  }, 1000)
  
}

const stopLessonTimer = () => {
  if (lessonTimer.value) {
    clearInterval(lessonTimer.value)
    lessonTimer.value = null
  }
}

const stopLessonProgress = (clearProgress = false) => {
  stopLessonTimer()
  isLessonInProgress.value = false
  canCompleteLesson.value = false
  
  // Only clear lesson progress from localStorage if explicitly requested
  // (e.g., when switching to exercise, not when completing lesson)
  if (clearProgress && selectedLesson.value) {
    const newProgressKey = `lesson_progress_${route.params.courseId}_${selectedLesson.value.id}`
    const oldProgressKey = `lessonProgress_${selectedLesson.value.id}`
    localStorage.removeItem(newProgressKey)
    safeLocalStorage.removeItem(oldProgressKey)
  }
  
  // Only clear progress state if explicitly requested
  if (clearProgress) {
    lessonProgress.value = null
  }
  
  lessonDuration.value = 0
  remainingTime.value = 0
  lessonStartTime.value = null
}

const completeLesson = async () => {
  if (!selectedLesson.value || !lessonProgress.value || isCompletingLesson.value) {
    return
  }
  
  try {
    isCompletingLesson.value = true
    
    // Call API to complete lesson progress
    const response = await completeLessonProgress(selectedLesson.value.id)
    
    if (response.code === 0 && response.result) {
      lessonProgress.value = response.result
      
      // Stop timer immediately when lesson is completed
      stopLessonTimer()
      
      // Mark lesson as completed in the lessons array
      const lessonIndex = lessons.value.findIndex(l => l.id === selectedLesson.value.id)
      if (lessonIndex !== -1) {
        lessons.value[lessonIndex].completed = true
        safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
        
        // Force reactivity update for progress calculation
        lessons.value = [...lessons.value]
      }
      
      // Save completed lesson progress to localStorage using correct key format
      const progressKey = `lesson_progress_${route.params.courseId}_${selectedLesson.value.id}`
        localStorage.setItem(progressKey, JSON.stringify(lessonProgress.value))
      
      // Also clean up old format if exists
      safeLocalStorage.removeItem(`lessonProgress_${selectedLesson.value.id}`)
      
      // Verify the completion by checking API status
      setTimeout(async () => {
        try {
          const apiStatus = await getLessonProgressStatusFromAPI(selectedLesson.value.id)
          if (apiStatus && apiStatus.status === 'COMPLETED') {
            console.log('✅ Lesson completion verified in API')
          }
        } catch (error) {
          console.error('❌ Error verifying lesson completion:', error)
        }
      }, 1000)
      
      // Clear selected lesson from localStorage since it's completed
      safeLocalStorage.removeItem('courseLearning_selectedLesson')
      
      // Stop lesson progress (don't clear progress data)
      stopLessonProgress(false)
      
      // Update UI state to reflect completion
      isLessonInProgress.value = false
      canCompleteLesson.value = false
      remainingTime.value = 0
      
      // Force UI update by triggering reactivity
      nextTick(() => {
        // This ensures the UI re-renders with updated lesson status
      })
      
      showSuccessNotification('Hoàn thành', `Chúc mừng! Bạn đã hoàn thành bài học: ${selectedLesson.value.title}`)
    } else {
      throw new Error('Invalid response format')
    }
  } catch (error) {
    showErrorNotification('Lỗi', 'Không thể hoàn thành bài học')
  } finally {
    isCompletingLesson.value = false
  }
}

const fetchExerciseDetails = async (exerciseId) => {
  try {
    isLoadingExerciseDetails.value = true
    
    // Fetch questions
    const questionsResponse = await getExerciseQuestions(exerciseId)
    
    if (questionsResponse.code === 0 && questionsResponse.result) {
      const incoming = Array.isArray(questionsResponse.result) ? questionsResponse.result : []
      const shuffledIncoming = shuffleArray(incoming)

      const letterByIndex = (idx) => String.fromCharCode('A'.charCodeAt(0) + idx)

      const normalized = shuffledIncoming.map((q, idx) => {
        const type = q.type || 'SINGLE_CHOICE'
        const base = {
          id: q.id,
          exerciseId: q.exerciseId,
          questionText: q.questionText,
          questionType: type,
          mediaUrl: q.mediaUrl || null,
          difficultyLevel: 'Medium',
          orderIndex: typeof q.orderIndex === 'number' ? q.orderIndex : idx + 1,
          scoreWeight: q.scoreWeight || 1,
        selectedAnswer: null,
          selectedAnswers: [],
        submitted: false,
        isCorrect: false,
          explanation: null
        }

        const answers = Array.isArray(q.answers) ? q.answers.sort((a, b) => (a.orderIndex || 0) - (b.orderIndex || 0)) : []

        if (type === 'SINGLE_CHOICE' || type === 'TRUE_FALSE') {
          const opts = answers.map((ans, i) => ({
            id: letterByIndex(i),
            answerText: ans.content,
            correct: !!ans.correct,
            rawId: ans.id,
            questionId: q.id
          }))
          exerciseAnswers.value[q.id] = opts
          const correctIdx = opts.findIndex(o => o.correct)
          return { ...base, correctOption: correctIdx >= 0 ? letterByIndex(correctIdx) : null }
        }

        if (type === 'MULTI_CHOICE') {
          const opts = answers.map((ans, i) => ({
            id: letterByIndex(i),
            answerText: ans.content,
            correct: !!ans.correct,
            rawId: ans.id,
            questionId: q.id
          }))
          exerciseAnswers.value[q.id] = opts
          const correctLetters = opts.filter(o => o.correct).map((o) => o.id)
          return { ...base, correctOptions: correctLetters, selectedAnswers: [] }
        }

        if (type === 'FILL_IN_BLANK') {
          const acceptable = answers.map(ans => ({ id: ans.id, answerText: ans.content, correct: !!ans.correct, questionId: q.id }))
          exerciseAnswers.value[q.id] = acceptable
          return { ...base, fillAnswerText: '' }
        }

        if (type === 'SENTENCE_REORDER') {
          const parts = answers.map((ans, i) => ({ key: ans.id || String(i), text: ans.content, index: i }))
          exerciseAnswers.value[q.id] = parts
          return { ...base, order: parts.map(p => p.key) }
        }

        if (type === 'OPEN_ENDED') {
          exerciseAnswers.value[q.id] = []
          return { ...base, longText: '' }
        }

        if (type === 'LISTENING' || type === 'SPEAKING') {
          exerciseAnswers.value[q.id] = answers.map((ans, i) => ({ id: letterByIndex(i), answerText: ans.content, correct: !!ans.correct, questionId: q.id }))
          return base
        }

        exerciseAnswers.value[q.id] = []
        return base
      })

      exerciseQuestions.value = normalized
    }
  } catch (error) {
    handleDataFetchError(error, 'chi tiết bài tập')
  } finally {
    isLoadingExerciseDetails.value = false
  }
}

// Exercise Timer Methods
const startExerciseTimer = (exercise) => {
  console.log('=== START EXERCISE TIMER ===')
  console.log('Exercise:', exercise.title)
  console.log('TimeLimitSec:', exercise.timeLimitSec, typeof exercise.timeLimitSec)
  
  if (!exercise.timeLimitSec || exercise.timeLimitSec <= 0) {
    console.log('❌ Timer condition failed:', {
      exists: !!exercise.timeLimitSec,
      value: exercise.timeLimitSec,
      greaterThanZero: exercise.timeLimitSec > 0
    })
    return
  }

  console.log('✅ Timer conditions passed, starting timer...')
  
  // Stop any existing timer
  stopExerciseTimer()

  // Initialize timer state
  exerciseDuration.value = exercise.timeLimitSec
  exerciseRemainingTime.value = exercise.timeLimitSec
  exerciseStartTime.value = new Date()
  isExerciseInProgress.value = true
  isExerciseCompleted.value = false
  
  console.log('Timer state initialized:', {
    duration: exerciseDuration.value,
    remaining: exerciseRemainingTime.value,
    inProgress: isExerciseInProgress.value,
    completed: isExerciseCompleted.value
  })

  // Start countdown timer
  exerciseTimer.value = setInterval(() => {
    exerciseRemainingTime.value--

    if (exerciseRemainingTime.value <= 0) {
      // Time's up!
      exerciseRemainingTime.value = 0
      isExerciseCompleted.value = true
      stopExerciseTimer()
      
      // Show time up notification
      showErrorNotification('Hết thời gian', `Thời gian làm bài tập "${exercise.title}" đã hết!`)
      
      // Auto submit all answers
      autoSubmitExercise()
    }
  }, 1000)
  
  showSuccessNotification('Bắt đầu', `Bài tập có thời gian giới hạn: ${Math.floor(exercise.timeLimitSec / 60)} phút`)
}

const stopExerciseTimer = () => {
  if (exerciseTimer.value) {
    clearInterval(exerciseTimer.value)
    exerciseTimer.value = null
  }
  isExerciseInProgress.value = false
}

const autoSubmitExercise = async () => {
  console.log('⏰ Auto submitting exercise due to time limit')
  
  try {
    // Auto submit all questions that haven't been submitted
    for (const question of exerciseQuestions.value) {
      if (question.submitted) continue
      const shouldSubmit = (() => {
        if (question.questionType === 'FILL_IN_BLANK') {
          return !!(question.fillAnswerText && String(question.fillAnswerText).trim())
        }
        if (question.questionType === 'OPEN_ENDED') {
          return !!(question.longText && String(question.longText).trim())
        }
        if (question.questionType === 'MULTI_CHOICE') {
          return Array.isArray(question.selectedAnswers) && question.selectedAnswers.length > 0
        }
        return !!question.selectedAnswer
      })()
      if (shouldSubmit) {
        await submitQuestion(question.id)
      }
    }
    
    // Calculate results
    const totalQuestions = exerciseQuestions.value.length
    const correctAnswers = exerciseQuestions.value.filter(q => q.submitted && q.isCorrect).length
    const rawScore = correctAnswers // Số câu đúng
    
    // Calculate duration in seconds (use the time limit as duration)
    let durationSec = selectedExercise.value?.timeLimitSec || 0
    if (exerciseActualStartTime.value) {
      const endTime = new Date()
      durationSec = Math.floor((endTime - exerciseActualStartTime.value) / 1000)
    }
    
    // Call API to update exercise attempt
    if (currentExerciseAttempt.value && currentExerciseAttempt.value.id) {
      console.log('📡 Auto updating exercise attempt...')
      const submittedAt = new Date().toISOString()
      
      const updateResponse = await updateUserExerciseAttempt(
        currentExerciseAttempt.value.id,
        submittedAt,
        rawScore,
        durationSec
      )
      
      if (updateResponse.code === 0 && updateResponse.result) {
        console.log('✅ Exercise attempt auto updated successfully:', updateResponse.result)
        
        // Update current attempt with new data
        currentExerciseAttempt.value = updateResponse.result
      }
    }
    
    // Create or update exercise result
    const scorePercentage = totalQuestions > 0 ? (rawScore / totalQuestions) * 100 : 0
    await createOrUpdateExerciseResult(scorePercentage)
    
    // Complete the exercise
    completeExercise()
    
    showSuccessNotification('Hết thời gian', `Bài tập đã được nộp tự động. Điểm: ${rawScore}/${totalQuestions} (${Math.round(scorePercentage)}%)`)
    
  } catch (error) {
    console.error('❌ Error auto submitting exercise:', error)
    showErrorNotification('Lỗi', 'Có lỗi khi nộp bài tự động.')
  }
}

const completeExercise = () => {
  if (!selectedExercise.value) return
  
  // Stop the timer
  stopExerciseTimer()
  
  // Mark as completed
  isExerciseCompleted.value = true
  
  // Log attempt completion
  if (currentExerciseAttempt.value) {
    console.log('📊 Exercise attempt completed:', currentExerciseAttempt.value)
  }
  
  // Calculate completion stats
  const totalQuestions = exerciseQuestions.value.length
  const submittedQuestions = exerciseQuestions.value.filter(q => q.submitted).length
  const correctAnswers = exerciseQuestions.value.filter(q => q.submitted && q.isCorrect).length
  
  const score = totalQuestions > 0 ? Math.round((correctAnswers / totalQuestions) * 100) : 0
  
  // Show detailed results
  showSuccessNotification('Hoàn thành bài tập', 
    `Bạn đã hoàn thành bài tập với điểm số: ${score}% (${correctAnswers}/${totalQuestions} câu đúng)`)
  
  console.log('📊 Exercise completed with results:', {
    totalQuestions,
    correctAnswers,
    score,
    questions: exerciseQuestions.value.map(q => ({
      id: q.id,
      questionText: q.questionText,
      selectedAnswer: q.selectedAnswer,
      correctOption: q.correctOption,
      isCorrect: q.isCorrect
    }))
  })
}

// Computed properties cho button text và icon
const getExerciseButtonText = computed(() => {
  if (!selectedExercise.value) return 'Hoàn thành bài tập'
  
  if (isExerciseCompleted.value) {
    return 'Đã nộp bài'
  }
  
  if (selectedExercise.value.timeLimitSec && !isExerciseInProgress.value) {
    return 'Bắt đầu bài tập'
  }
  
  return 'Hoàn thành bài tập'
})

const getExerciseButtonIcon = computed(() => {
  if (!selectedExercise.value) return 'CheckIcon'
  
  if (selectedExercise.value.timeLimitSec && !isExerciseInProgress.value) {
    return 'PlayIcon'
  }
  
  return 'CheckIcon'
})

// Method để bắt đầu bài tập
const startExercise = async () => {
  if (!selectedExercise.value) return
  
  console.log('🎯 Starting exercise:', selectedExercise.value.title)
  
  try {
    // Call API to create user exercise attempt
    console.log('📡 Creating user exercise attempt...')
    const attemptResponse = await createUserExerciseAttempt(selectedExercise.value.id)
    
    if (attemptResponse.code === 0 && attemptResponse.result) {
      console.log('✅ User exercise attempt created:', attemptResponse.result)
      
      // Store the attempt data
      currentExerciseAttempt.value = attemptResponse.result
      
      // Record actual start time
      exerciseActualStartTime.value = new Date()
      
      // Increment attempts count
      exerciseAttemptsCount.value += 1
      
      // Set exercise as in progress
      isExerciseInProgress.value = true
      isExerciseCompleted.value = false
      
      // Start timer if exercise has time limit
      if (selectedExercise.value.timeLimitSec && selectedExercise.value.timeLimitSec > 0) {
        console.log('⏰ Starting timer for exercise with time limit:', selectedExercise.value.timeLimitSec)
    startExerciseTimer(selectedExercise.value)
  } else {
        console.log('📝 Exercise has no time limit, starting without timer')
      }
      
      showSuccessNotification('Bài tập', `Đã bắt đầu bài tập: ${selectedExercise.value.title}`)
    } else {
      throw new Error('Invalid response format from createUserExerciseAttempt')
    }
  } catch (error) {
    console.error('❌ Error starting exercise:', error)
    showErrorNotification('Lỗi', 'Không thể bắt đầu bài tập. Vui lòng thử lại.')
  }
}

// Helper function to create or update exercise result
const createOrUpdateExerciseResult = async (score, feedBackText = null) => {
  try {
    const totalQuestions = exerciseQuestions.value.length
    const correctAnswers = exerciseQuestions.value.filter(q => q.submitted && q.isCorrect).length
    const calculatedScore = totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0
    
    // Use provided score or calculated score
    const finalScore = score !== undefined ? score : calculatedScore
    
    // Generate feedback text if not provided
    const finalFeedBackText = feedBackText || generateExerciseFeedback(correctAnswers, totalQuestions, finalScore)
    
    if (currentExerciseResult.value && currentExerciseResult.value.id) {
      // Update existing result
      console.log('📊 Updating existing exercise result...')
      const updateResponse = await updateUserExerciseResult(
        currentExerciseResult.value.id,
        finalScore,
        finalFeedBackText,
        currentExerciseAttempt.value?.id || null,
        exerciseAttemptsCount.value
      )
      
      if (updateResponse.code === 0 && updateResponse.result) {
        currentExerciseResult.value = updateResponse.result
        console.log('✅ Exercise result updated successfully:', updateResponse.result)
        return updateResponse.result
      }
    } else {
      // Create new result
      console.log('🏆 Creating new exercise result...')
      const createResponse = await createUserExerciseResult(
        selectedExercise.value.id,
        finalScore,
        finalFeedBackText,
        currentExerciseAttempt.value?.id || null,
        exerciseAttemptsCount.value
      )
      
      if (createResponse.code === 0 && createResponse.result) {
        currentExerciseResult.value = createResponse.result
        console.log('✅ Exercise result created successfully:', createResponse.result)
        return createResponse.result
      }
    }
  } catch (error) {
    console.error('❌ Error creating/updating exercise result:', error)
    throw error
  }
}

// Helper function to generate feedback text
const generateExerciseFeedback = (correctAnswers, totalQuestions, score) => {
  const percentage = Math.round(score)
  
  if (percentage >= 90) {
    return `Xuất sắc! Bạn đã trả lời đúng ${correctAnswers}/${totalQuestions} câu hỏi (${percentage}%). Kiến thức của bạn rất vững chắc!`
  } else if (percentage >= 80) {
    return `Tốt lắm! Bạn đã trả lời đúng ${correctAnswers}/${totalQuestions} câu hỏi (${percentage}%). Hãy tiếp tục phát huy!`
  } else if (percentage >= 70) {
    return `Khá tốt! Bạn đã trả lời đúng ${correctAnswers}/${totalQuestions} câu hỏi (${percentage}%). Có thể cần ôn tập thêm một chút.`
  } else if (percentage >= 60) {
    return `Đạt yêu cầu! Bạn đã trả lời đúng ${correctAnswers}/${totalQuestions} câu hỏi (${percentage}%). Hãy xem lại những câu sai và học thêm.`
  } else {
    return `Cần cải thiện! Bạn đã trả lời đúng ${correctAnswers}/${totalQuestions} câu hỏi (${percentage}%). Hãy ôn tập lại bài học và thử lại.`
  }
}

// Helper function to create or update question attempt
const createOrUpdateQuestionAttempt = async (questionId, userAnswerText, correct, scoreEarned, feedbackText = null) => {
  try {
    if (!currentExerciseAttempt.value?.id) {
      console.warn('⚠️ No exercise attempt found, cannot create question attempt')
      return null
    }

    const question = exerciseQuestions.value.find(q => q.id === questionId)
    if (!question) {
      console.warn('⚠️ Question not found:', questionId)
      return null
    }

    // Generate feedback if not provided
    const finalFeedbackText = feedbackText || generateQuestionFeedback(correct, question)

    // Check if question attempt already exists
    if (questionAttempts.value[questionId]?.attemptId) {
      // Update existing question attempt
      console.log('📝 Updating existing question attempt for question:', questionId)
      const updateResponse = await updateUserQuestionAttempt(
        questionAttempts.value[questionId].attemptId,
        userAnswerText,
        correct,
        scoreEarned,
        finalFeedbackText
      )
      
      if (updateResponse.code === 0 && updateResponse.result) {
        questionAttempts.value[questionId] = {
          attemptId: questionAttempts.value[questionId].attemptId,
          data: updateResponse.result
        }
        console.log('✅ Question attempt updated successfully:', updateResponse.result)
        return updateResponse.result
      }
    } else {
      // Create new question attempt
      console.log('❓ Creating new question attempt for question:', questionId)
      const createResponse = await createUserQuestionAttempt(
        currentExerciseAttempt.value.id, // attemptId
        questionId,
        userAnswerText,
        correct,
        scoreEarned,
        finalFeedbackText
      )
      
      if (createResponse.code === 0 && createResponse.result) {
        questionAttempts.value[questionId] = {
          attemptId: createResponse.result.id,
          data: createResponse.result
        }
        console.log('✅ Question attempt created successfully:', createResponse.result)
        return createResponse.result
      }
    }
  } catch (error) {
    console.error('❌ Error creating/updating question attempt:', error)
    throw error
  }
}

// Helper function to generate question feedback
const generateQuestionFeedback = (correct, question) => {
  if (correct) {
    return `Chính xác! Đáp án "${question.correctOption}" là đúng. ${question.explanation || 'Bạn đã hiểu rõ vấn đề này.'}`
  } else {
    return `Chưa chính xác. Đáp án đúng là "${question.correctOption}". ${question.explanation || 'Hãy xem lại và học thêm về vấn đề này.'}`
  }
}

// Method để submit toàn bộ câu trả lời
const submitAllAnswers = async () => {
  if (!selectedExercise.value || !canSubmitAllAnswers.value) return
  
  console.log('📝 Submitting all answers for exercise:', selectedExercise.value.title)
  
  try {
    // Submit all questions first
    for (const question of exerciseQuestions.value) {
      if (!question.submitted) {
        const shouldSubmit = (() => {
          if (question.questionType === 'FILL_IN_BLANK') {
            return !!(question.fillAnswerText && String(question.fillAnswerText).trim())
          }
          if (question.questionType === 'OPEN_ENDED') {
            return !!(question.longText && String(question.longText).trim())
          }
          if (question.questionType === 'MULTI_CHOICE') {
            return Array.isArray(question.selectedAnswers) && question.selectedAnswers.length > 0
          }
          return !!question.selectedAnswer
        })()
        if (shouldSubmit) {
          await submitQuestion(question.id)
        }
      }
    }
    
    // Calculate results
    const totalQuestions = exerciseQuestions.value.length
    const correctAnswers = exerciseQuestions.value.filter(q => q.submitted && q.isCorrect).length
    const rawScore = correctAnswers // Số câu đúng
    
    // Calculate duration in seconds
    let durationSec = 0
    if (exerciseActualStartTime.value) {
      const endTime = new Date()
      durationSec = Math.floor((endTime - exerciseActualStartTime.value) / 1000)
    }
    
    // Call API to update exercise attempt
    if (currentExerciseAttempt.value && currentExerciseAttempt.value.id) {
      console.log('📡 Updating exercise attempt...')
      const submittedAt = new Date().toISOString()
      
      const updateResponse = await updateUserExerciseAttempt(
        currentExerciseAttempt.value.id,
        submittedAt,
        rawScore,
        durationSec
      )
      
      if (updateResponse.code === 0 && updateResponse.result) {
        console.log('✅ Exercise attempt updated successfully:', updateResponse.result)
        
        // Update current attempt with new data
        currentExerciseAttempt.value = updateResponse.result
      } else {
        throw new Error('Invalid response format from updateUserExerciseAttempt')
      }
    }
    
    // Create or update exercise result
    const scorePercentage = totalQuestions > 0 ? (rawScore / totalQuestions) * 100 : 0
    await createOrUpdateExerciseResult(scorePercentage)
    
    // Complete the exercise
    completeExercise()
    
    showSuccessNotification('Bài tập', `Đã nộp bài tập: ${selectedExercise.value.title}. Điểm: ${rawScore}/${totalQuestions} (${Math.round(scorePercentage)}%)`)
    
  } catch (error) {
    console.error('❌ Error submitting exercise:', error)
    showErrorNotification('Lỗi', 'Không thể nộp bài tập. Vui lòng thử lại.')
  }
}

const startFirstLesson = async () => {
  const currentLessons = getCurrentLessons()
  if (currentLessons.length > 0) {
    // Select first lesson from current lessons
    const firstLesson = currentLessons[0]
    if (firstLesson) {
      selectLesson(firstLesson)
    }
  }
}

const sendMessage = async () => {
  if (!chatMessage.value.trim() || isSendingMessage.value) return
  
  const userMessage = chatMessage.value.trim()
  const messageId = Date.now()
  
  
  // Add user message
  chatMessages.value.push({
    id: messageId,
    type: 'user',
    content: userMessage,
    timestamp: new Date()
  })
  
  // Clear input and show loading state
  chatMessage.value = ''
  isSendingMessage.value = true
  isTyping.value = true
  
  try {
    // Prepare detailed context about current lesson/exercise
    let context = `Người dùng đang học khóa: ${course.value?.title || 'Không xác định'}`
    
    if (selectedLesson.value) {
      context += `\n\n=== THÔNG TIN BÀI HỌC HIỆN TẠI ===`
      context += `\nTiêu đề: ${selectedLesson.value.title}`
      context += `\nThứ tự: Bài học ${selectedLesson.value.orderIndex}`
      
      if (selectedLesson.value.content) {
        context += `\nNội dung bài học: ${selectedLesson.value.content}`
      }
      
      if (selectedLesson.value.durationSec) {
        const minutes = Math.floor(selectedLesson.value.durationSec / 60)
        const seconds = selectedLesson.value.durationSec % 60
        context += `\nThời gian học: ${minutes} phút ${seconds} giây`
      }
      
      // Add lesson progress info
      if (lessonProgress.value) {
        context += `\nTrạng thái: ${lessonProgress.value.status === 'Completed' ? 'Đã hoàn thành' : lessonProgress.value.status === 'InProgress' ? 'Đang học' : 'Chưa bắt đầu'}`
        if (lessonProgress.value.status === 'InProgress' && remainingTime.value > 0) {
          context += `\nThời gian còn lại: ${formattedRemainingTime.value}`
        }
      }
      
      // Add media content info
      if (selectedLesson.value.videoUrl) {
          context += `\nCó video bài học`
      }
      if (selectedLesson.value.audioUrl) {
          context += `\nCó audio bài học`
      }
      if (selectedLesson.value.imageUrl) {
          context += `\nCó hình ảnh minh họa`
      }
      
    } else if (selectedExercise.value) {
      context += `\n\n=== THÔNG TIN BÀI TẬP HIỆN TẠI ===`
      context += `\nTiêu đề: ${selectedExercise.value.title}`
      context += `\nLoại: ${selectedExercise.value.type}`
      context += `\nĐiểm tối đa: ${selectedExercise.value.maxScore}`
      
      if (selectedExercise.value.description) {
        context += `\nMô tả: ${selectedExercise.value.description}`
      }
      
      if (selectedExercise.value.timeLimitSec) {
        const minutes = Math.floor(selectedExercise.value.timeLimitSec / 60)
        const seconds = selectedExercise.value.timeLimitSec % 60
        context += `\nThời gian làm bài: ${minutes} phút ${seconds} giây`
        context += `\nTrạng thái timer: ${isExerciseInProgress.value ? 'Đang chạy' : isExerciseCompleted.value ? 'Đã hết thời gian' : 'Chưa bắt đầu'}`
        if (isExerciseInProgress.value) {
          context += `\nThời gian còn lại: ${formattedExerciseRemainingTime.value}`
        }
      }
      
      // Add exercise questions and answers
      if (exerciseQuestions.value.length > 0) {
        context += `\n\n=== CÂU HỎI VÀ ĐÁP ÁN ===`
        context += `\nSố câu hỏi: ${exerciseQuestions.value.length}`
        
        exerciseQuestions.value.forEach((question, index) => {
          context += `\n\nCâu ${index + 1}: ${question.questionText}`
          context += `\nA. ${question.answerA}`
          context += `\nB. ${question.answerB}`
          context += `\nC. ${question.answerC}`
          context += `\nD. ${question.answerD}`
          context += `\nĐáp án đúng: ${question.correctOption}`
          
          if (question.explanation) {
            context += `\nGiải thích: ${question.explanation}`
          }
          
          if (question.submitted) {
            context += `\nTrạng thái: ${question.isCorrect ? 'Đã trả lời đúng' : 'Đã trả lời sai'}`
            context += `\nĐáp án đã chọn: ${question.selectedAnswer}`
          } else {
            context += `\nTrạng thái: Chưa trả lời`
          }
        })
      }
    }
    
    // Add general course context
    if (courseSections.value.length > 0) {
      context += `\n\n=== THÔNG TIN KHÓA HỌC ===`
      context += `\nSố phần học: ${courseSections.value.length}`
      context += `\nCác phần học: ${courseSections.value.map(s => `${s.orderIndex}. ${s.title}`).join(', ')}`
    }
    
    if (getCurrentLessons().length > 0) {
      context += `\nSố bài học: ${getCurrentLessons().length}`
      const completedLessons = getCurrentLessons().filter(l => l.completed || isLessonCompletedById(l.id)).length
      context += `\nĐã hoàn thành: ${completedLessons}/${getCurrentLessons().length} bài học`
      context += `\nTiến độ: ${Math.round(learningProgress.value)}%`
    }
    
    // Call the new API
    const response = await chatWithAIForCourse(
      courseId.value, // Sử dụng courseId từ route params
      userMessage,
      context
    )
    
    console.log('✅ AI response received:', response)
    
    // Create AI response message with complete content
    const aiMessageId = messageId + 1
    const aiMessage = {
      id: aiMessageId,
      type: 'ai',
      content: response || 'Xin lỗi, tôi không thể trả lời câu hỏi này.',
      timestamp: new Date()
    }
    
    chatMessages.value.push(aiMessage)
    isTyping.value = false
    
  } catch (error) {
    isTyping.value = false
    
    // Create error message
    const aiMessageId = messageId + 1
    const errorMessage = {
      id: aiMessageId,
      type: 'ai',
      content: 'Xin lỗi, đã có lỗi xảy ra khi xử lý tin nhắn của bạn. Vui lòng thử lại sau.',
      timestamp: new Date(),
      error: true
    }
    
    chatMessages.value.push(errorMessage)
    showErrorNotification('Lỗi AI Assistant', 'Không thể gửi tin nhắn đến AI trợ lý')
  } finally {
    isSendingMessage.value = false
  }
}

// Format message content (enhanced markdown to HTML)
const formatMessage = (content) => {
  if (!content) return '';
  
  return content
    // Code blocks (triple backticks)
    .replace(/```([\s\S]*?)```/g, '<pre class="bg-gray-100 p-3 rounded-lg text-sm overflow-auto border border-gray-200 my-2"><code class="text-gray-800">$1</code></pre>')
    // Inline code
    .replace(/`([^`]+)`/g, '<code class="bg-gray-200 px-2 py-1 rounded text-sm font-mono text-gray-800">$1</code>')
    // Bold text
    .replace(/\*\*(.*?)\*\*/g, '<strong class="font-semibold text-gray-900">$1</strong>')
    // Italic text
    .replace(/\*(.*?)\*/g, '<em class="italic text-gray-700">$1</em>')
    // Headers
    .replace(/^### (.*$)/gm, '<h3 class="text-lg font-semibold text-gray-900 mt-4 mb-2">$1</h3>')
    .replace(/^## (.*$)/gm, '<h2 class="text-xl font-semibold text-gray-900 mt-4 mb-2">$1</h2>')
    .replace(/^# (.*$)/gm, '<h1 class="text-2xl font-bold text-gray-900 mt-4 mb-2">$1</h1>')
    // Line breaks
    .replace(/\n/g, '<br>')
    // Handle bullet points with better styling
    .replace(/^• (.*$)/gm, '<div class="flex items-start gap-2 my-1"><span class="text-blue-600 mt-1">•</span><span class="text-gray-700">$1</span></div>')
    .replace(/^- (.*$)/gm, '<div class="flex items-start gap-2 my-1"><span class="text-blue-600 mt-1">-</span><span class="text-gray-700">$1</span></div>')
    // Numbered lists
    .replace(/^(\d+)\. (.*$)/gm, '<div class="flex items-start gap-2 my-1"><span class="text-blue-600 font-medium mt-1">$1.</span><span class="text-gray-700">$2</span></div>')
}

// Auto scroll chat to bottom
const chatContainer = ref(null)
const scrollToBottom = () => {
  if (chatContainer.value) {
    setTimeout(() => {
      chatContainer.value.scrollTop = chatContainer.value.scrollHeight
    }, 100)
  }
}

// Watch for new messages to auto-scroll
watch(chatMessages, scrollToBottom, { deep: true })

// Clear chat history
const clearChat = () => {
  // Reset conversation ID cho khóa học này
  resetCourseConversation(courseId.value)
  
  chatMessages.value = [
    {
      id: 1,
      type: 'ai',
      content: 'Xin chào! Tôi là AI trợ lý học tập thông minh. Tôi có thể:\n\n📚 **Giải thích bài học**: Phân tích chi tiết nội dung bài học hiện tại\n🎯 **Hỗ trợ bài tập**: Giải thích đáp án và cách làm bài tập\n📝 **Tóm tắt kiến thức**: Tổng hợp nội dung đã học\n💡 **Gợi ý học tập**: Đưa ra lộ trình học hiệu quả\n❓ **Trả lời câu hỏi**: Giải đáp mọi thắc mắc về khóa học\n\nHãy chọn một bài học hoặc bài tập để tôi có thể hỗ trợ bạn tốt nhất!',
      timestamp: new Date()
    }
  ]
  showSuccessNotification('Chatbot', 'Đã xóa lịch sử chat và tạo cuộc trò chuyện mới')
}

// Save chat messages to localStorage
const saveChatHistory = () => {
  const storageKey = `courseLearning_chatMessages_${courseId.value}`
  safeLocalStorage.setItem(storageKey, JSON.stringify(chatMessages.value))
}

// Load chat messages from localStorage
const loadChatHistory = () => {
  const storageKey = `courseLearning_chatMessages_${courseId.value}`
      const saved = safeLocalStorage.getItem(storageKey)
  if (saved) {
    try {
      const parsed = JSON.parse(saved)
      if (parsed.length > 0) {
        chatMessages.value = parsed
      }
    } catch (error) {
    }
  }
}

// Watch chat messages to save automatically
watch(chatMessages, saveChatHistory, { deep: true })

const goBack = () => {
  router.push(`/course/${route.params.courseId}`)
}

const handleLogout = () => {
  removeToken()
  userStore.clearUser()
  router.push('/login')
}

const handleNotificationClick = (notification) => {
  notificationStore.markAsRead(notification.id)
}

const handleMarkAllRead = () => {
  notificationStore.markAllAsRead()
}

const handleViewAllNotifications = () => {
}

const toggleNotifications = () => {
}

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

// Helper function to handle data fetch errors
const handleDataFetchError = (error, context = '') => {
  // Only show toast if explicitly enabled
  if (showDataFetchErrors.value) {
    showErrorNotification('Lỗi tải dữ liệu', `Không thể tải ${context}`)
  }
}

// Exercise question methods
const selectAnswer = (questionId, answerId) => {
  const question = exerciseQuestions.value.find(q => q.id === questionId)
  if (question) {
    question.selectedAnswer = answerId
  }
}

// Toggle selection for MULTI_CHOICE
const toggleMultiAnswer = (question, answerId) => {
  if (!question.selectedAnswers) {
    question.selectedAnswers = []
  }
  const idx = question.selectedAnswers.indexOf(answerId)
  if (idx >= 0) {
    question.selectedAnswers.splice(idx, 1)
  } else {
    question.selectedAnswers.push(answerId)
  }
}

const canSubmitQuestion = (question) => {
  if (!isExerciseInProgress.value) return false
  if (question.questionType === 'FILL_IN_BLANK') {
    return !!(question.fillAnswerText && String(question.fillAnswerText).trim())
  }
  if (question.questionType === 'OPEN_ENDED') {
    return !!(question.longText && String(question.longText).trim())
  }
  if (question.questionType === 'MULTI_CHOICE') {
    return Array.isArray(question.selectedAnswers) && question.selectedAnswers.length > 0
  }
  const hasSelectedAnswer = question.selectedAnswer && ['A', 'B', 'C', 'D', 'E', 'F', 'G'].includes(question.selectedAnswer)
  return hasSelectedAnswer
}

const submitQuestion = async (questionId) => {
  const question = exerciseQuestions.value.find(q => q.id === questionId)
  if (question && canSubmitQuestion(question)) {
    try {
      let isCorrect = false
      let scoreEarned = 0
      let userAnswerText = ''

      if (question.questionType === 'FILL_IN_BLANK') {
        userAnswerText = String(question.fillAnswerText || '').trim()
        const answers = exerciseAnswers.value[question.id] || []
        const correctAns = answers.find(a => a.correct)
        const normalize = (s) => String(s || '').trim().toLowerCase()
        // Compare with any answer content that is correct; fallback to first correct
        isCorrect = !!correctAns && normalize(userAnswerText) === normalize(correctAns.answerText)
        scoreEarned = isCorrect ? (question.scoreWeight || 1) : 0
      } else if (question.questionType === 'MULTI_CHOICE') {
        const selected = Array.isArray(question.selectedAnswers) ? question.selectedAnswers : []
        const correct = (question.correctOptions || [])
        const setEq = (a, b) => a.length === b.length && a.every(x => b.includes(x))
        isCorrect = setEq(selected.slice().sort(), correct.slice().sort())
        scoreEarned = isCorrect ? (question.scoreWeight || 1) : 0
        userAnswerText = selected.join(', ')
      } else if (question.questionType === 'OPEN_ENDED') {
        userAnswerText = String(question.longText || '').trim()
        isCorrect = false
        scoreEarned = 0
      } else {
        // SINGLE_CHOICE, TRUE_FALSE, fallback
        isCorrect = question.selectedAnswer === question.correctOption
        scoreEarned = isCorrect ? (question.scoreWeight || 1) : 0
        userAnswerText = getSelectedAnswerText(question)
      }
      
      await createOrUpdateQuestionAttempt(
        questionId,
        userAnswerText,
        isCorrect,
        scoreEarned
      )
      
      question.submitted = true
      question.isCorrect = isCorrect
      
      showSuccessNotification(
        'Bài tập', 
        isCorrect ? 'Chính xác! Bạn đã trả lời đúng.' : 'Chưa chính xác. Hãy thử lại!'
      )
    } catch (error) {
      console.error('❌ Error submitting question:', error)
      showErrorNotification('Lỗi', 'Không thể nộp câu trả lời. Vui lòng thử lại.')
    }
  }
}

// Helper function to get selected answer text
const getSelectedAnswerText = (question) => {
  if (!question.selectedAnswer) return ''
  
  switch (question.selectedAnswer) {
    case 'A': return question.answerA || (exerciseAnswers.value[question.id]?.[0]?.answerText)
    case 'B': return question.answerB || (exerciseAnswers.value[question.id]?.[1]?.answerText)
    case 'C': return question.answerC || (exerciseAnswers.value[question.id]?.[2]?.answerText)
    case 'D': return question.answerD || (exerciseAnswers.value[question.id]?.[3]?.answerText)
    default: return question.selectedAnswer
  }
}

// Watchers to save state to localStorage


watch(expandedLessons, (newLessons) => {
  safeLocalStorage.setItem('courseLearning_expandedLessons', JSON.stringify(newLessons))
}, { deep: true })

watch(lessons, (newLessons) => {
  safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(newLessons))
}, { deep: true })

watch(exercises, (newExercises) => {
  safeLocalStorage.setItem('courseLearning_exercises', JSON.stringify(newExercises))
}, { deep: true })

watch(exerciseStates, (newStates) => {
  safeLocalStorage.setItem('courseLearning_exerciseStates', JSON.stringify(newStates))
}, { deep: true })


watch(selectedLesson, (newLesson) => {
  if (newLesson) {
    safeLocalStorage.setItem('courseLearning_selectedLesson', JSON.stringify(newLesson))
  } else {
    safeLocalStorage.removeItem('courseLearning_selectedLesson')
  }
})

watch(selectedExercise, (newExercise) => {
  if (newExercise) {
    safeLocalStorage.setItem('courseLearning_selectedExercise', JSON.stringify(newExercise))
  } else {
    safeLocalStorage.removeItem('courseLearning_selectedExercise')
  }
})

// Watch lesson state to ensure persistence (simplified)
watch([isLessonInProgress, canCompleteLesson], ([inProgress, canComplete]) => {

})

// Watch for lessonProgress changes to update lesson completion status
watch(lessonProgress, (newProgress) => {
  if (newProgress && selectedLesson.value && newProgress.status === 'Completed') {
    // Ensure lesson is marked as completed in the lessons array
    const lessonIndex = lessons.value.findIndex(l => l.id === selectedLesson.value.id)
    if (lessonIndex !== -1 && !lessons.value[lessonIndex].completed) {
      lessons.value[lessonIndex].completed = true
      safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
    }
  }
}, { deep: true })

// Watch learning progress for milestone achievements
let previousProgress = 0
watch(learningProgress, (newProgress, oldProgress) => {
  const currentProgress = Math.round(newProgress)
  const previousProgressRounded = Math.round(oldProgress || 0)
  
  // Check for milestone achievements (25%, 50%, 75%, 100%)
  const milestones = [25, 50, 75, 100]
  const achievedMilestone = milestones.find(milestone => 
    currentProgress >= milestone && previousProgressRounded < milestone
  )
  
  if (achievedMilestone) {
    let message = ''
    let type = 'success'
    
    switch (achievedMilestone) {
      case 25:
        message = '🎯 Khởi đầu tuyệt vời! Bạn đã hoàn thành 25% khóa học.'
        break
      case 50:
        message = '🔥 Bạn đã vượt qua nửa chặng đường! 50% khóa học đã hoàn thành.'
        break
      case 75:
        message = '⭐ Xuất sắc! Bạn đã hoàn thành 75% khóa học.'
        break
      case 100:
        message = '🎉 Chúc mừng! Bạn đã hoàn thành toàn bộ khóa học!'
        type = 'achievement'
        break
    }
    
    if (message) {
      showSuccessNotification('Mốc quan trọng', message)
    }
  }
  
  previousProgress = currentProgress
})

// Debug helper function
const debugLocalStorage = () => {
  
  // Check the exact key we should be looking for
  const expectedKey = `lesson_progress_${route.params.courseId}_${selectedSection.value}_${selectedLesson.value}`
  console.log('Expected progress key:', expectedKey)
  
  console.log('Selected lesson:', safeLocalStorage.getItem('courseLearning_selectedLesson'))
  console.log('Selected section:', safeLocalStorage.getItem('courseLearning_selectedSection'))
  console.log('Selected exercise:', safeLocalStorage.getItem('courseLearning_selectedExercise'))
  
  // Check ALL localStorage items that might be lesson progress
  for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i)
    if (key && (key.includes('lesson') || key.includes('course') || key.includes('section'))) {
      const value = localStorage.getItem(key)
      console.log(`Found key: ${key}`)
      
      if (key === expectedKey) {
        console.log('✅ FOUND MATCHING PROGRESS KEY!')
      }
      
      try {
        const parsed = JSON.parse(value)
        console.log(`  Value:`, {
          status: parsed.status,
          remainingSeconds: parsed.remainingSeconds,
          currentTime: parsed.currentTime,
          startedAt: parsed.startedAt
        })
      } catch (e) {
        console.log(`  Raw value:`, value)
      }
    }
  }
}

// Debug timer state function
const debugTimerState = () => {
  console.log('=== TIMER STATE DEBUG ===')
  console.log('selectedLesson:', selectedLesson.value?.title)
  console.log('isLessonInProgress:', isLessonInProgress.value)
  console.log('lessonProgress:', lessonProgress.value)
  console.log('remainingTime:', remainingTime.value)
  console.log('lessonDuration:', lessonDuration.value)
  console.log('formattedRemainingTime:', formattedRemainingTime.value)
  console.log('lessonProgressPercentage:', lessonProgressPercentage.value)
  console.log('canCompleteLesson:', canCompleteLesson.value)
  console.log('lessonTimer:', lessonTimer.value)
  console.log('========================')
}

// Debug exercise state function
const debugExerciseState = () => {
  console.log('=== EXERCISE STATE DEBUG ===')
  console.log('selectedExercise:', selectedExercise.value?.title)
  console.log('isExerciseInProgress:', isExerciseInProgress.value)
  console.log('isExerciseCompleted:', isExerciseCompleted.value)
  console.log('currentExerciseAttempt:', currentExerciseAttempt.value)
  console.log('currentExerciseResult:', currentExerciseResult.value)
  console.log('exerciseAttemptsCount:', exerciseAttemptsCount.value)
  console.log('questionAttempts:', questionAttempts.value)
  console.log('exerciseActualStartTime:', exerciseActualStartTime.value)
  console.log('exerciseQuestions.length:', exerciseQuestions.value.length)
  console.log('exerciseTimer:', exerciseTimer.value)
  console.log('exerciseDuration:', exerciseDuration.value)
  console.log('exerciseRemainingTime:', exerciseRemainingTime.value)
  console.log('canSubmitAllAnswers:', canSubmitAllAnswers.value)
  
  // Calculate current duration if exercise is in progress
  if (exerciseActualStartTime.value && isExerciseInProgress.value) {
    const currentDuration = Math.floor((new Date() - exerciseActualStartTime.value) / 1000)
    console.log('Current duration (seconds):', currentDuration)
  }
  
  // Show exercise results if completed
  if (isExerciseCompleted.value && exerciseQuestions.value.length > 0) {
    const correctAnswers = exerciseQuestions.value.filter(q => q.submitted && q.isCorrect).length
    const totalQuestions = exerciseQuestions.value.length
    const scorePercentage = totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0
    console.log('Exercise Results:')
    console.log('  Correct answers:', correctAnswers)
    console.log('  Total questions:', totalQuestions)
    console.log('  Score percentage:', Math.round(scorePercentage) + '%')
  }
  
  console.log('============================')
}

// Make it available globally for debugging
window.debugCourseLearning = debugLocalStorage
window.debugTimerState = debugTimerState
window.debugExerciseState = debugExerciseState

// Function to restore state from localStorage
const restoreState = async () => {
  try {
    // Debug localStorage first
    debugLocalStorage()
    
    // Set flag to indicate we're restoring state
    const isRestoring = ref(true)
    
    // Load exercises from localStorage first
    const savedExercises = safeLocalStorage.getItem('courseLearning_exercises')
    if (savedExercises) {
      try {
        exercises.value = JSON.parse(savedExercises)
      } catch (error) {
        exercises.value = []
      }
    }
    
    // Clear all selected states first to avoid conflicts
    selectedExercise.value = null
    selectedLesson.value = null
    
    // Check what was the last selected item and restore it
    // Priority: Check which one exists and restore that state
    
    let restored = false
    
    // Check if exercise was selected
    const savedExercise = safeLocalStorage.getItem('courseLearning_selectedExercise')
    
    if (savedExercise && !restored) {
      try {
        const exercise = JSON.parse(savedExercise)
        // Persist selection regardless of current in-memory list; add to list if missing for UI highlight
        if (!exercises.value.some(e => e.id === exercise.id)) {
          exercises.value = [...exercises.value, exercise]
        }
        selectedExercise.value = exercise
        selectedLesson.value = null
        
        // Ensure the parent lesson is expanded so the selected exercise is visible
        if (exercise.lessonId && !expandedLessons.value.includes(exercise.lessonId)) {
          expandedLessons.value = [...expandedLessons.value, exercise.lessonId]
        }

        // Always load exercise details when restoring (ensure fresh data)
        exerciseStates.value[exercise.id] = 'loading'
        try {
          await fetchExerciseDetails(exercise.id)
          exerciseStates.value[exercise.id] = 'loaded'
        } catch (error) {
          exerciseStates.value[exercise.id] = 'error'
        }
        
        restored = true
      } catch (error) {
        // keep saved key as-is to try next reload
      }
    }

    // Check if lesson was selected (only if no exercise was restored)
    const savedLesson = safeLocalStorage.getItem('courseLearning_selectedLesson')
    
    if (savedLesson && !restored) {
      try {
      const lesson = JSON.parse(savedLesson)
      // Add to lessons list if missing for UI highlight
      if (!lessons.value.some(l => l.id === lesson.id)) {
        lessons.value = [...lessons.value, lesson]
      }
      selectedLesson.value = lesson
      selectedExercise.value = null
        
        // Expand lesson section if collapsed so it is visible in sidebar
        if (!expandedLessons.value.includes(lesson.id)) {
          expandedLessons.value = [...expandedLessons.value, lesson.id]
        }

        // Try to restore lesson progress if it exists
        // Check both new and old key formats for backward compatibility
        const oldProgressKey = `lessonProgress_${lesson.id}`
        
        let savedProgress = safeLocalStorage.getItem(oldProgressKey)
        let hasExistingProgress = false
        
        if (savedProgress && savedProgress !== 'null') {
          try {
            const progress = JSON.parse(savedProgress)
            lessonProgress.value = progress
            hasExistingProgress = true
            
            // Always set lesson duration first
            const duration = lesson.durationSec || 300
            lessonDuration.value = duration
            
            // Check if lesson was in progress and restore timer
            if (progress.status === 'InProgress' && progress.startedAt) {
              
              // Calculate remaining time based on elapsed time since start
              const startTime = new Date(progress.startedAt).getTime()
              const currentTime = new Date().getTime()
              const elapsed = Math.floor((currentTime - startTime) / 1000)
              const calculated = Math.max(0, duration - elapsed)
              
              if (calculated > 0) {
                // Lesson is still in progress
                remainingTime.value = calculated
                isLessonInProgress.value = true
                canCompleteLesson.value = false
                
                // Start timer with calculated time
                startLessonTimer()
      } else {
                // Time expired
                remainingTime.value = 0
                isLessonInProgress.value = true
                canCompleteLesson.value = true
              }
            } else if (progress.status === 'Completed') {
              // Lesson is completed
              isLessonInProgress.value = false
              canCompleteLesson.value = false
              remainingTime.value = 0
              
              // Mark lesson as completed in the lessons array
              const lessonIndex = lessons.value.findIndex(l => l.id === lesson.id)
              if (lessonIndex !== -1) {
                lessons.value[lessonIndex].completed = true
                safeLocalStorage.setItem('courseLearning_lessons', JSON.stringify(lessons.value))
              }
            } else {
              // Progress exists but not in expected state, start fresh
              hasExistingProgress = false
            }
          } catch (error) {
            hasExistingProgress = false
          }
        }
        
        // If no existing progress, keep selection without auto-starting
        if (!hasExistingProgress) {
          lessonDuration.value = lesson.durationSec || 300
          remainingTime.value = lessonDuration.value
          isLessonInProgress.value = false
          canCompleteLesson.value = false
          lessonProgress.value = null
        }
        
        restored = true
      } catch (error) {
        // keep saved key as-is to try next reload
      }
    }

    
    isRestoring.value = false


    // Restore expanded lessons and fetch exercises if needed
    if (expandedLessons.value.length > 0) {
      // Fetch exercises for expanded lessons that don't have exercises loaded
      for (const lessonId of expandedLessons.value) {
        const lessonExercises = exercises.value.filter(e => e.lessonId === lessonId)
        if (lessonExercises.length === 0) {
          // Fetch exercises for this lesson if not already loaded
          await fetchExercisesForLesson(lessonId)
        }
      }
    }
  } catch (error) {
    // Clear corrupted localStorage data
    safeLocalStorage.removeItem('courseLearning_selectedLesson')
    safeLocalStorage.removeItem('courseLearning_selectedExercise')
    safeLocalStorage.removeItem('courseLearning_lessons')
  }
}

// Lifecycle
onMounted(async () => {
  // Initialize user data if not already loaded
  if (!userStore.user && !userStore.isLoading) {
    await userStore.initializeUser()
  }
  
  // Load chat history
  loadChatHistory()
  
  // Log conversation ID
  if (courseId.value) {
    const convId = getCourseConversationId(courseId.value)
  }
  
  // Fetch course data
  await fetchCourseData()
  
  // Restore state after data is loaded
  restoreState()
  
  // Keep selection on reload: do not clear selected lesson/exercise on beforeunload
  const handleBeforeUnload = () => {}
  window.addEventListener('beforeunload', handleBeforeUnload)
  window._courseCleanup = handleBeforeUnload
})

// Cleanup on unmount
onUnmounted(() => {
  // Stop lesson timer if running (don't clear progress data)
  stopLessonProgress(false)
  
  // Stop exercise timer if running
  stopExerciseTimer()
  
  // Remove beforeunload event listener
  if (window._courseCleanup) {
    window.removeEventListener('beforeunload', window._courseCleanup)
    delete window._courseCleanup
  }
  
  // Keep selected lesson/exercise persisted across reloads
})
</script>

<style scoped>
/* Prevent body scroll */
html, body {
  height: 100%;
  overflow: hidden;
}
/* Custom scrollbar for sidebar */
.overflow-y-auto::-webkit-scrollbar {
  width: 8px;
}

.overflow-y-auto::-webkit-scrollbar-track {
  background: #f8fafc;
  border-radius: 4px;
}

.overflow-y-auto::-webkit-scrollbar-thumb {
  background: #cbd5e1;
  border-radius: 4px;
  border: 2px solid #f8fafc;
}

.overflow-y-auto::-webkit-scrollbar-thumb:hover {
  background: #94a3b8;
}

.overflow-y-auto::-webkit-scrollbar-thumb:active {
  background: #64748b;
}

/* Firefox scrollbar */
.overflow-y-auto {
  scrollbar-width: thin;
  scrollbar-color: #cbd5e1 #f8fafc;
}

/* Ensure proper scrolling behavior */
.overflow-y-auto {
  scroll-behavior: smooth;
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}

/* Additional scroll improvements */
.left-sidebar .overflow-y-auto,
.right-sidebar .overflow-y-auto {
  overscroll-behavior: contain;
}

/* Ensure content doesn't overflow */
.left-sidebar,
.right-sidebar {
  overflow: hidden;
}

/* Fixed width for sidebars */
.left-sidebar {
  width: 320px; /* w-80 = 20rem = 320px */
  min-width: 320px;
  max-width: 320px;
  height: 100%;
  overflow: hidden;
}

.right-sidebar {
  width: 320px; /* w-80 = 20rem = 320px */
  min-width: 320px;
  max-width: 320px;
  height: 100%;
  overflow: hidden;
}

/* Responsive adjustments */
@media (max-width: 1400px) {
  .left-sidebar,
  .right-sidebar {
    width: 280px;
    min-width: 280px;
    max-width: 280px;
  }
}

@media (max-width: 1200px) {
  .left-sidebar,
  .right-sidebar {
    width: 260px;
    min-width: 260px;
    max-width: 260px;
  }
}

@media (max-width: 1024px) {
  .left-sidebar {
    width: 240px;
    min-width: 240px;
    max-width: 240px;
  }
  
  .right-sidebar {
    display: none; /* Hide AI sidebar on smaller screens */
  }
}

/* Main content scrollbar styling */
.main-content-scroll::-webkit-scrollbar {
  width: 10px;
}

.main-content-scroll::-webkit-scrollbar-track {
  background: #f1f5f9;
  border-radius: 6px;
  margin: 4px;
}

.main-content-scroll::-webkit-scrollbar-thumb {
  background: #cbd5e1;
  border-radius: 6px;
  border: 2px solid #f1f5f9;
  transition: background-color 0.2s ease;
}

.main-content-scroll::-webkit-scrollbar-thumb:hover {
  background: #94a3b8;
}

.main-content-scroll::-webkit-scrollbar-thumb:active {
  background: #64748b;
}

/* Firefox scrollbar for main content */
.main-content-scroll {
  scrollbar-width: thin;
  scrollbar-color: #cbd5e1 #f1f5f9;
}

/* Ensure proper scrolling behavior for main content */
.main-content-scroll {
  scroll-behavior: smooth;
  overscroll-behavior: contain;
}


/* Ensure main content area takes full height */
.flex-1 {
  min-height: 0; /* Important for flexbox to work properly */
}

/* Additional improvements for main content area */
.main-content-scroll {
  /* Ensure content flows properly */
  overflow-x: hidden;
}

/* Improve content layout within scroll area */
.main-content-scroll > div {
  /* Ensure content doesn't overflow horizontally */
  max-width: 100%;
  word-wrap: break-word;
}

/* Smooth scrolling for anchor links */
.main-content-scroll {
  scroll-padding-top: 20px;
}

/* Lesson item layout improvements */
.lesson-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 8px;
  border-radius: 6px;
  transition: all 0.2s ease;
}

.lesson-item:hover {
  background-color: #f3f4f6;
}

.lesson-icon {
  flex-shrink: 0;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 500;
}

.lesson-content {
  flex: 1;
  min-width: 0;
  overflow: hidden;
}

.lesson-title {
  font-size: 14px;
  font-weight: 500;
  color: #374151;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  margin-bottom: 2px;
}

.lesson-subtitle {
  font-size: 12px;
  color: #6b7280;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

/* Exercise item layout improvements */
.exercise-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.exercise-item:hover {
  background-color: #f9fafb;
}

.exercise-icon {
  flex-shrink: 0;
  width: 20px;
  height: 20px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 10px;
}

.exercise-content {
  flex: 1;
  min-width: 0;
  overflow: hidden;
}

.exercise-title {
  font-size: 12px;
  font-weight: 500;
  color: #374151;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  margin-bottom: 1px;
}

.exercise-subtitle {
  font-size: 10px;
  color: #6b7280;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

/* Chat message improvements */
.right-sidebar .max-w-64 {
  max-width: 16rem; /* 256px */
  word-wrap: break-word;
  overflow-wrap: break-word;
}

/* Chat input improvements */
.right-sidebar input {
  font-size: 13px;
}

.right-sidebar button {
  font-size: 13px;
}

/* Quick action buttons improvements */
.right-sidebar .text-xs {
  font-size: 11px;
  line-height: 1.2;
}

/* Ensure chat messages don't overflow */
.right-sidebar .whitespace-pre-wrap {
  word-break: break-word;
  overflow-wrap: break-word;
  white-space: pre-wrap;
}
</style>
