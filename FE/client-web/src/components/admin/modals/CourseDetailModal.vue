<template>
     <div v-if="show" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 p-4">
     <div class="bg-white rounded-lg shadow-xl max-w-6xl w-full max-h-[90vh] flex flex-col">
      <!-- Header -->
      <div class="flex items-center justify-between p-6 border-b border-gray-200">
        <div class="flex items-center space-x-3">
          <h2 class="text-xl font-semibold text-gray-900">
            Chi tiết khóa học
          </h2>
          <span v-if="course" class="px-2 py-1 text-xs font-medium rounded-full"
            :class="course.published ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800'">
            {{ course.published ? 'Đang hoạt động' : 'Không hoạt động' }}
          </span>
        </div>
                 <div class="flex items-center space-x-2">
          <button 
            @click="$emit('edit', course?.id)" 
            class="px-4 py-2 text-sm font-medium text-teal-600 bg-teal-50 rounded-md hover:bg-teal-100"
          >
            Chỉnh sửa
          </button>
          <button 
            @click="closeModal" 
            class="p-2 text-gray-400 hover:text-gray-600"
          >
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
      </div>

             <!-- Content -->
       <div class="flex flex-1 overflow-hidden">
         <!-- Left Sidebar - Course Structure -->
         <div class="w-80 bg-gray-50 border-r border-gray-200 overflow-y-auto">
          <div class="p-4">
            <h3 class="text-sm font-medium text-gray-900 mb-4">Cấu trúc khóa học</h3>
            
            <!-- Course Info -->
            <div class="mb-6">
              <div class="flex items-center space-x-2 mb-2">
                <svg class="w-4 h-4 text-teal-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
                </svg>
                <span class="text-sm font-medium text-gray-900">Thông tin khóa học</span>
              </div>
              <div class="pl-6 space-y-1">
                <div class="text-xs text-gray-600">Tiêu đề: {{ course?.title || 'N/A' }}</div>
                <div class="text-xs text-gray-600">Chủ đề: {{ course?.theme || 'N/A' }}</div>
                <div class="text-xs text-gray-600">Cấp độ: {{ course?.level || 'N/A' }}</div>
              </div>
            </div>

                         <!-- Course Sections -->
             <div class="mb-6">
               <div class="flex items-center space-x-2 mb-2">
                 <svg class="w-4 h-4 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                   <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"></path>
                 </svg>
                 <span class="text-sm font-medium text-gray-900">Chương học ({{ courseSections.length }})</span>
               </div>
               
               <!-- Loading State -->
               <div v-if="isLoadingSections" class="pl-6">
                 <div class="flex items-center space-x-2 text-xs text-gray-500">
                   <svg class="animate-spin h-3 w-3 text-blue-600" fill="none" viewBox="0 0 24 24">
                     <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                     <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                   </svg>
                   <span>Đang tải chương học...</span>
                 </div>
               </div>
               
               <!-- Error State -->
               <div v-else-if="sectionsError" class="pl-6">
                 <div class="text-xs text-red-500">{{ sectionsError }}</div>
                 <button @click="fetchCourseSections(props.course?.id)" class="text-xs text-blue-600 hover:text-blue-800 mt-1">
                   Thử lại
                 </button>
               </div>
               
               <!-- Sections List -->
               <div v-else class="pl-6 space-y-2">
                                   <div 
                    v-for="(section, index) in courseSections" 
                    :key="section.id"
                    class="group relative"
                  >
                    <div
                      @click="selectSection(section)"
                      class="cursor-pointer p-2 rounded-md hover:bg-blue-50 transition-colors"
                      :class="selectedSection?.id === section.id ? 'bg-blue-100' : ''"
                    >
                      <div class="flex items-center space-x-2">
                        <div class="w-5 h-5 bg-blue-600 text-white rounded-full flex items-center justify-center text-xs font-medium">
                          {{ index + 1 }}
                        </div>
                        <div class="text-xs font-medium text-gray-900">{{ section.title }}</div>
                      </div>
                    </div>
                  </div>
                 
                 <!-- Empty State -->
                 <div v-if="courseSections.length === 0" class="text-xs text-gray-500 py-2">
                   Chưa có chương học nào
                 </div>
               </div>
             </div>

                         <!-- Lessons -->
             <div v-if="selectedSection" class="mb-6">
               <div class="flex items-center space-x-2 mb-2">
                 <svg class="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                   <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                 </svg>
                 <span class="text-sm font-medium text-gray-900">Bài học ({{ lessons.length }})</span>
               </div>
               
               <!-- Loading State -->
               <div v-if="isLoadingLessons" class="pl-6">
                 <div class="flex items-center space-x-2 text-xs text-gray-500">
                   <svg class="animate-spin h-3 w-3 text-green-600" fill="none" viewBox="0 0 24 24">
                     <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                     <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                   </svg>
                   <span>Đang tải bài học...</span>
                 </div>
               </div>
               
               <!-- Error State -->
               <div v-else-if="lessonsError" class="pl-6">
                 <div class="text-xs text-red-500">{{ lessonsError }}</div>
                 <button @click="fetchLessons(selectedSection.id)" class="text-xs text-green-600 hover:text-green-800 mt-1">
                   Thử lại
                 </button>
               </div>
               
               <!-- Lessons List -->
               <div v-else class="pl-6 space-y-2">
                                   <div 
                    v-for="(lesson, index) in lessons" 
                    :key="lesson.id"
                    class="group relative"
                  >
                    <div
                      @click="selectLesson(lesson)"
                      class="cursor-pointer p-2 rounded-md hover:bg-green-50 transition-colors"
                      :class="selectedLesson?.id === lesson.id ? 'bg-green-100' : ''"
                    >
                      <div class="flex items-center space-x-2">
                        <div class="w-4 h-4 bg-green-600 text-white rounded-full flex items-center justify-center text-xs font-medium">
                          {{ index + 1 }}
                        </div>
                        <div class="text-xs font-medium text-gray-900">{{ lesson.title }}</div>
                      </div>
                    </div>
                    
                  </div>
                 
                 <!-- Empty State -->
                 <div v-if="lessons.length === 0" class="text-xs text-gray-500 py-2">
                   Chưa có bài học nào
                 </div>
               </div>
             </div>

            <!-- Exercises -->
            <div v-if="selectedLesson" class="mb-6">
              <div class="flex items-center space-x-2 mb-2">
                <svg class="w-4 h-4 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v10a2 2 0 002 2h8a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"></path>
                </svg>
                <span class="text-sm font-medium text-gray-900">Bài tập ({{ exercises.length }})</span>
              </div>
              
              <!-- Loading State -->
              <div v-if="isLoadingExercises" class="pl-6">
                <div class="flex items-center space-x-2 text-xs text-gray-500">
                  <svg class="animate-spin h-3 w-3 text-purple-600" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  <span>Đang tải bài tập...</span>
                </div>
              </div>
              
              <!-- Error State -->
              <div v-else-if="exercisesError" class="pl-6">
                <div class="text-xs text-red-500">{{ exercisesError }}</div>
                <button @click="fetchExercises(selectedLesson.id)" class="text-xs text-purple-600 hover:text-purple-800 mt-1">
                  Thử lại
                </button>
              </div>
              
              <!-- Exercises List -->
              <div v-else class="pl-6 space-y-2">
                                  <div 
                    v-for="(exercise, index) in exercises" 
                    :key="exercise.id"
                    class="group relative"
                  >
                    <div
                      @click="selectExercise(exercise)"
                      class="cursor-pointer p-2 rounded-md hover:bg-purple-50 transition-colors"
                      :class="selectedExercise?.id === exercise.id ? 'bg-purple-100' : ''"
                    >
                      <div class="flex items-center space-x-2">
                        <div class="w-4 h-4 bg-purple-600 text-white rounded-full flex items-center justify-center text-xs font-medium">
                          {{ index + 1 }}
                        </div>
                        <div class="flex-1">
                          <div class="text-xs font-medium text-gray-900">{{ exercise.title }}</div>
                          <div class="text-xs text-gray-500">{{ getExerciseTypeName(exercise.type) }}</div>
                        </div>
                      </div>
                    </div>

                  </div>
                
                <!-- Empty State -->
                <div v-if="exercises.length === 0" class="text-xs text-gray-500 py-2">
                  Chưa có bài tập nào
                </div>
              </div>
            </div>
          </div>
        </div>

                 <!-- Right Content Area -->
         <div class="flex-1 overflow-y-auto">
           <div class="p-6 pb-6">
                         <!-- Course Details -->
             <div v-if="!selectedSection && !selectedLesson && !selectedExercise" class="space-y-6">
               <div class="flex items-center justify-between">
                 <h3 class="text-lg font-medium text-gray-900">Thông tin khóa học</h3>
               </div>
               
                               <!-- Course Image -->
                <div class="mb-6">
                  <label class="block text-sm font-medium text-gray-700 mb-2">Hình ảnh khóa học</label>
                  <div class="flex items-center space-x-4">
                                         <div class="relative w-32 h-24">
                       <img 
                         v-if="course?.imageUrl && course.imageUrl !== ''" 
                         :src="course.imageUrl" 
                         :alt="course?.title || 'Course Image'"
                         class="w-full h-full object-cover rounded-lg border border-gray-200"
                         @error="handleImageError"
                       />
                       <div v-else class="w-full h-full bg-gray-100 border-2 border-dashed border-gray-300 rounded-lg flex items-center justify-center">
                        <svg class="w-8 h-8 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
                        </svg>
                      </div>
                                              <!-- Remove button hidden - click image to select new one -->
                    </div>
                  </div>
                </div>
               
                               <div class="space-y-4">
                  <!-- ID -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">ID</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900 font-mono text-sm">{{ course?.id || 'N/A' }}</div>
                  </div>
                  
                  <!-- Title -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ course?.title || 'N/A' }}</div>
                  </div>
                  
                  <!-- Theme -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Chủ đề</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ course?.theme || 'N/A' }}</div>
                  </div>
                  
                  <!-- Description -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ course?.description || 'N/A' }}</div>
                  </div>
                  
                  <!-- Language -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Ngôn ngữ</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ course?.language || 'N/A' }}</div>
                  </div>
                  
                  <!-- Level -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Cấp độ</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ course?.level || 'N/A' }}</div>
                  </div>
                  
                  <!-- Published Status -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Trạng thái</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md">
                      <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium"
                        :class="course?.published ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800'">
                        {{ course?.published ? 'Đang hoạt động' : 'Không hoạt động' }}
                      </span>
                    </div>
                  </div>
                  
                  <!-- Created At -->
                  <div>
                    <label class="block text-sm font-medium text-gray-700 mb-1">Ngày tạo</label>
                    <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">
                      {{ formatDate(course?.createdAt) }}
                    </div>
                  </div>
                </div>
            </div>

            <!-- Section Details -->
            <div v-else-if="selectedSection && !selectedLesson && !selectedExercise" class="space-y-6">
              <div class="flex items-center justify-between">
                <h3 class="text-lg font-medium text-gray-900">Chi tiết chương học</h3>
                <button 
                  @click="resetSelection"
                  class="flex items-center space-x-2 px-3 py-1 text-sm text-blue-600 hover:text-blue-800 hover:bg-blue-50 rounded-md transition-colors"
                >
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                  </svg>
                  <span>Xem thông tin khóa học</span>
                </button>
              </div>
              
              <div class="space-y-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề chương</label>
                  <div v-if="isEditing(selectedSection?.id, 'section')">
                    <input 
                      v-model="editingItem.title" 
                      type="text" 
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    />
                    <div class="flex space-x-2 mt-2">
                      <button
                        @click="saveEdit"
                        :disabled="isSavingEdit"
                        class="px-3 py-1 text-sm text-white bg-teal-600 rounded hover:bg-teal-700 disabled:opacity-50"
                      >
                        {{ isSavingEdit ? 'Đang lưu...' : 'Lưu' }}
                      </button>
                      <button
                        @click="cancelEditing"
                        class="px-3 py-1 text-sm text-gray-600 bg-gray-200 rounded hover:bg-gray-300"
                      >
                        Hủy
                      </button>
                    </div>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedSection?.title || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
                  <div v-if="isEditing(selectedSection?.id, 'section')">
                    <input 
                      v-model="editingItem.orderIndex" 
                      type="number" 
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    />
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedSection?.orderIndex || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Course ID</label>
                  <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedSection?.courseId || 'N/A' }}</div>
                </div>
              </div>
            </div>

            <!-- Lesson Details -->
            <div v-else-if="selectedLesson && !selectedExercise" class="space-y-6">
              <div class="flex items-center justify-between">
                <h3 class="text-lg font-medium text-gray-900">Chi tiết bài học</h3>
                <button 
                  @click="resetSelection"
                  class="flex items-center space-x-2 px-3 py-1 text-sm text-blue-600 hover:text-blue-800 hover:bg-blue-50 rounded-md transition-colors"
                >
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                  </svg>
                  <span>Xem thông tin khóa học</span>
                </button>
              </div>
              
              <div class="space-y-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">ID</label>
                  <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.id || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề bài học</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <input 
                      v-model="editingItem.title" 
                      type="text" 
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    />
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.title || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <textarea 
                      v-model="editingItem.content" 
                      rows="4"
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    ></textarea>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.content || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <input 
                      v-model="editingItem.orderIndex" 
                      type="number" 
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    />
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.orderIndex || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Video</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <div class="space-y-2">
                      <div v-if="editingItem.videoUrl" class="flex items-center space-x-2">
                        <video 
                          :src="editingItem.videoUrl" 
                          class="w-32 h-20 object-cover rounded border"
                          controls
                        ></video>
                        <button
                          @click="editingItem.videoUrl = null"
                          class="p-1 text-red-600 hover:text-red-800 hover:bg-red-50 rounded"
                        >
                          <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                          </svg>
                        </button>
                      </div>
                      <div class="flex items-center space-x-2">
                        <input 
                          type="file" 
                          accept="video/*"
                          @change="handleVideoFileSelect"
                          class="hidden"
                          ref="videoFileInput"
                        />
                        <button
                          @click="$refs.videoFileInput.click()"
                          class="px-3 py-2 text-sm text-blue-600 border border-blue-300 rounded hover:bg-blue-50 transition-colors"
                        >
                          Chọn video
                        </button>
                        <span v-if="editingItem.videoUrl" class="text-xs text-gray-500">Video đã được chọn</span>
                      </div>
                    </div>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">
                    <div v-if="selectedLesson?.videoUrl" class="flex items-center space-x-2">
                      <video 
                        :src="selectedLesson.videoUrl" 
                        class="w-32 h-20 object-cover rounded border"
                        controls
                      ></video>
                      <span class="text-sm text-gray-600">Video hiện tại</span>
                    </div>
                    <div v-else class="text-gray-500">Chưa có video</div>
                  </div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Hình ảnh</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <div class="space-y-2">
                      <div v-if="editingItem.imageUrl" class="flex items-center space-x-2">
                        <img 
                          :src="editingItem.imageUrl" 
                          class="w-32 h-20 object-cover rounded border"
                          alt="Preview"
                        />
                        <button
                          @click="editingItem.imageUrl = null"
                          class="p-1 text-red-600 hover:text-red-800 hover:bg-red-50 rounded"
                        >
                          <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                          </svg>
                        </button>
                      </div>
                      <div class="flex items-center space-x-2">
                        <input 
                          type="file" 
                          accept="image/*"
                          @change="handleImageFileSelect"
                          class="hidden"
                          ref="imageFileInput"
                        />
                        <button
                          @click="$refs.imageFileInput.click()"
                          class="px-3 py-2 text-sm text-blue-600 border border-blue-300 rounded hover:bg-blue-50 transition-colors"
                        >
                          Chọn hình ảnh
                        </button>
                        <span v-if="editingItem.imageUrl" class="text-xs text-gray-500">Hình ảnh đã được chọn</span>
                      </div>
                    </div>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">
                    <div v-if="selectedLesson?.imageUrl" class="flex items-center space-x-2">
                      <img 
                        :src="selectedLesson.imageUrl" 
                        class="w-32 h-20 object-cover rounded border"
                        alt="Current image"
                      />
                      <span class="text-sm text-gray-600">Hình ảnh hiện tại</span>
                    </div>
                    <div v-else class="text-gray-500">Chưa có hình ảnh</div>
                  </div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Audio</label>
                  <div v-if="isEditing(selectedLesson?.id, 'lesson')">
                    <div class="space-y-2">
                      <div v-if="editingItem.audioUrl" class="flex items-center space-x-2">
                        <audio 
                          :src="editingItem.audioUrl" 
                          class="w-64"
                          controls
                        ></audio>
                        <button
                          @click="editingItem.audioUrl = null"
                          class="p-1 text-red-600 hover:text-red-800 hover:bg-red-50 rounded"
                        >
                          <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                          </svg>
                        </button>
                      </div>
                      <div class="flex items-center space-x-2">
                        <input 
                          type="file" 
                          accept="audio/*"
                          @change="handleAudioFileSelect"
                          class="hidden"
                          ref="audioFileInput"
                        />
                        <button
                          @click="$refs.audioFileInput.click()"
                          class="px-3 py-2 text-sm text-blue-600 border border-blue-300 rounded hover:bg-blue-50 transition-colors"
                        >
                          Chọn audio
                        </button>
                        <span v-if="editingItem.audioUrl" class="text-xs text-gray-500">Audio đã được chọn</span>
                      </div>
                    </div>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">
                    <div v-if="selectedLesson?.audioUrl" class="flex items-center space-x-2">
                      <audio 
                        :src="selectedLesson.audioUrl" 
                        class="w-64"
                        controls
                      ></audio>
                      <span class="text-sm text-gray-600">Audio hiện tại</span>
                    </div>
                    <div v-else class="text-gray-500">Chưa có audio</div>
                  </div>
                </div>
                
                <div v-if="isEditing(selectedLesson?.id, 'lesson')" class="flex space-x-2 mt-4">
                  <button
                    @click="saveEdit"
                    :disabled="isSavingEdit"
                    class="px-4 py-2 text-sm text-white bg-teal-600 rounded hover:bg-teal-700 disabled:opacity-50"
                  >
                    {{ isSavingEdit ? 'Đang lưu...' : 'Lưu' }}
                  </button>
                  <button
                    @click="cancelEditing"
                    class="px-4 py-2 text-sm text-gray-600 bg-gray-200 rounded hover:bg-gray-300"
                  >
                    Hủy
                  </button>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Nội dung</label>
                  <textarea 
                    v-if="isEditMode" 
                    v-model="selectedLesson.content" 
                    rows="6"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  ></textarea>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900 whitespace-pre-wrap">{{ selectedLesson?.content || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Thứ tự</label>
                  <input 
                    v-if="isEditMode" 
                    v-model="selectedLesson.orderIndex" 
                    type="number" 
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  />
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.orderIndex || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Section ID</label>
                  <div class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedLesson?.courseSectionId || 'N/A' }}</div>
                </div>
                
                <!-- Media Section -->
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-2">Media</label>
                  <div class="space-y-3">
                    <!-- Video (Priority 1) -->
                    <div v-if="selectedLesson?.videoUrl" class="space-y-3">
                      <div class="flex items-center space-x-3">
                        <div class="w-8 h-8 bg-red-100 rounded-full flex items-center justify-center">
                          <svg class="w-4 h-4 text-red-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14M5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"></path>
                          </svg>
                        </div>
                        <div class="flex-1">
                          <div class="text-sm font-medium text-gray-900">Video</div>
                        </div>
                      </div>
                      <div class="pl-11">
                        <video 
                          :src="selectedLesson.videoUrl" 
                          controls
                          class="w-full max-w-md rounded-lg border border-gray-200 shadow-sm"
                          @error="handleVideoError"
                        >
                          Trình duyệt của bạn không hỗ trợ phát video.
                        </video>
                      </div>
                    </div>
                    
                    <!-- Image (Priority 2 - only if no video) -->
                    <div v-else-if="selectedLesson?.imageUrl" class="space-y-3">
                      <div class="flex items-center space-x-3">
                        <div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center">
                          <svg class="w-4 h-4 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path>
                          </svg>
                        </div>
                        <div class="flex-1">
                          <div class="text-sm font-medium text-gray-900">Hình ảnh</div>
                        </div>
                      </div>
                      <div class="pl-11">
                        <img 
                          :src="selectedLesson.imageUrl" 
                          :alt="selectedLesson.title"
                          class="max-w-md max-h-48 rounded-lg border border-gray-200 shadow-sm object-cover"
                          @error="handleImageError"
                        />
                      </div>
                    </div>
                    
                    <!-- Audio (Priority 3 - only if no video and no image) -->
                    <div v-else-if="selectedLesson?.audioUrl" class="space-y-3">
                      <div class="flex items-center space-x-3">
                        <div class="w-8 h-8 bg-green-100 rounded-full flex items-center justify-center">
                          <svg class="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.536 8.464a5 5 0 010 7.072m2.828-9.9a9 9 0 010 12.728M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z"></path>
                          </svg>
                        </div>
                        <div class="flex-1">
                          <div class="text-sm font-medium text-gray-900">Âm thanh</div>
                        </div>
                      </div>
                      <div class="pl-11">
                        <audio 
                          :src="selectedLesson.audioUrl" 
                          controls
                          class="w-full max-w-md"
                          @error="handleAudioError"
                        >
                          Trình duyệt của bạn không hỗ trợ phát âm thanh.
                        </audio>
                      </div>
                    </div>
                    
                    <!-- No Media -->
                    <div v-else class="text-sm text-gray-500 py-2">
                      Không có media nào
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <!-- Exercise Details -->
            <div v-else-if="selectedExercise" class="space-y-6">
              <div class="flex items-center justify-between">
                <h3 class="text-lg font-medium text-gray-900">Chi tiết bài tập</h3>
                <button 
                  @click="resetSelection"
                  class="flex items-center space-x-2 px-3 py-1 text-sm text-blue-600 hover:text-blue-800 hover:bg-blue-50 rounded-md transition-colors"
                >
                  <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                  </svg>
                  <span>Xem thông tin khóa học</span>
                </button>
              </div>
              
              <div class="space-y-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Tiêu đề bài tập</label>
                  <div v-if="isEditing(selectedExercise?.id, 'exercise')">
                    <input 
                      v-model="editingItem.title" 
                      type="text" 
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    />
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedExercise?.title || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
                  <div v-if="isEditing(selectedExercise?.id, 'exercise')">
                    <textarea 
                      v-model="editingItem.description" 
                      rows="3"
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    ></textarea>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedExercise?.description || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Loại bài tập</label>
                  <div v-if="isEditing(selectedExercise?.id, 'exercise')">
                    <select 
                      v-model="editingItem.type"
                      class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                    >
                      <option value="MULTIPLE_CHOICE">Trắc nghiệm</option>
                      <option value="TRUE_FALSE">Đúng/Sai</option>
                      <option value="FILL_BLANK">Điền vào chỗ trống</option>
                      <option value="ESSAY">Tự luận</option>
                    </select>
                  </div>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ getExerciseTypeName(selectedExercise?.type) || 'N/A' }}</div>
                </div>
                
                <div v-if="isEditing(selectedExercise?.id, 'exercise')" class="flex space-x-2 mt-4">
                  <button
                    @click="saveEdit"
                    :disabled="isSavingEdit"
                    class="px-4 py-2 text-sm text-white bg-teal-600 rounded hover:bg-teal-700 disabled:opacity-50"
                  >
                    {{ isSavingEdit ? 'Đang lưu...' : 'Lưu' }}
                  </button>
                  <button
                    @click="cancelEditing"
                    class="px-4 py-2 text-sm text-gray-600 bg-gray-200 rounded hover:bg-gray-300"
                  >
                    Hủy
                  </button>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Mô tả</label>
                  <textarea 
                    v-if="isEditMode" 
                    v-model="selectedExercise.description" 
                    rows="3"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  ></textarea>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ selectedExercise?.description || 'N/A' }}</div>
                </div>
                
                <div>
                  <label class="block text-sm font-medium text-gray-700 mb-1">Loại bài tập</label>
                  <select 
                    v-if="isEditMode" 
                    v-model="selectedExercise.type"
                    class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500"
                  >
                    <option value="MULTIPLE_CHOICE">Trắc nghiệm</option>
                    <option value="TRUE_FALSE">Đúng/Sai</option>
                    <option value="FILL_BLANK">Điền từ</option>
                    <option value="MATCHING">Nối câu</option>
                  </select>
                  <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ getExerciseTypeName(selectedExercise?.type) }}</div>
                </div>
              </div>

              <!-- Exercise Questions -->
              <div class="mt-8">
                <h4 class="text-md font-medium text-gray-900 mb-4">Danh sách câu hỏi ({{ questions.length }})</h4>
                
                <!-- Loading State -->
                <div v-if="isLoadingQuestions" class="flex items-center space-x-2 text-sm text-gray-500">
                  <svg class="animate-spin h-4 w-4 text-purple-600" fill="none" viewBox="0 0 24 24">
                    <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                    <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                  <span>Đang tải câu hỏi...</span>
                </div>
                
                <!-- Error State -->
                <div v-else-if="questionsError" class="text-sm text-red-500">
                  {{ questionsError }}
                  <button @click="fetchQuestions(selectedExercise.id)" class="text-purple-600 hover:text-purple-800 ml-2">
                    Thử lại
                  </button>
                </div>
                
                <!-- Questions List -->
                <div v-else-if="questions.length > 0" class="space-y-4">
                  <div 
                    v-for="(question, index) in questions" 
                    :key="question.id"
                    class="border border-gray-200 rounded-lg p-4"
                  >
                    <div class="flex items-center justify-between mb-3">
                      <h5 class="text-sm font-medium text-gray-900">Câu hỏi {{ index + 1 }}</h5>
                      <div class="flex items-center space-x-2">
                        <div class="flex items-center space-x-2 text-xs text-gray-500">
                          <span>{{ getQuestionTypeName(question.questionType) }}</span>
                          <span>•</span>
                          <span>{{ getDifficultyLevelName(question.difficultyLevel) }}</span>
                          <span>•</span>
                          <span>{{ question.scoreWeight }} điểm</span>
                        </div>
                        
                      </div>
                    </div>
                    
                    <div class="space-y-3">
                      <div>
                        <label class="block text-xs font-medium text-gray-700 mb-1">Nội dung câu hỏi</label>
                        <div v-if="isEditing(question.id, 'question')">
                          <textarea 
                            v-model="editingItem.questionText" 
                            rows="3"
                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-teal-500 focus:border-teal-500 text-xs"
                          ></textarea>
                        </div>
                        <div v-else class="px-3 py-2 bg-gray-50 rounded-md text-gray-900">{{ question.questionText }}</div>
                      </div>
                      
                      <div v-if="isEditing(question.id, 'question')" class="grid grid-cols-2 gap-4">
                        <div>
                          <label class="block text-xs font-medium text-gray-700 mb-1">Thứ tự</label>
                          <input 
                            v-model="editingItem.orderIndex" 
                            type="number" 
                            class="w-full px-2 py-1 border border-gray-300 rounded text-xs focus:ring-1 focus:ring-teal-500 focus:border-teal-500"
                          />
                        </div>
                        <div>
                          <label class="block text-xs font-medium text-gray-700 mb-1">Loại câu hỏi</label>
                          <select 
                            v-model="editingItem.questionType"
                            class="w-full px-2 py-1 border border-gray-300 rounded text-xs focus:ring-1 focus:ring-teal-500 focus:border-teal-500"
                          >
                            <option value="MULTIPLE_CHOICE">Trắc nghiệm</option>
                            <option value="TRUE_FALSE">Đúng/Sai</option>
                            <option value="FILL_BLANK">Điền vào chỗ trống</option>
                            <option value="ESSAY">Tự luận</option>
                          </select>
                        </div>
                        <div>
                          <label class="block text-xs font-medium text-gray-700 mb-1">Độ khó</label>
                          <select 
                            v-model="editingItem.difficultyLevel"
                            class="w-full px-2 py-1 border border-gray-300 rounded text-xs focus:ring-1 focus:ring-teal-500 focus:border-teal-500"
                          >
                            <option value="EASY">Dễ</option>
                            <option value="MEDIUM">Trung bình</option>
                            <option value="HARD">Khó</option>
                          </select>
                        </div>
                        <div>
                          <label class="block text-xs font-medium text-gray-700 mb-1">Số điểm</label>
                          <input 
                            v-model="editingItem.scoreWeight" 
                            type="number" 
                            class="w-full px-2 py-1 border border-gray-300 rounded text-xs focus:ring-1 focus:ring-teal-500 focus:border-teal-500"
                          />
                        </div>
                      </div>
                      
                      <div v-if="isEditing(question.id, 'question')" class="flex space-x-2 mt-3">
                        <button
                          @click="saveEdit"
                          :disabled="isSavingEdit"
                          class="px-3 py-1 text-xs text-white bg-teal-600 rounded hover:bg-teal-700 disabled:opacity-50"
                        >
                          {{ isSavingEdit ? 'Đang lưu...' : 'Lưu' }}
                        </button>
                        <button
                          @click="cancelEditing"
                          class="px-3 py-1 text-xs text-gray-600 bg-gray-200 rounded hover:bg-gray-300"
                        >
                          Hủy
                        </button>
                      </div>
                      
                                             <!-- Question Details -->
                       <div class="grid grid-cols-2 gap-4 text-xs">
                         <div>
                           <label class="block text-xs font-medium text-gray-700 mb-1">ID</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600 font-mono">{{ question.id }}</div>
                         </div>
                         <div>
                           <label class="block text-xs font-medium text-gray-700 mb-1">Thứ tự</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600">{{ question.orderIndex }}</div>
                         </div>
                         <div>
                           <label class="block text-xs font-medium text-gray-700 mb-1">Loại câu hỏi</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600">{{ getQuestionTypeName(question.questionType) }}</div>
                         </div>
                         <div>
                           <label class="block text-xs font-medium text-gray-700 mb-1">Độ khó</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600">{{ getDifficultyLevelName(question.difficultyLevel) }}</div>
                         </div>
                         <div>
                           <label class="block text-xs font-medium text-gray-700 mb-1">Điểm số</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600">{{ question.scoreWeight }} điểm</div>
                         </div>
                         <div v-if="question.mediaUrl">
                           <label class="block text-xs font-medium text-gray-700 mb-1">Media URL</label>
                           <div class="px-2 py-1 bg-gray-50 rounded text-gray-600 truncate">{{ question.mediaUrl }}</div>
                         </div>
                       </div>
                       
                       <!-- Question Answers -->
                       <div class="mt-4">
                         <div class="flex items-center justify-between mb-2">
                           <label class="block text-xs font-medium text-gray-700">Đáp án</label>
                           <button 
                             @click="fetchAnswers(question.id)"
                             class="text-xs text-blue-600 hover:text-blue-800"
                           >
                             Tải đáp án
                           </button>
                         </div>
                         
                         <!-- Loading Answers -->
                         <div v-if="isLoadingAnswers && selectedQuestionForAnswers === question.id" class="flex items-center space-x-2 text-xs text-gray-500">
                           <svg class="animate-spin h-3 w-3 text-blue-600" fill="none" viewBox="0 0 24 24">
                             <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                             <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                           </svg>
                           <span>Đang tải đáp án...</span>
                         </div>
                         
                         <!-- Error Answers -->
                         <div v-else-if="answersError && selectedQuestionForAnswers === question.id" class="text-xs text-red-500">
                           {{ answersError }}
                           <button @click="fetchAnswers(question.id)" class="text-blue-600 hover:text-blue-800 ml-1">
                             Thử lại
                           </button>
                         </div>
                         
                         <!-- Answers List -->
                         <div v-else-if="answers.length > 0 && selectedQuestionForAnswers === question.id" class="space-y-2">
                           <div 
                             v-for="(answer, answerIndex) in answers" 
                             :key="answer.id"
                             class="flex items-center space-x-2 p-2 bg-gray-50 rounded border"
                             :class="answer.correct ? 'border-green-200 bg-green-50' : 'border-gray-200'"
                           >
                             <div class="flex items-center space-x-2 flex-1">
                               <div class="w-4 h-4 rounded-full flex items-center justify-center text-xs font-medium"
                                    :class="answer.correct ? 'bg-green-600 text-white' : 'bg-gray-400 text-white'">
                                 {{ String.fromCharCode(65 + answerIndex) }}
                               </div>
                               
                               <div class="flex-1 text-xs text-gray-900">{{ answer.answerText }}</div>
                             </div>
                             <div class="flex items-center space-x-2">
                               <span class="text-xs text-gray-500">{{ answer.id }}</span>
                               <div v-if="answer.correct" class="w-4 h-4 bg-green-600 text-white rounded-full flex items-center justify-center">
                                 <svg class="w-3 h-3" fill="currentColor" viewBox="0 0 20 20">
                                   <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                                 </svg>
                               </div>
                             </div>
                           </div>
                         </div>
                         
                         <!-- No Answers -->
                         <div v-else class="text-xs text-gray-500 py-2">
                           Chưa có đáp án nào
                         </div>
                       </div>
                    </div>
                  </div>
                </div>
                
                <!-- Empty State -->
                <div v-else class="text-sm text-gray-500 py-4">
                  Chưa có câu hỏi nào
                </div>
              </div>

            </div>
          </div>
        </div>
      </div>

             <!-- Footer -->
       <div class="flex items-center justify-end space-x-3 p-6 border-t border-gray-200 bg-white">
        <button 
          @click="closeModal" 
          class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50"
        >
          Đóng
        </button>
      </div>
     </div>
   </div>

   <!-- Image Selector Modal -->
   <div v-if="showImageSelector" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-[60] p-4">
     <div class="bg-white rounded-lg shadow-xl max-w-md w-full">
       <div class="flex items-center justify-between p-6 border-b border-gray-200">
         <h3 class="text-lg font-medium text-gray-900">Chọn hình ảnh khóa học</h3>
         <button @click="closeImageSelector" class="p-2 text-gray-400 hover:text-gray-600">
           <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
             <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
           </svg>
         </button>
       </div>
       
       <div class="p-6">
         <div class="space-y-4">
           <div>
             <label class="block text-sm font-medium text-gray-700 mb-2">Chọn file hình ảnh</label>
             <input 
               type="file" 
               accept="image/*"
               @change="handleImageUpload"
               class="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-full file:border-0 file:text-sm file:font-semibold file:bg-teal-50 file:text-teal-700 hover:file:bg-teal-100"
             />
             <p class="text-xs text-gray-500 mt-1">Chọn hình ảnh cho khóa học (JPG, PNG)</p>
           </div>
           
           <div v-if="imagePreview" class="mt-4">
             <label class="block text-sm font-medium text-gray-700 mb-2">Xem trước</label>
             <div class="relative inline-block">
               <img 
                 :src="imagePreview" 
                 alt="Preview"
                 class="w-32 h-24 object-cover rounded-lg border border-gray-200"
               />
               <button 
                 @click="removeImagePreview"
                 class="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-6 h-6 flex items-center justify-center text-xs hover:bg-red-600"
               >
                 ×
               </button>
             </div>
           </div>
         </div>
       </div>
       
       <div class="flex items-center justify-end space-x-3 p-6 border-t border-gray-200">
         <button @click="closeImageSelector" class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
           Hủy
         </button>
         <button 
           @click="confirmImageUpload" 
           :disabled="!imagePreview"
           class="px-4 py-2 text-sm font-medium text-white bg-teal-600 border border-transparent rounded-md hover:bg-teal-700 disabled:opacity-50 disabled:cursor-not-allowed"
         >
           Xác nhận
         </button>
       </div>
     </div>
       </div>

    <!-- Delete Confirmation Modal -->
    <div v-if="showDeleteModal" class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-[60] p-4">
      <div class="bg-white rounded-lg shadow-xl max-w-md w-full">
        <div class="flex items-center justify-between p-6 border-b border-gray-200">
          <h3 class="text-lg font-medium text-gray-900">{{ getDeleteModalTitle() }}</h3>
          <button @click="closeDeleteModal" class="p-2 text-gray-400 hover:text-gray-600">
            <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
            </svg>
          </button>
        </div>
        
        <div class="p-6">
          <p class="text-sm text-gray-600 mb-4">{{ getDeleteModalMessage() }}</p>
        </div>
        
        <div class="flex items-center justify-end space-x-3 p-6 border-t border-gray-200">
          <button @click="closeDeleteModal" class="px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-md hover:bg-gray-50">
            Hủy
          </button>
          <button 
            @click="confirmDelete" 
            :disabled="isDeleting"
            class="px-4 py-2 text-sm font-medium text-white bg-red-600 border border-transparent rounded-md hover:bg-red-700 disabled:opacity-50 disabled:cursor-not-allowed flex items-center"
          >
            <svg v-if="isDeleting" class="animate-spin -ml-1 mr-2 h-4 w-4 text-white" fill="none" viewBox="0 0 24 24">
              <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
              <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
            </svg>
            {{ isDeleting ? 'Đang xóa...' : 'Xóa' }}
          </button>
        </div>
      </div>
    </div>
  </template>

<script setup>
import { ref, computed, watch } from 'vue'
import { getCourseSectionsByCourseId, getLessonsBySectionId, getExercisesByLessonId, getExerciseQuestions, getExerciseAnswers, deleteCourseSection, deleteLesson, deleteExercise, deleteExerciseQuestion, deleteExerciseAnswer, updateCourse, updateCourseSection, getCourseById } from '../../../services/courseService'
import { CourseSectionListResponse, LessonListResponse, ExerciseListResponse, ExerciseQuestionListResponse, ExerciseAnswerListResponse } from '../../../dto/responses/course/courseResponse'

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  },
  course: {
    type: Object,
    default: null
  }
})

const emit = defineEmits(['close', 'save'])

// State
const selectedSection = ref(null)
const selectedLesson = ref(null)
const selectedExercise = ref(null)
const showImageSelector = ref(false)
const imagePreview = ref(null)
const selectedFile = ref(null)

// API Data State
const courseSectionsData = ref([])
const isLoadingSections = ref(false)
const sectionsError = ref(null)

// Lessons Data State
const lessonsData = ref([])
const isLoadingLessons = ref(false)
const lessonsError = ref(null)

// Exercises Data State
const exercisesData = ref([])
const isLoadingExercises = ref(false)
const exercisesError = ref(null)

// Questions Data State
const questionsData = ref([])
const isLoadingQuestions = ref(false)
const questionsError = ref(null)

// Answers Data State
const answersData = ref([])
const isLoadingAnswers = ref(false)
const answersError = ref(null)
const selectedQuestionForAnswers = ref(null)

// Delete confirmation modal state
const showDeleteModal = ref(false)
const itemToDelete = ref(null)
const isDeleting = ref(false)

// Edit mode state for individual items
const editingItem = ref(null)
const editingType = ref(null)
const isSavingEdit = ref(false)

// Computed
const courseSections = computed(() => {
  // Sort sections by orderIndex
  return (courseSectionsData.value || []).sort((a, b) => {
    // Xử lý orderIndex có thể là string hoặc number
    const orderA = parseInt(a.orderIndex) || 0
    const orderB = parseInt(b.orderIndex) || 0
    
    // Sắp xếp tăng dần theo orderIndex
    if (orderA !== orderB) {
      return orderA - orderB
    }
    
    // Nếu orderIndex giống nhau, sắp xếp theo title
    const titleA = (a.title || '').toLowerCase()
    const titleB = (b.title || '').toLowerCase()
    return titleA.localeCompare(titleB)
  })
})

const lessons = computed(() => {
  // Sort lessons by orderIndex
  return (lessonsData.value || []).sort((a, b) => {
    const orderA = parseInt(a.orderIndex) || 0
    const orderB = parseInt(b.orderIndex) || 0
    return orderA - orderB
  })
})

const exercises = computed(() => {
  // Sort exercises by orderIndex
  return (exercisesData.value || []).sort((a, b) => {
    const orderA = parseInt(a.orderIndex) || 0
    const orderB = parseInt(b.orderIndex) || 0
    return orderA - orderB
  })
})

const questions = computed(() => {
  // Sort questions by orderIndex
  return (questionsData.value || []).sort((a, b) => {
    const orderA = parseInt(a.orderIndex) || 0
    const orderB = parseInt(b.orderIndex) || 0
    return orderA - orderB
  })
})

const answers = computed(() => {
  return answersData.value || []
})

// Methods
const fetchCourseSections = async (courseId) => {
  if (!courseId) return
  
  try {
    isLoadingSections.value = true
    sectionsError.value = null
    
    const response = await getCourseSectionsByCourseId(courseId)
    
    if (response.code === 0 && response.result) {
      const sectionList = new CourseSectionListResponse(response.result)
      courseSectionsData.value = sectionList.sections
      console.log('Course sections loaded:', courseSectionsData.value)
      
      // Sắp xếp lại sections theo orderIndex
      reorderSections()
    } else {
      throw new Error(response.message || 'Không thể tải danh sách chương học')
    }
  } catch (error) {
    console.error('Error fetching course sections:', error)
    sectionsError.value = error.message || 'Có lỗi xảy ra khi tải danh sách chương học'
    courseSectionsData.value = []
  } finally {
    isLoadingSections.value = false
  }
}

const fetchLessons = async (sectionId) => {
  if (!sectionId) return
  
  try {
    isLoadingLessons.value = true
    lessonsError.value = null
    
    const response = await getLessonsBySectionId(sectionId)
    
    if (response.code === 0 && response.result) {
      const lessonList = new LessonListResponse(response.result)
      lessonsData.value = lessonList.lessons
      console.log('Lessons loaded:', lessonsData.value)
    } else {
      throw new Error(response.message || 'Không thể tải danh sách bài học')
    }
  } catch (error) {
    console.error('Error fetching lessons:', error)
    lessonsError.value = error.message || 'Có lỗi xảy ra khi tải danh sách bài học'
    lessonsData.value = []
  } finally {
    isLoadingLessons.value = false
  }
}

const fetchExercises = async (lessonId) => {
  if (!lessonId) return
  
  try {
    isLoadingExercises.value = true
    exercisesError.value = null
    
    const response = await getExercisesByLessonId(lessonId)
    
    if (response.code === 0 && response.result) {
      const exerciseList = new ExerciseListResponse(response.result)
      exercisesData.value = exerciseList.exercises
      console.log('Exercises loaded:', exercisesData.value)
    } else {
      throw new Error(response.message || 'Không thể tải danh sách bài tập')
    }
  } catch (error) {
    console.error('Error fetching exercises:', error)
    exercisesError.value = error.message || 'Có lỗi xảy ra khi tải danh sách bài tập'
    exercisesData.value = []
  } finally {
    isLoadingExercises.value = false
  }
}

const fetchQuestions = async (exerciseId) => {
  if (!exerciseId) return
  
  try {
    isLoadingQuestions.value = true
    questionsError.value = null
    
    const response = await getExerciseQuestions(exerciseId)
    
    if (response.code === 0 && response.result) {
      const questionList = new ExerciseQuestionListResponse(response.result)
      questionsData.value = questionList.questions
      console.log('Questions loaded:', questionsData.value)
    } else {
      throw new Error(response.message || 'Không thể tải danh sách câu hỏi')
    }
  } catch (error) {
    console.error('Error fetching questions:', error)
    questionsError.value = error.message || 'Có lỗi xảy ra khi tải danh sách câu hỏi'
    questionsData.value = []
  } finally {
    isLoadingQuestions.value = false
  }
}

const fetchAnswers = async (questionId) => {
  if (!questionId) return
  
  try {
    isLoadingAnswers.value = true
    answersError.value = null
    selectedQuestionForAnswers.value = questionId
    
    const response = await getExerciseAnswers(questionId)
    
    if (response.code === 0 && response.result) {
      const answerList = new ExerciseAnswerListResponse(response.result)
      answersData.value = answerList.answers
      console.log('Answers loaded:', answersData.value)
    } else {
      throw new Error(response.message || 'Không thể tải danh sách câu trả lời')
    }
  } catch (error) {
    console.error('Error fetching answers:', error)
    answersError.value = error.message || 'Có lỗi xảy ra khi tải danh sách câu trả lời'
    answersData.value = []
  } finally {
    isLoadingAnswers.value = false
  }
}

const closeModal = () => {
  emit('close')
  resetSelection()
}

const selectSection = (section) => {
  selectedSection.value = section
  selectedLesson.value = null
  selectedExercise.value = null
  
  // Fetch lessons for this section
  fetchLessons(section.id)
}

const selectLesson = (lesson) => {
  selectedLesson.value = lesson
  selectedExercise.value = null
  
  // Fetch exercises for this lesson
  fetchExercises(lesson.id)
}

const selectExercise = (exercise) => {
  selectedExercise.value = exercise
  
  // Fetch questions for this exercise
  fetchQuestions(exercise.id)
}

const resetSelection = () => {
  selectedSection.value = null
  selectedLesson.value = null
  selectedExercise.value = null
  
  // Clear lessons data when resetting
  lessonsData.value = []
  lessonsError.value = null
  
  // Clear exercises data when resetting
  exercisesData.value = []
  exercisesError.value = null
  
  // Clear questions data when resetting
  questionsData.value = []
  questionsError.value = null
  
  // Clear answers data when resetting
  answersData.value = []
  answersError.value = null
  selectedQuestionForAnswers.value = null
}

const getExerciseTypeName = (type) => {
  const types = {
    'MULTIPLE_CHOICE': 'Trắc nghiệm',
    'TRUE_FALSE': 'Đúng/Sai',
    'FILL_BLANK': 'Điền từ',
    'MATCHING': 'Nối câu'
  }
  return types[type] || type
}

const getQuestionTypeName = (type) => {
  const types = {
    'MULTIPLE_CHOICE': 'Trắc nghiệm',
    'TRUE_FALSE': 'Đúng/Sai',
    'FILL_BLANK': 'Điền từ',
    'MATCHING': 'Nối câu'
  }
  return types[type] || type
}

const getDifficultyLevelName = (level) => {
  const levels = {
    'EASY': 'Dễ',
    'MEDIUM': 'Trung bình',
    'HARD': 'Khó'
  }
  return levels[level] || level
}

const addQuestion = () => {
  if (!selectedExercise.value.questions) {
    selectedExercise.value.questions = []
  }
  
  selectedExercise.value.questions.push({
    id: Date.now(),
    content: '',
    answers: [
      { id: Date.now() + 1, content: '', isCorrect: false },
      { id: Date.now() + 2, content: '', isCorrect: false }
    ]
  })
}

const removeQuestion = (index) => {
  selectedExercise.value.questions.splice(index, 1)
}

const addAnswer = (question) => {
  if (!question.answers) {
    question.answers = []
  }
  
  question.answers.push({
    id: Date.now(),
    content: '',
    isCorrect: false
  })
}

const removeAnswer = (question, answerIndex) => {
  question.answers.splice(answerIndex, 1)
}

// Image handling methods
const handleImageError = (event) => {
  // Hide the broken image and show placeholder instead
  event.target.style.display = 'none'
  // Set imageUrl to null so placeholder shows
  if (props.course) {
    props.course.imageUrl = null
  }
}

const handleVideoError = (event) => {
  console.error('Video loading error:', event)
  // Hide the broken video element
  event.target.style.display = 'none'
}

const handleAudioError = (event) => {
  console.error('Audio loading error:', event)
  // Hide the broken audio element
  event.target.style.display = 'none'
}

const removeImage = () => {
  if (props.course) {
    props.course.imageUrl = null
  }
}

const openImageSelector = () => {
  if (isEditMode.value) {
    // Tạo một input file ẩn và trigger click
    const fileInput = document.createElement('input')
    fileInput.type = 'file'
    fileInput.accept = 'image/*'
    fileInput.style.display = 'none'
    
    fileInput.onchange = (event) => {
      const file = event.target.files[0]
      if (file) {
        // Tạo preview và cập nhật course
        const reader = new FileReader()
        reader.onload = (e) => {
          if (props.course) {
            props.course.imageUrl = e.target.result
            // Lưu file để gửi lên BE khi save
            props.course.newImageFile = file
          }
        }
        reader.readAsDataURL(file)
      }
      
      // Cleanup
      document.body.removeChild(fileInput)
    }
    
    // Thêm vào DOM và trigger click
    document.body.appendChild(fileInput)
    fileInput.click()
  }
}

const closeImageSelector = () => {
  showImageSelector.value = false
  imagePreview.value = null
  selectedFile.value = null
}

const handleImageUpload = (event) => {
  const file = event.target.files[0]
  if (file) {
    selectedFile.value = file
    const reader = new FileReader()
    reader.onload = (e) => {
      imagePreview.value = e.target.result
    }
    reader.readAsDataURL(file)
  }
}

const removeImagePreview = () => {
  imagePreview.value = null
  selectedFile.value = null
}

const confirmImageUpload = () => {
  if (props.course && imagePreview.value) {
    props.course.imageUrl = imagePreview.value
    closeImageSelector()
  }
}

// Delete functions
const openDeleteModal = (item, type) => {
  itemToDelete.value = { ...item, type }
  showDeleteModal.value = true
}

const closeDeleteModal = () => {
  showDeleteModal.value = false
  itemToDelete.value = null
  isDeleting.value = false
}

const confirmDelete = async () => {
  if (!itemToDelete.value) return
  
  try {
    isDeleting.value = true
    const { id, type } = itemToDelete.value
    
    let response
    switch (type) {
      case 'course':
        // Course deletion is handled by parent component
        emit('delete-course', id)
        break
      case 'section':
        response = await deleteCourseSection(id)
        if (response.code === 0) {
          // Refresh sections list
          await fetchCourseSections(props.course?.id)
          // Reset selection if deleted section was selected
          if (selectedSection.value?.id === id) {
            resetSelection()
          }
        }
        break
      case 'lesson':
        response = await deleteLesson(id)
        if (response.code === 0) {
          // Refresh lessons list
          await fetchLessons(selectedSection.value?.id)
          // Reset selection if deleted lesson was selected
          if (selectedLesson.value?.id === id) {
            selectedLesson.value = null
            selectedExercise.value = null
          }
        }
        break
      case 'exercise':
        response = await deleteExercise(id)
        if (response.code === 0) {
          // Refresh exercises list
          await fetchExercises(selectedLesson.value?.id)
          // Reset selection if deleted exercise was selected
          if (selectedExercise.value?.id === id) {
            selectedExercise.value = null
          }
        }
        break
      case 'question':
        response = await deleteExerciseQuestion(id)
        if (response.code === 0) {
          // Refresh questions list
          await fetchQuestions(selectedExercise.value?.id)
        }
        break
      case 'answer':
        response = await deleteExerciseAnswer(id)
        if (response.code === 0) {
          // Refresh answers list
          await fetchAnswers(selectedQuestionForAnswers.value)
        }
        break
    }
    
    closeDeleteModal()
  } catch (error) {
    console.error('Error deleting item:', error)
    // You might want to show an error notification here
  } finally {
    isDeleting.value = false
  }
}

const getDeleteModalTitle = () => {
  if (!itemToDelete.value) return ''
  
  const { type, title, name } = itemToDelete.value
  const itemName = title || name || 'item'
  
  switch (type) {
    case 'course':
      return `Xóa khóa học "${itemName}"`
    case 'section':
      return `Xóa chương học "${itemName}"`
    case 'lesson':
      return `Xóa bài học "${itemName}"`
    case 'exercise':
      return `Xóa bài tập "${itemName}"`
    case 'question':
      return `Xóa câu hỏi`
    case 'answer':
      return `Xóa đáp án`
    default:
      return 'Xóa item'
  }
}

const getDeleteModalMessage = () => {
  if (!itemToDelete.value) return ''
  
  const { type } = itemToDelete.value
  
  switch (type) {
    case 'course':
      return 'Bạn có chắc chắn muốn xóa khóa học này? Hành động này sẽ xóa tất cả dữ liệu liên quan và không thể hoàn tác.'
    case 'section':
      return 'Bạn có chắc chắn muốn xóa chương học này? Tất cả bài học và bài tập trong chương sẽ bị xóa.'
    case 'lesson':
      return 'Bạn có chắc chắn muốn xóa bài học này? Tất cả bài tập trong bài học sẽ bị xóa.'
    case 'exercise':
      return 'Bạn có chắc chắn muốn xóa bài tập này? Tất cả câu hỏi và đáp án sẽ bị xóa.'
    case 'question':
      return 'Bạn có chắc chắn muốn xóa câu hỏi này? Tất cả đáp án sẽ bị xóa.'
    case 'answer':
      return 'Bạn có chắc chắn muốn xóa đáp án này?'
    default:
      return 'Bạn có chắc chắn muốn xóa item này?'
  }
}

// Edit functions
const startEditing = (item, type) => {
  editingItem.value = { ...item }
  editingType.value = type
  
  // Lưu dữ liệu gốc để so sánh
  if (type === 'section') {
    originalSectionData.value = { ...item }
  }
}

// Lưu dữ liệu gốc của section
const originalSectionData = ref(null)

// Function để tự động sắp xếp lại orderIndex
const reorderSections = () => {
  if (courseSectionsData.value.length > 0) {
    // Sắp xếp theo orderIndex hiện tại
    courseSectionsData.value.sort((a, b) => {
      const orderA = parseInt(a.orderIndex) || 0
      const orderB = parseInt(b.orderIndex) || 0
      return orderA - orderB
    })
    
    // Kiểm tra và sửa orderIndex nếu cần
    let expectedOrder = 1
    courseSectionsData.value.forEach((section, index) => {
      const currentOrder = parseInt(section.orderIndex) || 0
      if (currentOrder !== expectedOrder) {
        console.log(`Fixing orderIndex for section "${section.title}": ${currentOrder} -> ${expectedOrder}`)
        section.orderIndex = expectedOrder.toString()
      }
      expectedOrder++
    })
    
    console.log('Sections reordered and orderIndex fixed')
  }
}

// Function để tạo orderIndex mới cho section mới
const getNextOrderIndex = () => {
  if (courseSectionsData.value.length === 0) {
    return 1
  }
  
  // Tìm orderIndex lớn nhất và cộng thêm 1
  const maxOrderIndex = Math.max(
    ...courseSectionsData.value.map(s => parseInt(s.orderIndex) || 0)
  )
  
  return maxOrderIndex + 1
}

const cancelEditing = () => {
  editingItem.value = null
  editingType.value = null
  isSavingEdit.value = false
}

const saveEdit = async () => {
  if (!editingItem.value || !editingType.value) return
  
  try {
    isSavingEdit.value = true
    
    console.log('Saving edit:', editingType.value, editingItem.value)
    
    let response
    
    // Gọi API tương ứng để cập nhật item
    switch (editingType.value) {
      case 'course':
        // Course được xử lý bởi saveChanges function
        Object.assign(props.course, editingItem.value)
        break
        
      case 'section':
        // Gọi API cập nhật course section
        let sectionData = {}
        
        if (originalSectionData.value) {
          // Bắt đầu với dữ liệu gốc
          sectionData = { ...originalSectionData.value }
          console.log('Starting with original section data:', sectionData)
        }
        
        // Validate orderIndex
        const newOrderIndex = parseInt(editingItem.value.orderIndex) || 1
        if (newOrderIndex < 1) {
          throw new Error('Thứ tự phải lớn hơn 0')
        }
        
        // Kiểm tra xem orderIndex mới có trùng với section khác không
        const existingSection = courseSectionsData.value.find(s => 
          s.id !== editingItem.value.id && 
          parseInt(s.orderIndex) === newOrderIndex
        )
        
        if (existingSection) {
          throw new Error(`Thứ tự ${newOrderIndex} đã được sử dụng bởi chương "${existingSection.title}"`)
        }
        
        // Cập nhật với dữ liệu mới từ form
        sectionData = {
          ...sectionData,
          id: editingItem.value.id,
          title: editingItem.value.title || sectionData.title || '',
          orderIndex: newOrderIndex,
          // Giữ nguyên các field khác từ dữ liệu gốc
          courseId: sectionData.courseId || props.course?.id
        }
        
        console.log('Original section data:', originalSectionData.value)
        console.log('Current editing data:', editingItem.value)
        console.log('Final merged section data being sent to BE:', sectionData)
        
        response = await updateCourseSection(editingItem.value.id, sectionData)
        
        if (response.code === 0) {
          console.log('Section updated successfully:', response)
          
          // Cập nhật dữ liệu local
          const sectionIndex = courseSectionsData.value.findIndex(s => s.id === editingItem.value.id)
          if (sectionIndex !== -1) {
            Object.assign(courseSectionsData.value[sectionIndex], editingItem.value)
          }
          
          // Refresh sections list để đảm bảo dữ liệu đồng bộ
          await fetchCourseSections(props.course?.id)
          
          // Sắp xếp lại sections theo orderIndex mới
          if (courseSectionsData.value.length > 0) {
            courseSectionsData.value.sort((a, b) => {
              const orderA = parseInt(a.orderIndex) || 0
              const orderB = parseInt(b.orderIndex) || 0
              return orderA - orderB
            })
            console.log('Sections reordered after update')
          }
        } else {
          throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật chương học')
        }
        break
        
      case 'lesson':
        // TODO: Thêm API update lesson
        const lessonIndex = lessonsData.value.findIndex(l => l.id === editingItem.value.id)
        if (lessonIndex !== -1) {
          Object.assign(lessonsData.value[lessonIndex], editingItem.value)
        }
        break
        
      case 'exercise':
        // TODO: Thêm API update exercise
        const exerciseIndex = exercisesData.value.findIndex(e => e.id === editingItem.value.id)
        if (exerciseIndex !== -1) {
          Object.assign(exercisesData.value[exerciseIndex], editingItem.value)
        }
        break
        
      case 'question':
        // TODO: Thêm API update question
        const questionIndex = questionsData.value.findIndex(q => q.id === editingItem.value.id)
        if (questionIndex !== -1) {
          Object.assign(questionsData.value[questionIndex], editingItem.value)
        }
        break
        
      case 'answer':
        // TODO: Thêm API update answer
        const answerIndex = answersData.value.findIndex(a => a.id === editingItem.value.id)
        if (answerIndex !== -1) {
          Object.assign(answersData.value[answerIndex], editingItem.value)
        }
        break
    }
    
    // Hiển thị thông báo thành công (nếu có notification system)
    // showNotification('success', `${editingType.value} updated successfully`)
    
    cancelEditing()
    
  } catch (error) {
    console.error('Error saving edit:', error)
    
    // Hiển thị thông báo lỗi (nếu có notification system)
    // showNotification('error', `Error updating ${editingType.value}: ${error.message}`)
    
    // Không đóng edit mode nếu có lỗi
  } finally {
    isSavingEdit.value = false
  }
}

const isEditing = (itemId, type) => {
  return editingItem.value?.id === itemId && editingType.value === type
}

// File handling functions for lesson media
const handleVideoFileSelect = (event) => {
  const file = event.target.files[0]
  if (file) {
    const url = URL.createObjectURL(file)
    editingItem.value.videoUrl = url
  }
  // Reset input
  event.target.value = ''
}

const handleImageFileSelect = (event) => {
  const file = event.target.files[0]
  if (file) {
    const url = URL.createObjectURL(file)
    editingItem.value.imageUrl = url
  }
  // Reset input
  event.target.value = ''
}

const handleAudioFileSelect = (event) => {
  const file = event.target.files[0]
  if (file) {
    const url = URL.createObjectURL(file)
    editingItem.value.audioUrl = url
  }
  // Reset input
  event.target.value = ''
}

// Date formatting
const formatDate = (dateString) => {
  if (!dateString) return 'N/A'
  try {
    const date = new Date(dateString)
    return date.toLocaleDateString('vi-VN', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    })
  } catch (error) {
    return dateString
  }
}

const saveChanges = async () => {
  try {
    isSaving.value = true
    
    if (!props.course?.id) {
      throw new Error('Course ID is required for update')
    }
    
    console.log('Saving course changes:', props.course)
    
    // Chuẩn bị dữ liệu để gửi lên BE - merge dữ liệu gốc với dữ liệu đã thay đổi
    let courseData = {}
    
    if (originalCourseData.value) {
      // Bắt đầu với dữ liệu gốc
      courseData = { ...originalCourseData.value }
      console.log('Starting with original data:', courseData)
    }
    
    // Cập nhật với dữ liệu mới từ form
    courseData = {
      ...courseData,
      id: props.course.id,
      title: props.course.title || courseData.title || '',
      theme: props.course.theme || courseData.theme || '',
      description: props.course.description || courseData.description || '',
      language: props.course.language || courseData.language || '',
      level: props.course.level || courseData.level || '',
      published: props.course.published !== undefined ? props.course.published : (courseData.published || false),
      createdAt: props.course.createdAt || courseData.createdAt || '',
      imageUrl: props.course.imageUrl || courseData.imageUrl || null,
      // Giữ nguyên các field khác từ dữ liệu gốc
    }
    
    console.log('Original course data:', originalCourseData.value)
    console.log('Current form data:', props.course)
    console.log('Final merged data being sent to BE:', courseData)
    
    // Kiểm tra dữ liệu bắt buộc
    const requiredFields = ['id', 'title', 'theme', 'description', 'language', 'level']
    const missingFields = requiredFields.filter(field => !courseData[field])
    
    if (missingFields.length > 0) {
      throw new Error(`Thiếu các field bắt buộc: ${missingFields.join(', ')}`)
    }
    
    // Kiểm tra xem có ảnh mới không
    const newImageFile = props.course.newImageFile || null
    
    // Gọi API cập nhật khóa học
    const response = await updateCourse(props.course.id, courseData, newImageFile)
    
    if (response.code === 0) {
      console.log('Course updated successfully:', response)
      
      // Emit save event với dữ liệu đã cập nhật
      emit('save', props.course)
      
      // Hiển thị thông báo thành công (nếu có notification system)
      // showNotification('success', 'Cập nhật khóa học thành công')
      
      // Đóng modal sau khi lưu thành công
      closeModal()
    } else {
      throw new Error(response.message || 'Có lỗi xảy ra khi cập nhật khóa học')
    }
    
  } catch (error) {
    console.error('Error saving course changes:', error)
    
    // Hiển thị thông báo lỗi (nếu có notification system)
    // showNotification('error', `Lỗi: ${error.message}`)
    
    // Không đóng modal nếu có lỗi
  } finally {
    isSaving.value = false
  }
}

// Watch for course changes
watch(() => props.course, (newCourse) => {
  resetSelection()
  
  // Fetch course sections when course changes
  if (newCourse && newCourse.id) {
    fetchCourseSections(newCourse.id)
  } else {
    courseSectionsData.value = []
  }
}, { deep: true })

// Initialize edit mode when component mounts
watch(() => props.show, async (newShow) => {
  if (newShow) {
    // Optional: could refetch course detail here if needed
  }
})

// Lưu dữ liệu gốc để so sánh
const originalCourseData = ref(null)
</script>
