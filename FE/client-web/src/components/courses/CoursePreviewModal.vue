<template>
  <div v-if="show" class="fixed inset-0 z-50 overflow-y-auto" @click.self="closeModal">
    <div class="flex items-center justify-center min-h-screen px-4 pt-4 pb-20 text-center sm:block sm:p-0">
      <!-- Background overlay -->
      <div class="fixed inset-0 transition-opacity bg-gray-500 bg-opacity-75" @click="closeModal"></div>

      <!-- Modal panel -->
      <div class="inline-block w-full max-w-4xl p-6 my-8 overflow-hidden text-left align-middle transition-all transform bg-white shadow-xl rounded-2xl">
        <!-- Header -->
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-2xl font-bold text-gray-900">Xem trước khóa học</h3>
          <button @click="closeModal" class="text-gray-400 hover:text-gray-600 transition-colors">
            <Icon name="XMarkIcon" icon-class="w-6 h-6" />
          </button>
        </div>

        <!-- Course Content -->
        <div class="space-y-6">
          <!-- Course Image and Basic Info -->
          <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
                         <!-- Course Image -->
             <div class="relative">
               <img :src="course.imageUrl || course.image" :alt="course.title" class="w-full h-64 object-cover rounded-lg" />
               <div class="absolute top-3 right-3">
                 <span class="bg-green-500 text-white text-xs font-semibold px-3 py-1 rounded-full">
                   Miễn phí
                 </span>
               </div>
             </div>

             <!-- Course Info -->
             <div class="space-y-4">
               <div>
                 <h2 class="text-xl font-bold text-gray-900 mb-2">{{ course.title }}</h2>
                 <p class="text-gray-600">{{ course.description }}</p>
               </div>

              <!-- Course Meta -->
              <div class="space-y-3">
                <div class="flex items-center gap-2">
                  <Icon name="ClockIcon" icon-class="w-4 h-4 text-gray-500" />
                  <span class="text-sm text-gray-600">Tạo: {{ formatDuration(course.createdAt) }}</span>
                </div>
                
                <div class="flex items-center gap-2">
                  <Icon name="GlobeAltIcon" icon-class="w-4 h-4 text-gray-500" />
                  <span class="text-sm text-gray-600">Ngôn ngữ: {{ course.language }}</span>
                </div>

                <div class="flex items-center gap-2">
                  <span class="text-sm font-medium text-gray-700">Trình độ:</span>
                  <span class="px-2 py-1 text-xs font-medium rounded-full"
                        :class="getLevelColor(course.level)">
                    {{ capitalizeFirst(course.level) }}
                  </span>
                </div>

                                 <div class="flex items-center gap-2">
                   <Icon name="TagIcon" icon-class="w-4 h-4 text-gray-500" />
                   <span class="text-sm text-gray-600">Chủ đề: {{ course.theme || course.category }}</span>
                 </div>
              </div>

                             <!-- Course Tags -->
               <div>
                 <h4 class="text-sm font-medium text-gray-700 mb-2">Tags:</h4>
                 <div class="flex flex-wrap gap-2">
                   <span v-for="tag in (course.tags || [course.theme, course.level, course.language].filter(Boolean))" :key="tag" 
                         class="px-2 py-1 bg-gray-100 text-gray-600 text-xs rounded-full">
                     {{ tag }}
                   </span>
                 </div>
               </div>
            </div>
          </div>

          <!-- Course Details -->
          <div class="border-t border-gray-200 pt-6">
            <h4 class="text-lg font-semibold text-gray-900 mb-4">Chi tiết khóa học</h4>
            
                         <!-- Course Content Preview -->
             <div class="bg-gray-50 rounded-lg p-4 mb-4">
               <h5 class="font-medium text-gray-900 mb-2">Nội dung khóa học</h5>
               
               <!-- Loading state for sections -->
               <div v-if="isLoadingSections" class="space-y-2">
                 <div v-for="i in 3" :key="i" class="flex items-center gap-2">
                   <div class="w-4 h-4 bg-gray-200 rounded animate-pulse"></div>
                   <div class="h-4 bg-gray-200 rounded flex-1 animate-pulse"></div>
                 </div>
               </div>
               
               <!-- Course sections list -->
               <div v-else-if="courseSections.length > 0" class="space-y-2 text-sm text-gray-600">
                 <div v-for="section in courseSections.slice(0, 5)" :key="section.id" class="flex items-center gap-2">
                   <Icon name="CheckCircleIcon" icon-class="w-4 h-4 text-green-500" />
                   <span>{{ section.orderIndex }}. {{ section.title }}</span>
                 </div>
                 <div v-if="courseSections.length > 5" class="text-xs text-gray-500 mt-2">
                   +{{ courseSections.length - 5 }} phần học khác
                 </div>
               </div>
               
               <!-- Fallback content -->
               <div v-else class="space-y-2 text-sm text-gray-600">
                 <div class="flex items-center gap-2">
                   <Icon name="CheckCircleIcon" icon-class="w-4 h-4 text-green-500" />
                   <span>Nội dung khóa học đang được cập nhật</span>
                 </div>
               </div>
             </div>
          </div>

          <!-- Action Buttons -->
          <div class="flex gap-3 pt-6 border-t border-gray-200">
            <button 
              @click="handleEnroll"
              class="flex-1 bg-purple-600 text-white py-3 px-6 rounded-lg hover:bg-purple-700 transition-colors font-medium"
            >
              <div class="flex items-center justify-center gap-2">
                <Icon name="PlayIcon" icon-class="w-5 h-5" />
                {{ course.enrolled ? 'Tiếp tục học' : 'Bắt đầu học ngay' }}
              </div>
            </button>
            
            <button 
              @click="handleViewDetail"
              class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors font-medium"
            >
              <div class="flex items-center justify-center gap-2">
                <Icon name="DocumentTextIcon" icon-class="w-5 h-5" />
                Xem chi tiết
              </div>
            </button>
            
            <button 
              @click="closeModal"
              class="px-6 py-3 border border-gray-300 text-gray-700 rounded-lg hover:bg-gray-50 transition-colors font-medium"
            >
              Đóng
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import Icon from '../icons/Icon.vue'
import { getCourseSectionsByCourseId, getCourseById } from '../../services/courseService'

const props = defineProps({
  show: {
    type: Boolean,
    default: false
  },
  course: {
    type: Object,
    required: true
  }
})

const emit = defineEmits(['close', 'enroll', 'view-detail'])

const router = useRouter()

// Course sections data
const courseSections = ref([])
const isLoadingSections = ref(false)

const closeModal = () => {
  emit('close')
}

const handleEnroll = () => {
  emit('enroll', props.course)
  closeModal()
  // Navigate to learning page
  router.push(`/course/${props.course.id}/learn`)
}

const handleViewDetail = () => {
  emit('view-detail', props.course)
  closeModal()
}

const getLevelColor = (level) => {
  switch (level?.toLowerCase()) {
    case 'beginner':
    case 'a1':
    case 'a2':
      return 'bg-green-100 text-green-700'
    case 'intermediate':
    case 'b1':
    case 'b2':
      return 'bg-yellow-100 text-yellow-700'
    case 'advanced':
    case 'c1':
    case 'c2':
      return 'bg-red-100 text-red-700'
    default:
      return 'bg-gray-100 text-gray-700'
  }
}

const capitalizeFirst = (str) => {
  if (!str) return ''
  return str.charAt(0).toUpperCase() + str.slice(1)
}

const formatDuration = (createdAt) => {
  const created = new Date(createdAt)
  const now = new Date()
  const diffMs = now - created
  const diffMins = Math.floor(diffMs / (1000 * 60))
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60))
  const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24))

  if (diffMins < 60) {
    return `${diffMins} phút trước`
  } else if (diffHours < 24) {
    return `${diffHours} giờ trước`
  } else {
    return `${diffDays} ngày trước`
  }
}

// Fetch course sections
const fetchCourseSections = async () => {
  if (!props.course?.id) return
  
  try {
    isLoadingSections.value = true
    const response = await getCourseSectionsByCourseId(props.course.id)
    if (response.code === 0 && response.result) {
      courseSections.value = response.result.map(section => ({
        id: section.id,
        title: section.title,
        orderIndex: parseInt(section.orderIndex)
      }))
      // Sort by orderIndex
      courseSections.value.sort((a, b) => a.orderIndex - b.orderIndex)
    }
  } catch (error) {
    console.error('Error fetching course sections:', error)
    courseSections.value = [] // Set empty array on error
  } finally {
    isLoadingSections.value = false
  }
}

// Fetch sections when modal opens
onMounted(() => {
  if (props.show) {
    fetchCourseSections()
  }
})

// Watch for modal show/hide to fetch sections
watch(() => props.show, (newShow) => {
  if (newShow && props.course?.id) {
    fetchCourseSections()
  }
})
</script>

<style scoped>
/* Modal animations */
.modal-enter-active,
.modal-leave-active {
  transition: opacity 0.3s ease;
}

.modal-enter-from,
.modal-leave-to {
  opacity: 0;
}

/* Smooth transitions */
* {
  transition-property: color, background-color, border-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, filter, backdrop-filter;
  transition-timing-function: cubic-bezier(0.4, 0, 0.2, 1);
  transition-duration: 150ms;
}
</style>
