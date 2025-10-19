<template>
    <div class="auth-wrap">
        <div v-if="isLoading" class="spinner"></div>
        <div v-else class="label">Authenticating...</div>
    </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { setToken, setRole } from '../stores/localStorage'
import { isValidPassword } from '../services/userService'
import { useUserStore } from '../stores/userStore'

const router = useRouter()
const userStore = useUserStore()
const isLoading = ref(false)

onMounted(() => {
    isLoading.value = true
    const match = window.location.href.match(/code=([^&]+)/)
    if (match) {
        const accessToken = match[1];
        fetch(`http://localhost:8888/api/v1/identity/auth/outbound/authentication?code=${accessToken}`, {
            method: 'POST',
            credentials: 'include'
        })
            .then(response => response.json())
            .then(response => {
                setToken(response.result?.token);
                // Save user role to localStorage
                const userRole = response.result?.role || 'USER'
                setRole(userRole)
                // Check if user has password
                return isValidPassword();
            })
            .then(passwordCheck => {
                isLoading.value = false
                if (passwordCheck?.result?.valid) {
                    // User has password, load profile and redirect based on role and placement test status
                    userStore.fetchUserProfile().then(() => {
                        // Check user role first
                        const userRole = localStorage.getItem('role') || 'USER'
                        
                        if (userRole === 'ADMIN') {
                            // Admin users go directly to admin panel
                            router.replace({ path: '/admin' })
                        } else {
                            // For USER: if first placement not done, redirect to placement language selection
                            if (userStore.user?.firstPlacementDone === false) {
                                router.replace({ path: '/placement/language-selection' })
                            } else {
                                router.replace({ path: '/home' })
                            }
                        }
                    })
                } else {
                    // User doesn't have password, redirect to set password page
                    router.replace({ path: '/set-password-google' })
                }
            })
            .catch(error => {
                console.error('Error:', error)
                isLoading.value = false
            })
    }
})
</script>

<style scoped>
.auth-wrap {
    display: flex;
    flex-direction: column;
    gap: 30px;
    justify-content: center;
    align-items: center;
    height: 100vh;
}

.spinner {
    width: 40px;
    height: 40px;
    border: 4px solid rgba(0, 0, 0, .1);
    border-top-color: rgba(0, 0, 0, .6);
    border-radius: 50%;
    animation: spin 0.8s linear infinite;
}

.label {
    font-size: 16px;
}

@keyframes spin {
    to {
        transform: rotate(360deg);
    }
}
</style>