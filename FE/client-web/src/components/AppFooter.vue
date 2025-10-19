<template>
  <footer class="bg-gray-900 text-white py-16">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
      <div class="grid md:grid-cols-4 gap-8">
        <!-- Company Info -->
        <div class="col-span-1 md:col-span-2">
          <div class="flex items-center mb-4">
            <div class="w-8 h-8 rounded-lg flex items-center justify-center mr-1">
              <img src="../assets/fluently.png" alt="Fluent Logo" class="w-6 h-6"></img>
            </div>
            <router-link to="/" class="text-xl font-bold hover:text-teal-400 transition-colors">
              Fluently
            </router-link>
          </div>
          <p class="text-gray-400 mb-6 max-w-md">
            {{ companyDescription }}
          </p>
          <div class="flex space-x-4">
            <a 
              v-for="social in socialLinks" 
              :key="social.name"
              :href="social.url" 
              :aria-label="social.name"
              class="text-gray-400 hover:text-teal-400 transition-colors"
              target="_blank"
              rel="noopener noreferrer"
            >
              <svg class="w-6 h-6" fill="currentColor" viewBox="0 0 24 24">
                <path :d="social.iconPath"/>
              </svg>
            </a>
          </div>
        </div>

        <!-- Quick Links -->
        <div>
          <h4 class="text-lg font-semibold mb-4">Liên kết nhanh</h4>
          <ul class="space-y-2">
            <li v-for="link in quickLinks" :key="link.name">
              <router-link 
                v-if="link.to"
                :to="link.to" 
                class="text-gray-400 hover:text-teal-400 transition-colors"
              >
                {{ link.name }}
              </router-link>
              <a 
                v-else-if="link.href"
                :href="link.href" 
                class="text-gray-400 hover:text-teal-400 transition-colors"
              >
                {{ link.name }}
              </a>
            </li>
          </ul>
        </div>

        <!-- Support -->
        <div>
          <h4 class="text-lg font-semibold mb-4">Hỗ trợ</h4>
          <ul class="space-y-2">
            <li v-for="link in supportLinks" :key="link.name">
              <router-link 
                v-if="link.to"
                :to="link.to" 
                class="text-gray-400 hover:text-teal-400 transition-colors"
              >
                {{ link.name }}
              </router-link>
              <a 
                v-else
                :href="link.href || '#'" 
                class="text-gray-400 hover:text-teal-400 transition-colors"
              >
                {{ link.name }}
              </a>
            </li>
          </ul>
        </div>
      </div>

      <div class="border-t border-gray-800 mt-12 pt-8 text-center">
        <p class="text-gray-400">
          {{ copyrightText }}
        </p>
      </div>
    </div>
  </footer>
</template>

<script setup>
import { computed } from 'vue'

// Props
const props = defineProps({
  companyDescription: {
    type: String,
    default: 'Biến đổi việc học ngôn ngữ với công nghệ AI. Tham gia cộng đồng toàn cầu của chúng tôi và khai phá tiềm năng của bạn.'
  },
  copyrightText: {
    type: String,
    default: 'Bản quyền thuộc về © 2025 Fluently. Được xây dựng với ❤️ dành cho người học ngôn ngữ trên toàn thế giới.'
  }
})

// Social media links configuration
const socialLinks = [
  {
    name: 'Twitter',
    url: 'https://twitter.com',
    iconPath: 'M24 4.557c-.883.392-1.832.656-2.828.775 1.017-.609 1.798-1.574 2.165-2.724-.951.564-2.005.974-3.127 1.195-.897-.957-2.178-1.555-3.594-1.555-3.179 0-5.515 2.966-4.797 6.045-4.091-.205-7.719-2.165-10.148-5.144-1.29 2.213-.669 5.108 1.523 6.574-.806-.026-1.566-.247-2.229-.616-.054 2.281 1.581 4.415 3.949 4.89-.693.188-1.452.232-2.224.084.626 1.956 2.444 3.379 4.6 3.419-2.07 1.623-4.678 2.348-7.29 2.04 2.179 1.397 4.768 2.212 7.548 2.212 9.142 0 14.307-7.721 13.995-14.646.962-.695 1.797-1.562 2.457-2.549z'
  },
  {
    name: 'Facebook',
    url: 'https://facebook.com',
    iconPath: 'M22 12c0-5.52-4.48-10-10-10S2 6.48 2 12c0 4.99 3.66 9.13 8.44 9.88v-6.99h-2.54V12h2.54V9.8c0-2.5 1.49-3.89 3.77-3.89 1.09 0 2.23.2 2.23.2v2.46h-1.26c-1.24 0-1.63.77-1.63 1.56V12h2.78l-.44 2.89h-2.34v6.99C18.34 21.13 22 16.99 22 12z'
  },
  {
    name: 'LinkedIn',
    url: 'https://linkedin.com',
    iconPath: 'M20.447 20.452h-3.554v-5.569c0-1.328-.027-3.037-1.852-3.037-1.853 0-2.136 1.445-2.136 2.939v5.667H9.351V9h3.414v1.561h.046c.477-.9 1.637-1.85 3.37-1.85 3.601 0 4.267 2.37 4.267 5.455v6.286zM5.337 7.433c-1.144 0-2.063-.926-2.063-2.065 0-1.138.92-2.063 2.063-2.063 1.14 0 2.064.925 2.064 2.063 0 1.139-.925 2.065-2.064 2.065zm1.782 13.019H3.555V9h3.564v11.452zM22.225 0H1.771C.792 0 0 .774 0 1.729v20.542C0 23.227.792 24 1.771 24h20.451C23.2 24 24 23.227 24 22.271V1.729C24 .774 23.2 0 22.222 0h.003z'
  }
]

// Quick links configuration
const quickLinks = [
  { name: 'Tính năng', href: '#features' },
  { name: 'Bài viết', to: '/blog' },
  { name: 'Khóa học', href: '#courses' },
  { name: 'Giới thiệu', href: '#about' },
  { name: 'Liên hệ', href: '#contact' }
]

// Support links configuration
const supportLinks = [
  { name: 'Trung tâm trợ giúp', href: '#' },
  { name: 'Chính sách bảo mật', href: '#' },
  { name: 'Điều khoản dịch vụ', href: '#' },
  { name: 'Câu hỏi thường gặp', href: '#' }
]
</script>
