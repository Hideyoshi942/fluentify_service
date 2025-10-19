<template>
  <div class="fixed inset-0 bg-white bg-opacity-90 flex items-center justify-center z-50">
    <div class="text-center">
      <!-- Loading Spinner -->
      <div class="mb-4">
        <div class="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-teal-600"></div>
      </div>
      
      <!-- Loading Text -->
      <div class="text-gray-700">
        <h3 class="text-lg font-medium mb-2">Đang kiểm tra phiên đăng nhập...</h3>
        <p class="text-sm text-gray-500">Vui lòng chờ trong giây lát</p>
      </div>
    </div>
  </div>
</template>

<script setup>
// Component này được sử dụng để hiển thị loading khi đang kiểm tra token validity
</script>

<style scoped>
.animate-spin {
  animation: spin 1s linear infinite;
}

@keyframes spin {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}
</style>
