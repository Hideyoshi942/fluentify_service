<template>
  <div class="min-h-screen bg-white">
    <!-- Navigation Header -->
    <AppNavigation current-page="home" />

    <!-- Hero Section -->
    <section id="home" class="relative bg-gradient-to-br from-teal-50 via-blue-50 to-indigo-50 overflow-hidden">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-24 lg:py-32">
        <div class="grid lg:grid-cols-2 gap-12 items-center">
          <!-- Hero Content -->
          <div class="text-center lg:text-left animate-fade-in">
            <h1 class="text-4xl md:text-5xl lg:text-6xl font-bold text-gray-900 leading-tight mb-6">
              Học tiếng ngoại ngữ với
              <span class="text-teal-500 block my-2">Công nghệ AI</span>
              Tiên tiến
            </h1>
            <p class="text-xl text-gray-600 mb-8 leading-relaxed max-w-2xl">
              Học tiếng ngoại ngữ nhanh hơn bao giờ hết với nền tảng học tập thông minh của chúng tôi. 
              Bài học cá nhân hóa, phản hồi thời gian thực, và trải nghiệm thực tế đang chờ đón bạn.
            </p>
            <div class="flex flex-col sm:flex-row gap-4 justify-center lg:justify-start">
              <router-link 
                to="/register" 
                class="bg-teal-500 hover:bg-teal-600 text-white px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200 transform hover:scale-105 shadow-lg hover:shadow-xl"
              >
                Bắt đầu ngay
              </router-link>
              <button class="border-2 border-gray-300 hover:border-teal-500 text-gray-700 hover:text-teal-600 px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200 flex items-center justify-center">
                <svg class="w-6 h-6 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M14.828 14.828a4 4 0 01-5.656 0M9 10h1a3 3 0 000-6h-1m0 6h1a3 3 0 000 6H9m6-3h-1M9 10v6"></path>
                </svg>
                Xem demo
              </button>
            </div>
          </div>

          <!-- Hero Image -->
          <div class="relative animate-slide-up" style="animation-delay: 0.2s">
            <div class="relative z-10">
              <img 
                src="https://images.unsplash.com/photo-1522202176988-66273c2fd55f?ixlib=rb-4.0.3&auto=format&fit=crop&w=1471&q=80" 
                alt="Students learning" 
                class="rounded-2xl shadow-2xl w-full"
              >
              <!-- Floating Cards -->
              <div class="absolute -top-6 -left-6 bg-white rounded-xl shadow-lg p-4 animate-float">
                <div class="flex items-center">
                  <div class="w-3 h-3 bg-green-500 rounded-full mr-2"></div>
                  <span class="text-sm font-medium text-gray-700">Học trực tiếp</span>
                </div>
              </div>
              <div class="absolute -bottom-6 -right-6 bg-white rounded-xl shadow-lg p-4 animate-float" style="animation-delay: 0.5s">
                <div class="text-center">
                  <div class="text-2xl font-bold text-teal-500">95%</div>
                  <div class="text-xs text-gray-600">Tỷ lệ thành công</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Background Decorations -->
      <div class="absolute top-0 right-0 w-96 h-96 bg-teal-200 rounded-full opacity-20 -translate-y-48 translate-x-48"></div>
      <div class="absolute bottom-0 left-0 w-80 h-80 bg-blue-200 rounded-full opacity-20 translate-y-48 -translate-x-48"></div>
    </section>

    <!-- Features Section -->
    <section id="features" class="py-24 bg-white">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Tại sao chọn nền tảng của chúng tôi?
          </h2>
          <p class="text-xl text-gray-600 max-w-3xl mx-auto">
            Trải nghiệm tương lai của việc học tiếng ngoại ngữ với công nghệ AI tiên tiến và học tập cá nhân hóa.
          </p>
        </div>

        <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
          <!-- Feature 1 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-teal-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-teal-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Học tập thông minh</h3>
            <p class="text-gray-600">
              Các thuật toán thông minh điều chỉnh theo tốc độ và phong cách học của bạn để đạt hiệu quả tối đa.
            </p>
          </div>

          <!-- Feature 2 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-blue-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-blue-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Giảng viên mới lạ</h3>
            <p class="text-gray-600">
              Giảng viên ảo với phong cách cá nhân hóa, không bao giờ nhàm chán.
            </p>
          </div>

          <!-- Feature 3 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-indigo-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-indigo-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Lịch học linh hoạt</h3>
            <p class="text-gray-600">
              Học theo tốc độ của bạn với 24/7 truy cập vào bài học và tài nguyên.
            </p>
          </div>

          <!-- Feature 4 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-green-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-green-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Theo dõi tiến trình</h3>
            <p class="text-gray-600">
              Theo dõi sự cải thiện của bạn với phân tích chi tiết và bằng chứng thành tích.
            </p>
          </div>

          <!-- Feature 5 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-purple-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-purple-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 4V2a1 1 0 011-1h8a1 1 0 011 1v2m-9 0v16l4-2 4 2V4M7 4h10"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Nội dung tương tác</h3>
            <p class="text-gray-600">
              Tham gia vào bài học trực quan, trò chơi và tình huống thực tế.
            </p>
          </div>

          <!-- Feature 6 -->
          <div class="text-center p-8 rounded-2xl hover:shadow-lg transition-shadow duration-300">
            <div class="w-16 h-16 bg-red-100 rounded-2xl flex items-center justify-center mx-auto mb-6">
              <svg class="w-8 h-8 text-red-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 12a9 9 0 01-9 9m9-9a9 9 0 00-9-9m9 9H3m9 9v-9m0-9v9"></path>
              </svg>
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Cộng đồng toàn cầu</h3>
            <p class="text-gray-600">
              Kết nối với người học trên toàn thế giới và luyện tập với người nói tiếng gốc.
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- How It Works Section -->
    <section id="how-it-works" class="py-24 bg-gray-50">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Cách thức hoạt động
          </h2>
          <p class="text-xl text-gray-600 max-w-3xl mx-auto">
            Chỉ cần 4 bước đơn giản để bắt đầu hành trình học tiếng ngoại ngữ của bạn
          </p>
        </div>

        <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-8">
          <!-- Step 1 -->
          <div class="text-center relative">
            <div class="w-20 h-20 bg-teal-500 rounded-full flex items-center justify-center mx-auto mb-6 text-white text-2xl font-bold">
              1
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Đăng ký tài khoản</h3>
            <p class="text-gray-600">
              Tạo tài khoản miễn phí và chọn ngôn ngữ bạn muốn học
            </p>
          </div>

          <!-- Step 2 -->
          <div class="text-center relative">
            <div class="w-20 h-20 bg-teal-500 rounded-full flex items-center justify-center mx-auto mb-6 text-white text-2xl font-bold">
              2
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Kiểm tra trình độ</h3>
            <p class="text-gray-600">
              Làm bài kiểm tra để xác định trình độ hiện tại của bạn
            </p>
          </div>

          <!-- Step 3 -->
          <div class="text-center relative">
            <div class="w-20 h-20 bg-teal-500 rounded-full flex items-center justify-center mx-auto mb-6 text-white text-2xl font-bold">
              3
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Lộ trình cá nhân</h3>
            <p class="text-gray-600">
              Nhận lộ trình học tập được tùy chỉnh theo trình độ và mục tiêu
            </p>
          </div>

          <!-- Step 4 -->
          <div class="text-center relative">
            <div class="w-20 h-20 bg-teal-500 rounded-full flex items-center justify-center mx-auto mb-6 text-white text-2xl font-bold">
              4
            </div>
            <h3 class="text-xl font-semibold text-gray-900 mb-4">Bắt đầu học</h3>
            <p class="text-gray-600">
              Bắt đầu học với bài học tương tác và theo dõi tiến trình
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- Popular Courses Section -->
    <!-- TODO: Add courses here -->
    <section id="courses" class="py-24 bg-white">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Khóa học phổ biến
          </h2>
          <p class="text-xl text-gray-600 max-w-3xl mx-auto">
            Khám phá các khóa học được yêu thích nhất từ cộng đồng học viên
          </p>
        </div>

        <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
          <!-- Course 1 -->
          <div class="bg-white rounded-2xl shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
            <img src="https://images.unsplash.com/photo-1546410531-bb4caa6b424d?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80" alt="English Course" class="w-full h-48 object-cover">
            <div class="p-6">
              <div class="flex items-center mb-4">
                <span class="bg-green-100 text-green-800 text-xs font-medium px-2.5 py-0.5 rounded-full">Bestseller</span>
                <span class="ml-auto text-yellow-500 flex items-center">
                  <svg class="w-4 h-4 fill-current" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                  </svg>
                  <span class="ml-1 text-sm text-gray-600">4.8</span>
                </span>
              </div>
              <h3 class="text-xl font-semibold text-gray-900 mb-2">Tiếng Anh Cơ Bản</h3>
              <p class="text-gray-600 mb-4">Học tiếng Anh từ cơ bản đến nâng cao với phương pháp hiện đại</p>
              <div class="flex items-center justify-between">
                <span class="text-2xl font-bold text-teal-600">Miễn phí</span>
                <router-link to="/login" class="bg-teal-500 hover:bg-teal-600 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors">
                  Xem khóa học
                </router-link>
              </div>
            </div>
          </div>

          <!-- Course 2 -->
          <div class="bg-white rounded-2xl shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
            <img src="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80" alt="Business English" class="w-full h-48 object-cover">
            <div class="p-6">
              <div class="flex items-center mb-4">
                <span class="bg-blue-100 text-blue-800 text-xs font-medium px-2.5 py-0.5 rounded-full">Premium</span>
                <span class="ml-auto text-yellow-500 flex items-center">
                  <svg class="w-4 h-4 fill-current" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                  </svg>
                  <span class="ml-1 text-sm text-gray-600">4.9</span>
                </span>
              </div>
              <h3 class="text-xl font-semibold text-gray-900 mb-2">Tiếng Anh Thương Mại</h3>
              <p class="text-gray-600 mb-4">Nâng cao kỹ năng tiếng Anh cho môi trường kinh doanh</p>
              <div class="flex items-center justify-between">
                <span class="text-2xl font-bold text-teal-600">Miễn phí</span>
                <router-link to="/login" class="bg-teal-500 hover:bg-teal-600 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors">
                  Xem khóa học
                </router-link>
              </div>
            </div>
          </div>

          <!-- Course 3 -->
          <div class="bg-white rounded-2xl shadow-lg overflow-hidden hover:shadow-xl transition-shadow duration-300">
            <img src="https://images.unsplash.com/photo-1516321318423-f06f85e504b3?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80" alt="Conversation English" class="w-full h-48 object-cover">
            <div class="p-6">
              <div class="flex items-center mb-4">
                <span class="bg-purple-100 text-purple-800 text-xs font-medium px-2.5 py-0.5 rounded-full">Hot</span>
                <span class="ml-auto text-yellow-500 flex items-center">
                  <svg class="w-4 h-4 fill-current" viewBox="0 0 20 20">
                    <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                  </svg>
                  <span class="ml-1 text-sm text-gray-600">4.7</span>
                </span>
              </div>
              <h3 class="text-xl font-semibold text-gray-900 mb-2">Tiếng Anh Giao Tiếp</h3>
              <p class="text-gray-600 mb-4">Luyện tập kỹ năng giao tiếp với người nước ngoài</p>
              <div class="flex items-center justify-between">
                <span class="text-2xl font-bold text-teal-600">Miễn phí</span>
                <router-link to="/login" class="bg-teal-500 hover:bg-teal-600 text-white px-4 py-2 rounded-lg text-sm font-medium transition-colors">
                  Xem khóa học
                </router-link>
              </div>
            </div>
          </div>
        </div>

        <div class="text-center mt-12">
          <router-link to="/login" class="bg-teal-500 hover:bg-teal-600 text-white px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200 transform hover:scale-105 shadow-lg hover:shadow-xl">
            Xem tất cả khóa học
          </router-link>
        </div>
      </div>
    </section>

    <!-- Stats Section -->
    <section class="py-24 bg-teal-500">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="grid md:grid-cols-4 gap-8 text-center">
          <div class="text-white">
            <div class="text-4xl md:text-5xl font-bold mb-2">10+</div>
            <div class="text-teal-100 text-lg">Người học</div>
          </div>
          <div class="text-white">
            <div class="text-4xl md:text-5xl font-bold mb-2">1</div>
            <div class="text-teal-100 text-lg">Ngôn ngữ</div>
          </div>
          <div class="text-white">
            <div class="text-4xl md:text-5xl font-bold mb-2">95%</div>
            <div class="text-teal-100 text-lg">Tỷ lệ thành công</div>
          </div>
          <div class="text-white">
            <div class="text-4xl md:text-5xl font-bold mb-2">24/7</div>
            <div class="text-teal-100 text-lg">Hỗ trợ</div>
          </div>
        </div>
      </div>
    </section>

    <!-- Testimonials Section -->
    <section class="py-24 bg-white">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Học viên nói gì về chúng tôi
          </h2>
          <p class="text-xl text-gray-600 max-w-3xl mx-auto">
            Khám phá trải nghiệm của hàng nghìn học viên đã thành công với nền tảng của chúng tôi
          </p>
        </div>

        <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
          <!-- Testimonial 1 -->
          <div class="bg-gray-50 rounded-2xl p-8 hover:shadow-lg transition-shadow duration-300">
            <div class="flex items-center mb-6">
              <img src="https://www.shutterstock.com/image-photo/adult-female-avatar-image-on-600nw-2419909229.jpg" alt="Student" class="w-12 h-12 rounded-full object-cover">
              <div class="ml-4">
                <h4 class="font-semibold text-gray-900">Nguyễn Thị Anh</h4>
                <p class="text-sm text-gray-600">Sinh viên Đại học</p>
              </div>
            </div>
            <div class="flex items-center mb-4">
              <div class="flex text-yellow-400">
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
              </div>
            </div>
            <p class="text-gray-600 italic">
              "Nền tảng này đã giúp tôi cải thiện tiếng Anh một cách đáng kể. Phương pháp học thông minh và nội dung rất thú vị!"
            </p>
          </div>

          <!-- Testimonial 2 -->
          <div class="bg-gray-50 rounded-2xl p-8 hover:shadow-lg transition-shadow duration-300">
            <div class="flex items-center mb-6">
              <img src="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?ixlib=rb-4.0.3&auto=format&fit=crop&w=150&q=80" alt="Student" class="w-12 h-12 rounded-full object-cover">
              <div class="ml-4">
                <h4 class="font-semibold text-gray-900">Trần Văn Minh</h4>
                <p class="text-sm text-gray-600">Nhân viên văn phòng</p>
              </div>
            </div>
            <div class="flex items-center mb-4">
              <div class="flex text-yellow-400">
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
              </div>
            </div>
            <p class="text-gray-600 italic">
              "Tôi có thể học mọi lúc mọi nơi. Ứng dụng rất tiện lợi và nội dung chất lượng cao."
            </p>
          </div>

          <!-- Testimonial 3 -->
          <div class="bg-gray-50 rounded-2xl p-8 hover:shadow-lg transition-shadow duration-300">
            <div class="flex items-center mb-6">
              <img src="https://images.unsplash.com/photo-1438761681033-6461ffad8d80?ixlib=rb-4.0.3&auto=format&fit=crop&w=150&q=80" alt="Student" class="w-12 h-12 rounded-full object-cover">
              <div class="ml-4">
                <h4 class="font-semibold text-gray-900">Lê Thị Hương</h4>
                <p class="text-sm text-gray-600">Giáo viên</p>
              </div>
            </div>
            <div class="flex items-center mb-4">
              <div class="flex text-yellow-400">
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
                <svg class="w-5 h-5 fill-current" viewBox="0 0 20 20">
                  <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                </svg>
              </div>
            </div>
            <p class="text-gray-600 italic">
              "Công nghệ AI thực sự hiệu quả. Tôi đã cải thiện phát âm và ngữ pháp rất nhiều trong 3 tháng."
            </p>
          </div>
        </div>
      </div>
    </section>

    <!-- Pricing Section -->
    <section id="pricing" class="py-24 bg-gray-50">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Chúng tôi hỗ trợ miễn phí cho cộng đồng
          </h2>
          <p class="text-xl text-gray-600 max-w-3xl mx-auto">
            Bắt đầu miễn phí bạn sẵn sàng
          </p>
        </div>

        <div class="grid md:grid-cols-1 gap-8 max-w-3xl mx-auto">
          <!-- One unified Free Plan with all features -->
          <div class="bg-white rounded-2xl p-8 shadow-lg hover:shadow-xl transition-shadow duration-300 border-2 border-teal-500">
            <div class="text-center">
              <h3 class="text-2xl font-bold text-gray-900 mb-4">Gói Miễn phí</h3>
              <div class="text-4xl font-bold text-gray-900 mb-2">0đ</div>
              <p class="text-gray-600 mb-8">Tất cả tính năng, không giới hạn</p>
            </div>
            <ul class="space-y-4 mb-8">
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Không giới hạn bài học
              </li>
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Không quảng cáo
              </li>
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Luôn nhận được cập nhật mới nhất
              </li>
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Hỗ trợ ưu tiên 24/7
              </li>
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Học với AI Coach
              </li>
              <li class="flex items-center">
                <svg class="w-5 h-5 text-green-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path>
                </svg>
                Lưu tiến độ để theo dõi tiến trình học tập
              </li>
            </ul>
            <router-link to="/register" class="w-full bg-teal-500 hover:bg-teal-600 text-white py-3 px-6 rounded-lg font-semibold text-center block transition-colors">
              Bắt đầu ngay
            </router-link>
          </div>
        </div>
      </div>
    </section>

    <!-- CTA Section -->
    <section class="py-24 bg-gray-50">
      <div class="max-w-4xl mx-auto text-center px-4 sm:px-6 lg:px-8">
        <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-6">
          Sẵn sàng bắt đầu hành trình học tiếng ngoại ngữ của bạn?
        </h2>
        <p class="text-xl text-gray-600 mb-8 max-w-2xl mx-auto">
          Tham gia hàng triệu người học đã biến đổi cuộc sống của họ thông qua việc học tiếng ngoại ngữ. 
          Bắt đầu thử nghiệm miễn phí ngay hôm nay!
        </p>
        <div class="flex flex-col sm:flex-row gap-4 justify-center">
          <router-link 
            to="/register" 
            class="bg-teal-500 hover:bg-teal-600 text-white px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200 transform hover:scale-105 shadow-lg hover:shadow-xl"
          >
            Bắt đầu ngay
          </router-link>
          <router-link 
            to="/login" 
            class="border-2 border-teal-500 text-teal-600 hover:bg-teal-500 hover:text-white px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200"
          >
            Đăng nhập
          </router-link>
        </div>
      </div>
    </section>

    <!-- FAQ Section -->
    <section class="py-24 bg-white">
      <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="text-center mb-16">
          <h2 class="text-3xl md:text-4xl font-bold text-gray-900 mb-4">
            Câu hỏi thường gặp
          </h2>
          <p class="text-xl text-gray-600">
            Tìm câu trả lời cho những câu hỏi phổ biến nhất
          </p>
        </div>

        <div class="space-y-6">
          <!-- FAQ Item 1 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Nền tảng này có miễn phí không?
            </h3>
            <p class="text-gray-600">
              Có, chúng tôi cung cấp gói miễn phí với 5 bài học mỗi ngày. Bạn có thể nâng cấp lên gói Pro hoặc Premium để có thêm tính năng.
            </p>
          </div>

          <!-- FAQ Item 2 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Tôi có thể học offline không?
            </h3>
            <p class="text-gray-600">
              Với gói Pro và Premium, bạn có thể tải xuống bài học để học offline. Tuy nhiên, một số tính năng tương tác cần kết nối internet.
            </p>
          </div>

          <!-- FAQ Item 3 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Công nghệ AI hoạt động như thế nào?
            </h3>
            <p class="text-gray-600">
              AI của chúng tôi phân tích cách học của bạn và điều chỉnh nội dung phù hợp. Nó cũng cung cấp phản hồi phát âm và gợi ý bài học tiếp theo.
            </p>
          </div>

          <!-- FAQ Item 4 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Tôi có thể hủy gói đăng ký bất cứ lúc nào không?
            </h3>
            <p class="text-gray-600">
              Có, bạn có thể hủy gói đăng ký bất cứ lúc nào. Bạn sẽ vẫn có quyền truy cập cho đến hết thời gian đã thanh toán.
            </p>
          </div>

          <!-- FAQ Item 5 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Có bao nhiêu ngôn ngữ được hỗ trợ?
            </h3>
            <p class="text-gray-600">
              Hiện tại chúng tôi tập trung vào tiếng Anh. Chúng tôi đang phát triển thêm các ngôn ngữ khác và sẽ thông báo khi có sẵn.
            </p>
          </div>

          <!-- FAQ Item 6 -->
          <div class="bg-gray-50 rounded-lg p-6">
            <h3 class="text-lg font-semibold text-gray-900 mb-3">
              Tôi có thể luyện tập với người nước ngoài không?
            </h3>
            <p class="text-gray-600">
              Với gói Premium, bạn có thể tham gia các buổi luyện tập với AI Coach và kết nối với cộng đồng học viên toàn cầu.
            </p>
          </div>
        </div>

        <div class="text-center mt-12">
          <p class="text-gray-600 mb-4">Không tìm thấy câu trả lời bạn cần?</p>
          <router-link to="/contact" class="bg-teal-500 hover:bg-teal-600 text-white px-8 py-4 rounded-full font-semibold text-lg transition-all duration-200">
            Liên hệ hỗ trợ
          </router-link>
        </div>
      </div>
    </section>

    <!-- Back to Top Button -->
    <button 
      v-show="showBackToTop"
      @click="scrollToTop"
      class="fixed bottom-8 right-8 bg-teal-500 hover:bg-teal-600 text-white p-3 rounded-full shadow-lg transition-all duration-300 transform hover:scale-110 z-40"
      aria-label="Back to top"
    >
      <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 10l7-7m0 0l7 7m-7-7v18"></path>
      </svg>
    </button>

    <!-- Footer -->
    <AppFooter />
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import AppNavigation from '../components/AppNavigation.vue'
import AppFooter from '../components/AppFooter.vue'

// Back to top functionality
const showBackToTop = ref(false)

const scrollToTop = () => {
  window.scrollTo({
    top: 0,
    behavior: 'smooth'
  })
}

const handleScroll = () => {
  showBackToTop.value = window.scrollY > 300
}

onMounted(() => {
  window.addEventListener('scroll', handleScroll)
})

onUnmounted(() => {
  window.removeEventListener('scroll', handleScroll)
})
</script>

<style scoped>
.animate-fade-in {
  animation: fadeIn 0.8s ease-out;
}

.animate-slide-up {
  animation: slideUp 0.8s ease-out;
  animation-fill-mode: both;
}

.animate-float {
  animation: float 3s ease-in-out infinite;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes float {
  0%, 100% {
    transform: translateY(0px);
  }
  50% {
    transform: translateY(-10px);
  }
}

/* Smooth scrolling for the entire page */
html {
  scroll-behavior: smooth;
}
</style>
