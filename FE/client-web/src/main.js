import { createApp } from 'vue'
import { createPinia } from 'pinia'
import './style.css'
import App from './App.vue'
import router from './router'
import { initAuthMiddleware } from './utils/authMiddleware'

const app = createApp(App)
const pinia = createPinia()

app.use(pinia)
app.use(router)

// Khởi tạo auth middleware khi ứng dụng mount
app.mount('#app')

// Khởi tạo authentication state sau khi app đã mount
initAuthMiddleware().catch(console.error)
